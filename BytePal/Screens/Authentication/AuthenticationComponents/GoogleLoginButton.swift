//
//  GoogleLoginButton.swift
//  BytePal
//
//  Created by Scott Hom on 11/5/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Google button of the login screen. The answer of Google goes to GoogleDelegate in LoginController.swift
import SwiftUI
import CoreData
import GoogleSignIn

// GoogleLoginButton (height: 7%)
// Shows the terms first, then opens the Google login
struct GoogleLoginButton: View {
    
    // Arguments
    var width: CGFloat?
    @Binding var isHiddenLoginView: Bool
    @Binding var isHiddenChatView: Bool
    
    // Core Data
    // Never set
    var container: NSPersistentContainer!
    // User and messages saved on the phone
    @FetchRequest(entity: User.entity(), sortDescriptors: []) var UserInformationCoreDataRead: FetchedResults<User>
    @FetchRequest(entity: Message.entity(), sortDescriptors: []) var MessagesCoreDataRead: FetchedResults<Message>
    @Environment(\.managedObjectContext) var moc
    
    // Environment Object
    @EnvironmentObject var messages: Messages
    @EnvironmentObject var userInformation: UserInformation
    @EnvironmentObject var googleDelegate: GoogleDelegate

    // States (Bindings)
    @State var isCurrentUserLoadServer = true
    @State var isPresentingTermsPopUp = false
    
    // Round button with the G
    var body: some View {
        VStack {
                
            Button(action: {
                isPresentingTermsPopUp = true
            }){
                Text("G")
                    .font(.custom(fontStyle, size: 26))
                    .foregroundColor(Color(UIColor.white))
                    .background(
                        Circle()
                            .fill(convertHextoRGB(hexColor: "DB3236"))
                            .frame(width: CGFloat(36), height: CGFloat(36))
                            .shadow(color: Color(UIColor.black).opacity(0.06), radius: 6, x: 3, y: 3)
                    )
                        .padding([.leading, .trailing], (width ?? CGFloat(100))*0.04)
            }
            // Terms popup, the login starts with Continue
            .actionSheet(isPresented: $isPresentingTermsPopUp, content: {
                        ActionSheet(title: Text("Terms of Use"), message: Text("By clicking continue you are agree to terms of use (EULA)."), buttons: [.destructive(Text("Terms of Use"), action: {
                            Utilities.openLink(urlString: links.termsOfUse)
                        }),
                        .default(Text("Continue"), action: {
                            self.signInWithGoogle()
                        }),
                        .cancel(Text("Cancel"))])
                    })
             // Already logged in with Google when the button appears, going directly to the chat
             .onAppear(perform: {
                if(GIDSignIn.sharedInstance()?.currentUser != nil){
                                        
                    // Saved userID if it exists
                    if self.googleDelegate.userID != "" {
                        
                        // Init IAP
                        // Loads the subscriptions of the App Store
                        IAPManager.shared.initIAP(userID: self.googleDelegate.userID)
                        
                        // Save user information to cache
                        // No user saved yet
                        if UserInformationCoreDataRead.count == 0 {
                            // Is not logged in
                            let userInformationCoreDataWrite: User = User(context: self.moc)
                            userInformationCoreDataWrite.id = self.googleDelegate.userID
                            userInformationCoreDataWrite.email = self.googleDelegate.email
                            userInformationCoreDataWrite.givenName = self.googleDelegate.givenName
                            userInformationCoreDataWrite.familyName = self.googleDelegate.familyName
                            DispatchQueue.main.async {
                                try? self.moc.save()
                            }
                        // A logged out user is saved, replacing it
                        } else if UserInformationCoreDataRead.count > 0 && UserInformationCoreDataRead[0].isLoggedIn == false {
                            // Is logged (After termination)
                            
                            for userInformation in UserInformationCoreDataRead {
                                moc.delete(userInformation)
                            }
                            
                            let userInformationCoreDataWrite: User = User(context: self.moc)
                            userInformationCoreDataWrite.id = self.googleDelegate.userID
                            userInformationCoreDataWrite.email = self.googleDelegate.email
                            userInformationCoreDataWrite.givenName = self.googleDelegate.givenName
                            userInformationCoreDataWrite.familyName = self.googleDelegate.familyName
                            DispatchQueue.main.async {
                                try? self.moc.save()
                            }
                            
                            // Same save a second time
                            DispatchQueue.main.async {
                                try? self.moc.save()
                            }
                        }
                        
                        // Write user information to RAM
                        self.userInformation.id = self.googleDelegate.userID
                        self.userInformation.email = self.googleDelegate.email
                        self.userInformation.givenName = self.googleDelegate.givenName
                        self.userInformation.familyName = self.googleDelegate.familyName
                        self.userInformation.fullName = self.googleDelegate.givenName + " " + self.googleDelegate.familyName

                        // Load messages
                        // Loading the history of the server
                        DispatchQueue.main.async {
                            self.updateMessageHistoryServer(userID: self.googleDelegate.userID)
                        }

                        self.isHiddenLoginView = true
                        self.isHiddenChatView = false
                    }
                }
            })
        }
    }
    
    // Opens the Google page
    func signInWithGoogle() {
        GIDSignIn.sharedInstance()?.signIn()
    }

    // Creates the agent on the server, not called here because GoogleDelegate does it
    func createAgent(id: String) {
        try? APIViewModel.shared.create_agent(user_id: id, onSuccess: {
            DispatchQueue.main.async {
                self.isHiddenLoginView = true
            }
        }, onFailure: { (error) in
            print(error)
        })
    }

    
    // Replaces the messages on the screen with the history of the server
    func updateMessageHistoryServer(userID: String) {
        // Clear message cache
        // Deleting the messages saved on the phone
        for message in MessagesCoreDataRead {
            moc.delete(message)
        }
        try? self.moc.save()
        // Get messages from server
        // Blocks the main thread until the answer
        guard let history = self.messages.getHistory(userID: userID) else {return}
        // Load messages
        for message in history {
            self.loadMessageServer(message: message)
        }
    }

    // Adds one message of the server. type is "bot" for the chatbot
    func loadMessageServer(message: [String: String]) {
        // Load messages into RAM
        let isCurrentUser = (message["type"] as? String) == "bot" ? false : true
        if let text = message["text"] {
                self.messages.list.insert(["id": UUID(), "content": text, "isCurrentUser": isCurrentUser], at: self.messages.list.startIndex)
        }

        //  Toggle the user type
        // Not used after
        isCurrentUserLoadServer.toggle()
    }

}
