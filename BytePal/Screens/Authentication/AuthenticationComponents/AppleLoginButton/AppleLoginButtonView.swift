//
//  AppleLoginView.swift
//  BytePal
//
//  Created by Scott Hom on 11/24/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

import UIKit
import SwiftUI
import CoreData
import AuthenticationServices

struct AppleLoginButton: View {
    
    // Argument
    @Binding var isHiddenLoginView: Bool
    @Binding var isHiddenSignupView: Bool
    @Binding var isHiddenChatView: Bool
    
    // Self define object
    var socialMediaAuth: SocialMediaAuth = SocialMediaAuth()

    // Core Data
    var container: NSPersistentContainer!
    @FetchRequest(entity: Message.entity(), sortDescriptors: []) var MessagesCoreDataRead: FetchedResults<Message>
    @FetchRequest(entity: User.entity(), sortDescriptors: []) var UserInformationCoreDataRead: FetchedResults<User>
    @Environment(\.managedObjectContext) var moc
    
    // Environment Object
    @EnvironmentObject var messages: Messages
    @EnvironmentObject var userInformation: UserInformation
    @Environment(\.window) var window: UIWindow?
    
    
    // States
    @State private var appleSignInDelegates: AppleLoginDelegateBP! = nil
    @State var isPresentingTermsPopUp = false
    // Popup when the login did not work
    @State var isShowingLoginError = false
    @State var loginError: String = ""

    var body: some View {
        
        Button(action: {
            isPresentingTermsPopUp = true
        }, label: {
            Image("White Logo Square")
                .frame(width: CGFloat(37), height: CGFloat(37))
                .clipShape(Circle())
                .shadow(color: Color(UIColor.black).opacity(app_settings.shadow), radius: 6, x: 2, y: 2)
        })
        .buttonStyle(PlainButtonStyle())
        .alert(isPresented: $isShowingLoginError, content: {
            Alert(title: Text("Error"), message: Text(self.loginError), dismissButton: .default(Text("OK")))
        })
        .onAppear {
            //                self.performExistingAccountSetupFlows()
        }
        .actionSheet(isPresented: $isPresentingTermsPopUp, content: {
            ActionSheet(title: Text("Terms of Use"), message: Text("By clicking continue you are agree to terms of use (EULA)."), buttons: [.destructive(Text("Terms of Use"), action: {
                Utilities.openLink(urlString: links.termsOfUse)
            }),
            .default(Text("Continue"), action: {
                showAppleLogin()
            }),
            .cancel(Text("Cancel"))])
        })
        
    }
    
    private func showAppleLogin() {
        let request = ASAuthorizationAppleIDProvider().createRequest()
        
        request.requestedScopes = [.fullName, .email]
        
        performSignIn(using: [request])
    }

    /// Prompts the user if an existing iCloud Keychain credential or Apple ID credential is found.
    private func performExistingAccountSetupFlows() {
        
        
        print("---- account already exists!")
        
        let requests = [
            ASAuthorizationAppleIDProvider().createRequest(),
            ASAuthorizationPasswordProvider().createRequest()
        ]

        performSignIn(using: requests)
    }

    private func performSignIn(using requests: [ASAuthorizationRequest]) {

        appleSignInDelegates = AppleLoginDelegateBP(window: window, onFailure: { self.showLoginError("Unable to login with Apple") }) { data in
            
            // Prase user information and sign in state
            let userInformationAppleSignIn: [String: String] = self.getUserInformationAppleSignIn(data: data)

            // Signup
            self.signupAppleLogin(userInformationAppleSignIn: userInformationAppleSignIn)
            
        }

        let controller = ASAuthorizationController(authorizationRequests: requests)
        controller.delegate = appleSignInDelegates
        controller.presentationContextProvider = appleSignInDelegates

        controller.performRequests()
    }
    
    // Shows a popup above the Apple button
    private func showLoginError(_ text: String) {
        self.loginError = text
        self.isShowingLoginError = true
    }
    
