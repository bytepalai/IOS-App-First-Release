//
//  MessagesController.swift
//  BytePal
//
//  Created by Scott Hom on 8/27/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

import Foundation
import CoreData

extension Messages {
    
    
    // Make request to /history endpoint. completion receives nil when it failed, always on the main thread
    // Does not block anymore: without network the old version was waiting forever on the main thread
    func getHistory(userID: String, completion: @escaping ([[String: String]]?) -> Void) {
        
    //      Define header of POST Request
            var request = URLRequest(url: URL(string: "\(API_HOSTNAME)/history")!,timeoutInterval: 30)
            request.httpMethod = "POST"
            request.addValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = jsonBody(["user_id": userID])

    //      Create POST Request
            URLSession.shared.dataTask(with: request) { data, response, error in
                var messagHistoryData: [[String: String]]?
                if let data = data {
                    let responseJSON = try? JSONSerialization.jsonObject(with: data, options: [])
                    messagHistoryData = (responseJSON as? [String: [[String: String]]])?[userID]
                } else {
                    print(String(describing: error))
                }
                
                // Ouput HTTP Status Code if status code not success
                if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode != 200 {
                    print("Error BP: HTTP Status code \(httpResponse.statusCode). \(DebugBP.debug())")
                }
                DispatchQueue.main.async { completion(messagHistoryData) }
            }.resume()
    }

    
    // Fills the chat after a login. Uses the messages of the server, or those saved on the phone when it does not answer
    func loadHistory(userID: String, moc: NSManagedObjectContext) {
        getHistory(userID: userID) { history in
            if let history = history {
                self.saveHistory(history, moc: moc)
            }
            self.loadSavedMessages(moc: moc)
        }
    }
    
    // Replaces the messages saved on the phone. history goes from the oldest to the newest
    func saveHistory(_ history: [[String: String]], moc: NSManagedObjectContext) {
        Self.savedMessages(moc: moc).forEach { moc.delete($0) }
        let start = Date().addingTimeInterval(-TimeInterval(history.count))
        for (position, item) in history.enumerated() {
            guard let text = item["text"] else { continue }
            let message = Message(context: moc)
            message.id = UUID()
            message.content = text
            message.isCurrentUser = item["type"] != "bot"
            // The server gives no date, one second between two messages keeps their order
            message.date = start.addingTimeInterval(TimeInterval(position))
        }
        try? moc.save()
    }
    
    // Shows the saved messages. The list goes from the newest to the oldest
    func loadSavedMessages(moc: NSManagedObjectContext) {
        self.list = Self.savedMessages(moc: moc).reversed().compactMap { message in
            guard let id = message.id, let content = message.content else { return nil }
            return ["id": id, "content": content, "isCurrentUser": message.isCurrentUser]
        }
    }
    
    // From the oldest to the newest. Rows of an older version have no date and come first
    static func savedMessages(moc: NSManagedObjectContext) -> [Message] {
        let request = NSFetchRequest<Message>(entityName: "Message")
        request.sortDescriptors = [NSSortDescriptor(key: "date", ascending: true)]
        return (try? moc.fetch(request)) ?? []
    }

    // Make request to /messages_left endpoint. completion receives the text for the home screen, on the main thread
    func getMessagesLeft(userID: String, completion: @escaping (String) -> Void) {

    //      Define header of POST Request
            var request = URLRequest(url: URL(string: "\(API_HOSTNAME)/messages_left")!,timeoutInterval: 30)
            request.addValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpMethod = "POST"
            request.httpBody = jsonBody(["user_id": userID])
            
    //      Define JSON response format
            struct responseStruct: Decodable {
                var messages_left: String
            }

    //      Create POST Request
            URLSession.shared.dataTask(with: request) { data, response, error in
                var messagesLeftResponse = "Error: Unable to get number of messages left"
                if let data = data, let reponseObject = try? JSONDecoder().decode(responseStruct.self, from: data) {
                    // remove white spaces on response
                    messagesLeftResponse = reponseObject.messages_left.trimmingCharacters(in: .whitespacesAndNewlines)
                } else {
                    print("Error BP: messages_left failed. \(String(describing: error))")
                }
                DispatchQueue.main.async { completion(messagesLeftResponse) }
            }.resume()
    }
}
