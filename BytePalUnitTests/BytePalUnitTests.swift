//
//  BytePalUnitTests.swift
//  BytePalUnitTests
//
//  Created by may on 8/6/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

import XCTest
import CoreData
@testable import BytePal

// Answers the calls of the app inside the test, no server is contacted
class FakeServer: URLProtocol {
    static var answer: String?
    static var body: [String: String] = [:]
    static var paths: [String] = []
    
    override class func canInit(with request: URLRequest) -> Bool { return true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { return request }
    override func startLoading() {
        FakeServer.paths.append(request.url!.path)
        if let stream = request.httpBodyStream {
            stream.open()
            var data = Data(); var buffer = [UInt8](repeating: 0, count: 4096)
            while case let count = stream.read(&buffer, maxLength: 4096), count > 0 { data.append(buffer, count: count) }
            FakeServer.body = (try? JSONSerialization.jsonObject(with: data)) as? [String: String] ?? [:]
        }
        guard let answer = FakeServer.answer else {
            client?.urlProtocol(self, didFailWithError: URLError(.notConnectedToInternet))
            return
        }
        client?.urlProtocol(self, didReceive: HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data(answer.utf8))
        client?.urlProtocolDidFinishLoading(self)
    }
    override func stopLoading() {}
}

class AuthenticationTests: XCTestCase {
    
    override func setUp() {
        URLProtocol.registerClass(FakeServer.self)
        FakeServer.answer = nil
        FakeServer.paths = []
        UserIDStore.delete()
    }
    
    override func tearDown() {
        URLProtocol.unregisterClass(FakeServer.self)
        UserIDStore.delete()
        UserDefaults.standard.removeObject(forKey: "user_email")
    }
    
    // Messages in memory, so the ones of the simulator stay
    private func memoryStore() -> NSManagedObjectContext {
        let container = NSPersistentContainer(name: "BytePal", managedObjectModel: (UIApplication.shared.delegate as! AppDelegate).persistentContainer.managedObjectModel)
        let description = NSPersistentStoreDescription()
        description.type = NSInMemoryStoreType
        container.persistentStoreDescriptions = [description]
        container.loadPersistentStores { _, error in XCTAssertNil(error) }
        return container.viewContext
    }
    
    private func texts(_ messages: Messages) -> [String] {
        return messages.list.compactMap { $0["content"] as? String }
    }
    
    private func loadHistory(_ messages: Messages, moc: NSManagedObjectContext) {
        messages.loadHistory(userID: "user-1", moc: moc)
        let done = expectation(description: "history")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { done.fulfill() }
        wait(for: [done], timeout: 5)
    }
    
    func testFacebookLoginAnswers() {
        func login() -> String? {
            var id: String?
            let done = expectation(description: "facebook")
            BytePalAuth.facebookLogin(id: "fb", email: "a@example.com", givenName: "A \"quote\"", familyName: "B") { id = $0["id"]; done.fulfill() }
            XCTAssertNil(id)
            wait(for: [done], timeout: 5)
            return id
        }
        FakeServer.answer = "{\"user_id\": \"user-1\"}"
        XCTAssertEqual(login(), "user-1")
        XCTAssertEqual(FakeServer.body["givenName"], "A \"quote\"")
        FakeServer.answer = nil
        XCTAssertEqual(login(), "")
    }
    
    func testGoogleLoginSavesTheUserOrTellsTheError() {
        let google = GoogleDelegate()
        FakeServer.answer = nil
        let failed = expectation(description: "no answer")
        google.finish(id: "google-id", email: "b@example.com", givenName: "Bo", familyName: "") { XCTAssertNotNil($0); failed.fulfill() }
        wait(for: [failed], timeout: 5)
        XCTAssertNil(UserIDStore.read())
        
        FakeServer.answer = "{\"user_id\": \"user-2\"}"
        let done = expectation(description: "answer")
        google.finish(id: "google-id", email: "b@example.com", givenName: "Bo", familyName: "") { XCTAssertNil($0); done.fulfill() }
        wait(for: [done], timeout: 5)
        XCTAssertEqual(UserIDStore.read(), "user-2")
    }
    
    // The history comes from the oldest to the newest, the screen wants the newest first
    func testTheChatIsStillThereWithoutNetwork() {
        let moc = memoryStore()
        FakeServer.answer = "{\"user-1\": [{\"text\": \"one\", \"type\": \"user\"}, {\"text\": \"two\", \"type\": \"bot\"}, {\"text\": \"three\", \"type\": \"user\"}]}"
        let online = Messages()
        loadHistory(online, moc: moc)
        XCTAssertEqual(texts(online), ["three", "two", "one"])
        XCTAssertEqual(online.lastMessage(isCurrentUser: false), "two")
        
        FakeServer.answer = nil
        let offline = Messages()
        loadHistory(offline, moc: moc)
        XCTAssertEqual(texts(offline), ["three", "two", "one"])
        
        // Loading twice does not add the messages a second time
        loadHistory(offline, moc: moc)
        XCTAssertEqual(offline.list.count, 3)
    }
    
    func testNothingToRestoreIsSaid() {
        var message: String?
        IAPManager.shared.restoreFinished(hasPurchase: false)
        IAPManager.shared.prepareRestore(success: { XCTFail() }, failure: { message = $0?.localizedDescription })
        IAPManager.shared.restoreFinished(hasPurchase: true)
        XCTAssertNil(message)
        IAPManager.shared.restoreFinished(hasPurchase: false)
        XCTAssertEqual(message, "There is no purchase to restore on this Apple ID")
    }
    
    // A store written with the first model must open with the new one, else the app stops at the start after an update
    func testTheMessagesOfAnOlderVersionAreKept() throws {
        let folder = Bundle.main.url(forResource: "BytePal", withExtension: "momd")!
        let old = NSManagedObjectModel(contentsOf: folder.appendingPathComponent("BytePal.mom"))!
        let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let first = NSPersistentStoreCoordinator(managedObjectModel: old)
        let store = try first.addPersistentStore(ofType: NSSQLiteStoreType, configurationName: nil, at: file)
        let moc = NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType)
        moc.persistentStoreCoordinator = first
        let row = NSManagedObject(entity: old.entitiesByName["Message"]!, insertInto: moc)
        row.setValue("hello", forKey: "content")
        try moc.save()
        try first.remove(store)
        
        let container = NSPersistentContainer(name: "BytePal", managedObjectModel: NSManagedObjectModel(contentsOf: folder)!)
        container.persistentStoreDescriptions = [NSPersistentStoreDescription(url: file)]
        container.loadPersistentStores { _, error in XCTAssertNil(error) }
        let kept = try container.viewContext.fetch(NSFetchRequest<NSManagedObject>(entityName: "Message"))
        XCTAssertEqual(kept.count, 1)
        XCTAssertEqual(kept.first?.value(forKey: "content") as? String, "hello")
        XCTAssertNil(kept.first?.value(forKey: "date"))
    }
    
    func testThePrivacyManifestIsInTheApp() {
        XCTAssertNotNil(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
    }
}
