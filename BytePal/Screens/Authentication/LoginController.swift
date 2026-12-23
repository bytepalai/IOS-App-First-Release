//
//  LoginController.swift
//  BytePal
//
//  Created by Scott Hom on 8/4/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Login calls that are not in APIViewModel: facebook and google, plus the logout of each account and the Google callbacks
import Foundation
import SwiftUI
import FBSDKLoginKit
import GoogleSignIn

// Calls to our server for the logins. Every function here blocks its caller until the answer is back
class BytePalAuth {
    
    
    // POST /login with a semaphore. Not used anymore, LoginView uses APIViewModel.login
    static func login (email: String, password: String, userID: @escaping (String) -> Void) {
//      Init
        let semaphore = DispatchSemaphore (value: 0) //Create counter for async management
        var loginStatus: String = ""

//      Define header of POST Request
        // Double.infinity means no timeout at all
        var request = URLRequest(url: URL(string: "\(API_HOSTNAME)/login")!,timeoutInterval: Double.infinity)
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpMethod = "POST"
        
//      Define body POST Request
        // JSON written by hand, a quote or a backslash in the password breaks it
        let parameters = "{  \n   \"email\":\"\(email)\",\n   \"password\":\"\(password)\"\n}"
        let postData = parameters.data(using: .utf8)
        request.httpBody = postData
        
        // Define JSON response format
        struct responseStruct: Decodable {
            var user_id: String
        }
        
//      Create Post Request
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
//          Handle Response
            // No network: we return without signal, so semaphore.wait() below never ends
            guard let data = data else {
                print(String(describing: error))
                loginStatus = ""
                return
            }
            do {
                // A wrong password comes back as this plain text and not as JSON
                if String(data: data, encoding: .utf8)! == "Wrong Password" {
                    loginStatus = "Wrong email or password"
                } else {
                    // Set user_id
                    let reponseObject = try JSONDecoder().decode(responseStruct.self, from: data)
                    let user_id: String = reponseObject.user_id
                    loginStatus = user_id
                    // Keeping the email for the settings screen
                    UserDefaults.standard.setValue(email, forKey: "user_email")
                    // The server also needs an agent for this user
                    Self.createAgent(user_id)
                }
            } catch {
                print(error)
            }
            semaphore.signal()
        }
        task.resume()
        // Blocks here until the answer
        semaphore.wait()
        
//      Return loginStatus
        userID(loginStatus)
    }
    
    // Creates the agent of this user on the server, then saves the user_id on the phone
    static func createAgent(_ user_id: String) {
        try? APIViewModel.shared.create_agent(user_id: user_id) {
            UserDefaults.standard.setValue(user_id, forKey: "user_id")
        } onFailure: { (error) in
            print(error)
        }
    }
    
    // POST /facebook. id is the Facebook user id and not a token, so the server can't check who is calling
    // Returns the email, the names and our user_id under "id". The id is empty when the login failed
    static func facebookLogin (id: String, email: String, givenName: String, familyName: String) -> [String: String] {
        
            // Init
            let semaphore = DispatchSemaphore (value: 0) //Create counter for async management
            var loginStatus: String = ""
            var userInformation: [String: String] = [String: String]()
        
            // Set email and name
            userInformation["email"] = email
            userInformation["givenName"] = givenName
            userInformation["familyName"] = familyName

            // Define header of POST Request
            // No timeout
            var request = URLRequest(url: URL(string: "\(API_HOSTNAME)/facebook")!,timeoutInterval: Double.infinity)
            request.addValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpMethod = "POST"

            // Define body POST Request
            // JSON written by hand, a quote in a name breaks it
            let parameters = """
            {
                \"id\": \"\(id)\",
                \"email\": \"\(email)\",
                \"givenName\": \"\(givenName)\",
                \"familyName\": \"\(familyName)\"
            }
            """

            let postData = parameters.data(using: .utf8)
            request.httpBody = postData

            // Define JSON response format
            // Expected answer
            struct responseStruct: Decodable {
                var user_id: String
            }

            // Create Post Request
            let task = URLSession.shared.dataTask(with: request) { data, response, error in
                // Handle Response
                // No network: no signal, so the wait below never ends. It is called on the main thread so the app freezes
                guard let data = data else {
                    print(String(describing: error))
                    loginStatus = ""
                    return
                }
                do {
                    // Reading the user_id
                    let reponseObject = try JSONDecoder().decode(responseStruct.self, from: data)
                    let user_id: String = reponseObject.user_id
                    loginStatus = user_id
                } catch {
                    print(error)
                }
                semaphore.signal()
            }
            task.resume()
            // Blocks here until the answer
            semaphore.wait()
        
            // Set BytePal User ID
            userInformation["id"] = loginStatus
        
            // Return loginStatus
            return userInformation
    }
    
    // POST /google. The id goes in the field idToken, but GoogleDelegate gives the Google user id
    // onSuccess receives our user_id, not on the main thread
    static func googleLogin (id: String, email: String, givenName: String, familyName: String, onSuccess: @escaping ((_ user_id: String) -> Void), onFailure: @escaping ((_ error: String) -> Void)) {
    //      Init
            let semaphore = DispatchSemaphore (value: 0) //Create counter for async management

    //      Define header of POST Request
            // No timeout
            var request = URLRequest(url: URL(string: "\(API_HOSTNAME)/google")!,timeoutInterval: Double.infinity)
            request.addValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpMethod = "POST"

    //      Define body POST Request
        
            // JSON written by hand, a quote in a name breaks it
            let parameters = """
            {
                \"idToken\": \"\(id)\",
                \"email\": \"\(email)\",
                \"givenName\": \"\(givenName)\",
                \"familyName\": \"\(familyName)\"
            }
            """
            
            let postData = parameters.data(using: .utf8)
            request.httpBody = postData

            // Define JSON response format
            // Expected answer
            struct responseStruct: Decodable {
                var user_id: String
            }
        
    //      Create Post Request
            let task = URLSession.shared.dataTask(with: request) { data, response, error in
    //          Handle Response
                // No network: onFailure is called but there is no signal, so the wait below never ends
                guard let data = data else {
                    print(String(describing: error))
                    onFailure(error?.localizedDescription ?? "")
                    return
                }
                do {
                    let reponseObject = try JSONDecoder().decode(responseStruct.self, from: data)
                    let user_id: String = reponseObject.user_id
                    // Saved on the phone in clear text
                    UserDefaults.standard.setValue(user_id, forKey: "user_id")
                    onSuccess(user_id)
                } catch {
                    print(error)
                    onFailure(error.localizedDescription)
                }
                semaphore.signal()
            }
        
            task.resume()
            // Blocks here until the answer
            semaphore.wait()

            // Pass loginStatus to handler
        }
}