    private func getUserInformationAppleSignIn(data: [String]) -> [String: String] {
        var userInformationAppleSignIn: [String: String] = [String: String]()
        
        if data.count == 2 {
            
            // Not all user information was returned
            userInformationAppleSignIn["userIdentifier"] = data[0]
            
        } else if data.count > 2 {
            
            // All user information was returned
            userInformationAppleSignIn["email"] = data[0]
            userInformationAppleSignIn["givenName"] = data[1]
            userInformationAppleSignIn["familyName"] = data[2]
            userInformationAppleSignIn["userIdentifier"] = data[3]
            userInformationAppleSignIn["isSignedIn"] = data[4]
            
        } else {

            print("Error: the user infomration from Apple Server has nothing inside.")
            print("data length: \(data.count)")
            
        }
        
        return userInformationAppleSignIn
        
    }
    
    
    private func signupAppleLogin (userInformationAppleSignIn: [String: String]) {
        
        let lengthUserInformaton: Int = userInformationAppleSignIn.count
        let isSignedIn: String = userInformationAppleSignIn["isSignedIn"]
                                    ?? "Error: signed in state not returned"
        
        // Signup when all user informaton is provided
        if isSignedIn == "true" &&  lengthUserInformaton > 2 {
            
            self.signupAppleLoginAllInformation(
                email: userInformationAppleSignIn["email"]
                            ?? "Error: email not returned from Apple Server",
                givenName: userInformationAppleSignIn["givenName"]
                            ?? "Error: given name not returned from Apple Server",
                familyName: userInformationAppleSignIn["familyName"]
                            ?? "Error: family name not returned from Apple Server",
                userIdentifier: userInformationAppleSignIn["userIdentifier"]
                            ?? "Error: user identifier not returned from Apple Server"
            )
        
        // Signup when only user identifier is provided
        } else if isSignedIn == "true" &&  lengthUserInformaton == 2 {

            self.signupAppleLoginOnlyIdentifier(
                userIdentifier: userInformationAppleSignIn["userIdentifier"]
                            ?? "Error: user identifier not returned from Apple Login"
            )
            
        } else if lengthUserInformaton == 1 {
            
            // Exisiting user signin
            self.signupAppleLoginOnlyIdentifier(
                userIdentifier: userInformationAppleSignIn["userIdentifier"]
                            ?? "Error: user identifier not returned from Apple Login"
            )
            
            
        } else if isSignedIn == "false" &&  lengthUserInformaton == 2 {
            
            self.showLoginError("Unable to login with Apple")

        } else {
            
            print("Error: uncaught exception. class: AppleLoginButtonView(). func: signupAppleLogin()")
            
        }
        
    }
    
    
    
    
    // Make request to /signup endpoint when all user information si provided
    private func signupAppleLoginAllInformation (email: String, givenName: String, familyName: String, userIdentifier: String) {
        
        
        var request = URLRequest(url: URL(string: "\(API_HOSTNAME)/appleSignIn")!,timeoutInterval: 30)
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpMethod = "POST"
        request.httpBody = jsonBody(["email": email, "givenName": givenName, "familyName": familyName, "userIdentifier": userIdentifier])
    
        struct responseStruct: Decodable {
            var user_id: String
        }
        

        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            // Core Data and the views can only be used on the main thread
            DispatchQueue.main.async {
            guard let data = data else {
                print(String(describing: error))
                self.showLoginError("No Internet")
                return
            }
            do {
                if String(data: data, encoding: .utf8) == "User Email already Exist" {
                    self.showLoginError("This email already has an account. Please use another login")
                } else {
                    // Set user id
                    let reponseObject = try JSONDecoder().decode(responseStruct.self, from: data)
                    let userID: String = reponseObject.user_id
                    
                    // Used by the image, emoji and report calls and by the next launch
                    UserIDStore.save(userID)
                    
                    UserDefaults.standard.setValue(email, forKey: "user_email")
                    
                    // Init IAP
                    IAPManager.shared.initIAP(userID: userID)

                    // Save user information to cache
                    if UserInformationCoreDataRead.count == 0 {
                        // Is not logged in

                        let userInformationCoreDataWrite: User = User(context: self.moc)
                        userInformationCoreDataWrite.email = email
                        userInformationCoreDataWrite.givenName = givenName
                        userInformationCoreDataWrite.familyName = familyName
                        DispatchQueue.main.async {
                            try? self.moc.save()
                        }
                    } else if UserInformationCoreDataRead.count > 0 && UserInformationCoreDataRead[0].isLoggedIn == false {
                        // Is logged (After termination)

                        for userInformation in UserInformationCoreDataRead {
                            moc.delete(userInformation)
                        }

                        let userInformationCoreDataWrite: User = User(context: self.moc)
                        userInformationCoreDataWrite.email = email
                        userInformationCoreDataWrite.givenName = givenName
                        userInformationCoreDataWrite.familyName = familyName

                        DispatchQueue.main.async {
                            try? self.moc.save()
                        }
                    }
                    
                    // Write user information to RAM
                    DispatchQueue.main.async {
                        self.userInformation.id = userID
                        self.userInformation.email = email
                        self.userInformation.givenName = givenName
                        self.userInformation.familyName = familyName
                        self.userInformation.fullName = givenName + " " + familyName
                    }
                    
                    self.messages.loadHistory(userID: userID, moc: self.moc)
                    
                    // Go to chat view
                    self.isHiddenLoginView = false
                    self.isHiddenSignupView = true
                    self.isHiddenChatView = true

                    // Create agent
                    DispatchQueue.main.async {
                        self.createAgent(id: userID)
                    }
                    
                }
            } catch {
                print(error)
                self.showLoginError("Unable to login with Apple")
            }
            }
        }
        task.resume()
    }
    
    // Make request to /signup endpoint when only user identifer is provided
    private func signupAppleLoginOnlyIdentifier (userIdentifier: String) {
        
        var request = URLRequest(url: URL(string: "\(API_HOSTNAME)/appleSignIn")!,timeoutInterval: 30)
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpMethod = "POST"
        request.httpBody = jsonBody(["userIdentifier": userIdentifier])
    
        struct responseStruct: Decodable {
            var user_id: String
        }
        

        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            // Core Data and the views can only be used on the main thread
            DispatchQueue.main.async {
            guard let data = data else {
                print(String(describing: error))
                self.showLoginError("No Internet")
                return
            }
            do {
                if String(data: data, encoding: .utf8) == "User Email already Exist" {
                    self.showLoginError("This email already has an account. Please use another login")
                } else {
                    // Set user id
                    let reponseObject = try JSONDecoder().decode(responseStruct.self, from: data)
                    let userID: String = reponseObject.user_id
                    
                    // Used by the image, emoji and report calls and by the next launch
                    UserIDStore.save(userID)
                    
                    // Init IAP
                    IAPManager.shared.initIAP(userID: userID)

                    // Save user information to cache
                    if UserInformationCoreDataRead.count == 0 {
                        // Is not logged in

                        let userInformationCoreDataWrite: User = User(context: self.moc)
                        userInformationCoreDataWrite.email = "Email hidden for privacy."
                        
                        DispatchQueue.main.async {
                            try? self.moc.save()
                        }
                    } else if UserInformationCoreDataRead.count > 0 && UserInformationCoreDataRead[0].isLoggedIn == false {
                        // Is logged (After termination)

                        for userInformation in UserInformationCoreDataRead {
                            moc.delete(userInformation)
                        }

                        let userInformationCoreDataWrite: User = User(context: self.moc)
                        userInformationCoreDataWrite.email = "Email hidden for privacy."

                        DispatchQueue.main.async {
                            try? self.moc.save()
                        }
                    }

                    // Write user information to RAM
                    DispatchQueue.main.async {
                        self.userInformation.id = userID
                        self.userInformation.email = "Email hidden for privacy."
                    }
                    
                    self.messages.loadHistory(userID: userID, moc: self.moc)
                    
                    // Go to chat view
                    self.isHiddenLoginView = true
                    self.isHiddenSignupView = true
                    self.isHiddenChatView = false

                    // Create agent
                    DispatchQueue.main.async {
                        self.createAgent(id: userID)
                    }
                    
                }
            } catch {
                print(error)
                self.showLoginError("Unable to login with Apple")
            }
            }
        }
        task.resume()
    }
    
    private func createAgent(id: String) {

        var request = URLRequest(url: URL(string: "\(API_HOSTNAME)/create_agent")!,timeoutInterval: 30)
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpMethod = "POST"
        request.httpBody = jsonBody(["user_id": id])

        // promise han dler (completion handler in Apple Dev Doc)
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                guard data != nil else {
                    print(String(describing: error))
                    return
                }
                // Same as APIViewModel.create_agent, the next launch opens directly on the chat
                if (response as? HTTPURLResponse)?.statusCode == 200 {
                    UserDefaults.standard.setValue(true, forKey: "is_login")
                }
                // The agent is new or was already created, both are fine
                self.isHiddenLoginView = true
                self.isHiddenSignupView = true
                self.isHiddenChatView = false
            }
        }
        task.resume()
        
    }
    
    
}
