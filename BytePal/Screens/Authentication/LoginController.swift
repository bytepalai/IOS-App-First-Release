//
//  LoginController.swift
//  BytePal
//
//  Created by Scott Hom on 8/4/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

import Foundation
import SwiftUI
import FBSDKLoginKit
import GoogleSignIn

// The answers come back on the main thread and nothing blocks. The old versions waited with a semaphore that was never released without network
class BytePalAuth {
    
    
    static func login (email: String, password: String, userID: @escaping (String) -> Void) {
//      Init
//      Define header of POST Request
        var request = URLRequest(url: URL(string: "\(API_HOSTNAME)/login")!,timeoutInterval: 30)
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpMethod = "POST"
        
//      Define body POST Request
        request.httpBody = jsonBody(["email": email, "password": password])
        
        // Define JSON response format
        struct responseStruct: Decodable {
            var user_id: String
        }
        
//      Create Post Request
        URLSession.shared.dataTask(with: request) { data, response, error in
            var loginStatus: String = ""
//          Handle Response
            if let data = data {
                if String(data: data, encoding: .utf8) == "Wrong Password" {
                    loginStatus = "Wrong email or password"
                } else if let reponseObject = try? JSONDecoder().decode(responseStruct.self, from: data) {
                    // Set user_id
                    loginStatus = reponseObject.user_id
                    UserDefaults.standard.setValue(email, forKey: "user_email")
                    Self.createAgent(loginStatus)
                }
            } else {
                print(String(describing: error))
            }
//          Return loginStatus
            DispatchQueue.main.async { userID(loginStatus) }
        }.resume()
    }
    
    static func createAgent(_ user_id: String) {
        try? APIViewModel.shared.create_agent(user_id: user_id) {
            UserIDStore.save(user_id)
        } onFailure: { (error) in
            print(error)
        }
    }
    
    // completion receives the email, the names and our user_id under "id", empty when the login failed
    static func facebookLogin (id: String, email: String, givenName: String, familyName: String, completion: @escaping ([String: String]) -> Void) {
        
            // Set email and name
            var userInformation: [String: String] = ["id": "", "email": email, "givenName": givenName, "familyName": familyName]

            // Define header of POST Request
            var request = URLRequest(url: URL(string: "\(API_HOSTNAME)/facebook")!,timeoutInterval: 30)
            request.addValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpMethod = "POST"

            // Define body POST Request
            request.httpBody = jsonBody(["id": id, "email": email, "givenName": givenName, "familyName": familyName])

            // Define JSON response format
            struct responseStruct: Decodable {
                var user_id: String
            }

            // Create Post Request
            URLSession.shared.dataTask(with: request) { data, response, error in
                // Handle Response
                if let data = data, let reponseObject = try? JSONDecoder().decode(responseStruct.self, from: data) {
                    // Set BytePal User ID
                    userInformation["id"] = reponseObject.user_id
                } else {
                    print("Error: facebook login failed. \(String(describing: error))")
                }
                DispatchQueue.main.async { completion(userInformation) }
            }.resume()
    }
    
    static func googleLogin (id: String, email: String, givenName: String, familyName: String, onSuccess: @escaping ((_ user_id: String) -> Void), onFailure: @escaping ((_ error: String) -> Void)) {
    //      Define header of POST Request
            var request = URLRequest(url: URL(string: "\(API_HOSTNAME)/google")!,timeoutInterval: 30)
            request.addValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpMethod = "POST"

    //      Define body POST Request
            request.httpBody = jsonBody(["idToken": id, "email": email, "givenName": givenName, "familyName": familyName])

            // Define JSON response format
            struct responseStruct: Decodable {
                var user_id: String
            }
        
    //      Create Post Request
            URLSession.shared.dataTask(with: request) { data, response, error in
    //          Handle Response
                DispatchQueue.main.async {
                    guard let data = data else {
                        print(String(describing: error))
                        onFailure(error?.localizedDescription ?? "")
                        return
                    }
                    do {
                        let reponseObject = try JSONDecoder().decode(responseStruct.self, from: data)
                        let user_id: String = reponseObject.user_id
                        UserIDStore.save(user_id)
                        onSuccess(user_id)
                    } catch {
                        print(error)
                        onFailure(error.localizedDescription)
                    }
                }
            }.resume()
        }
}

class SocialMediaAuth {
    func fbLogout() {
        let fbLoginManager: LoginManager = LoginManager()
        fbLoginManager.logOut()
    }
    
    func GoogleLogout() {
        GIDSignIn.sharedInstance.signOut()
    }
    
    // Closes both sessions, a session that does not exist is ignored by the two libraries
    // After a restart the app does not know which login was used
    func logout() {
        self.fbLogout()
        self.GoogleLogout()
    }
}

class FBLogin: ObservableObject {
    @Published var isShowingChatView: Bool = false
}

protocol google_login_delegate {
    func loginSuccessFull(userID: String)
}

class GoogleDelegate: ObservableObject {
    
    let bytepalAuth: BytePalAuth = BytePalAuth()
    @Published var userID: String = ""
    @Published var email: String = ""
    @Published var givenName: String = ""
    @Published var familyName: String = ""
    @Published var signedIn: Bool = false
    var delegate: google_login_delegate?
    
    // Opens the page of Google. completion gets a text to display when it failed, nil when it worked or when the user closed the page
    func signIn(completion: @escaping (String?) -> Void) {
        let failed = "Unable to login with Google"
        let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap { $0.windows }
        guard let page = windows.first(where: { $0.isKeyWindow })?.rootViewController else {
            completion(failed)
            return
        }
        GIDSignIn.sharedInstance.signIn(withPresenting: page) { result, error in
            if let error = error {
                let isClosedByUser = (error as? GIDSignInError)?.code == .canceled
                completion(isClosedByUser ? nil : failed)
                return
            }
            guard let user = result?.user, let id = user.userID ?? user.idToken?.tokenString else {
                completion(failed)
                return
            }
            // Google can return no name, for example an account without a last name
            self.finish(id: id, email: user.profile?.email ?? "", givenName: user.profile?.givenName ?? "",
                        familyName: user.profile?.familyName ?? "", completion: completion)
        }
    }
    
    // Gets the BytePal user of this Google account, then opens the chat
    func finish(id: String, email: String, givenName: String, familyName: String, completion: @escaping (String?) -> Void) {
        BytePalAuth.googleLogin(id: id, email: email, givenName: givenName, familyName: familyName) { (userID) in
            self.userID = userID
            self.email = email
            self.givenName = givenName
            self.familyName = familyName
            UserDefaults.standard.setValue(email, forKey: "user_email")
            self.createAgent(userID)
            self.delegate?.loginSuccessFull(userID: userID)
            completion(nil)
        } onFailure: { (error) in
            completion("Unable to login with Google")
        }
    }
    
    func createAgent(_ user_id: String) {
        try? APIViewModel.shared.create_agent(user_id: user_id) {
            DispatchQueue.main.async {
                self.signedIn = true
            }
        } onFailure: { (error) in
            print(error)
        }
    }
}