// Finds which account is logged in and logs it out. Used by the logout button of the settings
class SocialMediaAuth {
    // Closes the Facebook session on the phone
    func fbLogout() {
        let fbLoginManager: LoginManager = LoginManager()
        fbLoginManager.logOut()
    }
    
    // Closes the Google session on the phone
    func GoogleLogout() {
        print("--------- sign out Google")
        GIDSignIn.sharedInstance()?.signOut()
    }
    
    // Nothing to close for an email account
    func personalLogout() {
        print("------ Personal Logout")
    }
    
    // Logs out of the account found below. personalLoginStatus comes from UserInformation.isLoggedIn
    func logout(personalLoginStatus: Bool) {
        let account: String = self.getAccountLoginStatus(personalLoginStatus: personalLoginStatus)
        switch account {
            case "Facebook":
                print("----- Logged out of Facebook")
                self.fbLogout()
            case "Google":
                print("----- Logged out of Google")
                self.GoogleLogout()
            case "Personal":
                print("----- Logged out of Personal")
                self.personalLogout()
            default:
                print("----- Error: Account did not logout succesfully")
        }
    }
    
    // Returns Google, Facebook, Personal or logged out. Google is checked first
    func getAccountLoginStatus(personalLoginStatus: Bool) -> String {
        
        if(GIDSignIn.sharedInstance()?.currentUser != nil){
            print("---- Google")
            return "Google"
        // A Facebook token is on the phone
        } else if (AccessToken.current ?? nil) != nil {
            if !AccessToken.current!.isExpired {
                print("---- Facebook")
                return "Facebook"
            }
        } else if personalLoginStatus {
            print("---- Personal")
            return "Personal"
        } else {
            print("---- Logged Out")
            return "logged out"
        }
        // We get here with an expired Facebook token
        print("---- Error 2")
        return "logged out"
    }
}

// Not used
class FBLogin: ObservableObject {
    @Published var isShowingChatView: Bool = false
}

// LoginView implements this to know when the Google login is finished
protocol google_login_delegate {
    // Called with our user_id
    func loginSuccessFull(userID: String)
}

// Receives the answers of Google. Created in AppDelegate and passed to the views by SceneDelegate
class GoogleDelegate: NSObject, GIDSignInDelegate, ObservableObject {
    
    // Never used, the functions of BytePalAuth are static
    let bytepalAuth: BytePalAuth = BytePalAuth()
    @Published var userID: String = ""
    @Published var email: String = ""
    @Published var givenName: String = ""
    @Published var familyName: String = ""
    @Published var signedIn: Bool = false
    // Set by LoginView when it appears
    var delegate: google_login_delegate?
    
    // Signin Handeler
    // Called by Google at the end of the login, with the user or an error
    func sign(_ signIn: GIDSignIn!, didSignInFor user: GIDGoogleUser!, withError error: Error!)  {
        if let error = error {
            if (error as NSError).code == GIDSignInErrorCode.hasNoAuthInKeychain.rawValue {
                print("The user has not signed in before or they have since signed out.")
            } else {
                print("\(error.localizedDescription)")
            }
            return
        }
        
        let clientID: String =  GIDSignIn.sharedInstance()?.currentUser.userID ?? user.authentication.idToken
        // These 3 crash when Google returns no value, for example an account without a last name
        let email: String = GIDSignIn.sharedInstance().currentUser!.profile.email
        let givenName: String = GIDSignIn.sharedInstance().currentUser!.profile.givenName
        let familyName: String = GIDSignIn.sharedInstance().currentUser!.profile.familyName
        
        
        // Asking our server for the user_id
        BytePalAuth.googleLogin(id: clientID, email: email, givenName: givenName, familyName: familyName) { (userID) in
            DispatchQueue.main.async {
                self.userID = userID
                self.email = email
                self.givenName = givenName
                self.familyName = familyName
                // Saving the email and the user_id on the phone
                UserDefaults.standard.setValue(email, forKey: "user_email")
                UserDefaults.standard.setValue(userID, forKey: "user_id")
                // The agent and the screen change start at the same time
                self.createAgent(userID)
                self.delegate?.loginSuccessFull(userID: userID)
            }
        // Only printed, the user sees nothing
        } onFailure: { (e) in
            print(e)
        }
    }
    
    // Creates the agent of this user on the server
    func createAgent(_ user_id: String) {
        try? APIViewModel.shared.create_agent(user_id: user_id) {
            DispatchQueue.main.async {
                self.signedIn = true
            }
        } onFailure: { (error) in
            print(error)
        }
    }
    
    // Signout Handeler
    // Called by Google after a logout
    func sign(_ signIn: GIDSignIn!, didDisconnectWith user: GIDGoogleUser!, withError error: Error!) {
        if let error = error {
            if (error as NSError).code == GIDSignInErrorCode.hasNoAuthInKeychain.rawValue {
                print("The user has not signed in before or they have since signed out.")
            } else {
                print("\(error.localizedDescription)")
            }
            return
        }
        self.signedIn = false
    }
}
