//
//  LoginView.swift
//  SwiftUIChatMessage
//
//  Created by Scott Hom on 6/28/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Login screen and root of the app. It holds the login, the signup and the chat on top of each other and shows one of them
import Foundation
import SwiftUI
import CoreData
import GoogleSignIn
import FBSDKCoreKit
import FBSDKLoginKit

// The 3 isHidden states decide which screen is visible
struct LoginView: View {
    // Controller both views
    @State var isHiddenLoginView: Bool = false
    @State var isHiddenSignupView: Bool = true
    @State var isHiddenChatView: Bool = true
    
    // Self defined object
    // Not used
    var socialMediaAuth: SocialMediaAuth = SocialMediaAuth()
    var messageHistoryData: [[String: String]] = [[String: String]]()
    // Core Data
    // Never set, moc below is what we use
    var container: NSPersistentContainer!
    // Messages and user saved on the phone
    @FetchRequest(entity: Message.entity(), sortDescriptors: []) var MessagesCoreDataRead: FetchedResults<Message>
    @FetchRequest(entity: User.entity(), sortDescriptors: []) var UserInformationCoreDataRead: FetchedResults<User>
    @Environment(\.managedObjectContext) var moc
    
    // Shared objects created in SceneDelegate
    // Environment Object
    @EnvironmentObject var messages: Messages
    @EnvironmentObject var userInformation: UserInformation
    @EnvironmentObject var googleDelegate: GoogleDelegate
    
    // States
    @State var isCurrentUserLoadServer: Bool = true
    // Not used
    @State var TextForMultiLine: String =
        """
        """
    @State var email: String = ""
    @State var password: String = ""
    @State var loginResp: String = ""
    @State var loginError: String = ""
    @State var isPresentingTermsPopUp = false
    // Signup (Hidden View, initial state)
    private let cornerRadious: CGFloat = 8
    private let buttonHeight: CGFloat = 60
    let cornerRadiusTextField: CGFloat = 15.0
    let viewHeightTextField: CGFloat = 75
    let mainViewSpacing: CGFloat = 60
    let textFieldSpace: CGFloat = 30
    let backgroundBlurRadious: CGFloat = 400
    
    // Login form, signup and chat in the same ZStack
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Login form
                VStack {
                    LargeLogo(
                        width: geometry.size.width,
                        height: geometry.size.height - 70
                    )
                    // Error text in red above the fields
                    Text(loginError)
                        .foregroundColor(Color(UIColor.systemRed))
                        .font(.custom(fontStyle, size: 18))
                    TextField("Enter email", text: $email)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                        .padding([.leading, .trailing], 24)
                        .padding([.top], 12)
                    SecureField("Enter password", text: $password)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                        .padding([.leading, .trailing], 24)
                        .padding([.top], 32)
                    Button(action: {
                        Utilities.openLink(urlString: links.termsOfUse)
                    }) {
                        Text("Terms of use").font(.footnote)
                            .foregroundColor(.gray)
                            .underline()
                    }
                    .padding([.top], 16)
                    
                    // The login button first opens the terms, the login starts with Continue
                    Button(action: {
                        isPresentingTermsPopUp = true
                    }){
                        LoginButtonView(
                            width: geometry.size.width,
                            height: geometry.size.height
                        )
                    }
                    .padding([.top], 16)
                    // Terms popup
                    .actionSheet(isPresented: $isPresentingTermsPopUp, content: {
                        ActionSheet(title: Text("Terms of Use"), message: Text("By clicking continue you are agree to terms of use (EULA)."), buttons: [.destructive(Text("Terms of Use"), action: {
                            Utilities.openLink(urlString: links.termsOfUse)
                        }),
                        .default(Text("Continue"), action: {
                            self.personalLogin(email: self.email, password: self.password)
                        }),
                        .cancel(Text("Cancel"))])
                    })
                    // Line between the email login and the other logins
                    DividerCustom(
                        color: Color(UIColor.lightGray).opacity(0.60),
                        length: Float(geometry.size.width)*(7/10),
                        width: 1
                    )
                    // Facebook, Google, email signup and Apple
                    SignupBar(
                        width: geometry.size.width,
                        height: geometry.size.width,
                        isHiddenLoginView: self.$isHiddenLoginView,
                        isHiddenChatView: self.$isHiddenChatView,
                        isHiddenSignupView: self.$isHiddenSignupView
                    )
                    .padding(.top, 20)
                }
                // Each time the login form appears
                .onAppear(perform: {
                    // To receive loginSuccessFull after a Google login
                    self.googleDelegate.delegate = self
                    self.onAppearLoginView()
                })
                .isHidden(self.isHiddenLoginView, remove: isHiddenLoginView)
                .zIndex(2)
                // Signup View
                SignupView(
                    width: geometry.size.width,
                    height: geometry.size.height,
                    isHiddenLoginView: self.$isHiddenLoginView,
                    isHiddenChatView: self.$isHiddenChatView,
                    isHiddenSignupView: self.$isHiddenSignupView
                )
                .isHidden(self.isHiddenSignupView, remove: self.isHiddenSignupView)
                .zIndex(1)
                
                // Chat, home and settings are all inside ChatView
                // Chat View
                ChatView(
                    width: geometry.size.width,
                    height: geometry.size.height,
                    isHiddenLoginView: self.$isHiddenLoginView
                )
                .isHidden(self.isHiddenChatView, remove: self.isHiddenChatView)
                .zIndex(0)
            }
        }
    }
            
    // Goes directly to the chat when the user is already logged in, if not prepares the phone
    func onAppearLoginView() {
        print("------ Login View State: \(self.isHiddenLoginView)")
        // Go to Chat View
        // is_login is written after create_agent worked
        if UserDefaults.standard.bool(forKey: "is_login") {
            // Loading the user saved in Core Data
            for userInfo in self.UserInformationCoreDataRead {
                self.userInformation.id = userInfo.id ?? "Error: ID not unwrapped succesfully onAppearLoginView()"
                self.userInformation.email = userInfo.email ?? ""
                self.userInformation.givenName = userInfo.givenName ?? ""
                self.userInformation.familyName = userInfo.familyName ?? ""
                self.userInformation.fullName =  (userInfo.givenName ?? "") + " " + (userInfo.familyName ?? "")
            }
            // A Facebook login does not save user_id, so the user stays on the login form here
            guard let id = UserDefaults.standard.string(forKey: "user_id") else {return}
            DispatchQueue.main.async {
                self.gotoDashboard(id)
            }
            return
        }
        
        // First time the app runs, creating an empty user that is not logged in
        // Set values on first application launch
        if UIApplication.isFirstLaunch() {
            let userInformationCoreDataWrite: User = User(context: self.moc)
            userInformationCoreDataWrite.isLoggedIn = false
            // A failed save is ignored
            try? self.moc.save()
        } else {
            // Load messages from cache if there is network connection
            // Logged out: loading the saved messages when there is no network. This block does not run on the main thread but it changes the messages
            NetworkStatus.checkNetworkStatus(completion: {netStat in
                let isNotConnected: Bool = !netStat["status"]!
                
                // status is always set by checkNetworkStatus
                if isNotConnected {
                    print("Loading messages from cache ...")
                    var messageNumber: Int = 0
                    if self.MessagesCoreDataRead.isEmpty != true {
                        for message in self.MessagesCoreDataRead {
                            self.loadMessageHistoryCache(message: message)
                            messageNumber += 1
                        }
                    }
                }
            })
            // Load user information from cache
        }
    }
    
    // Email login, called by Continue in the terms popup
    func personalLogin (email: String, password: String) {
        // Init login status
        // Moya calls us back on the main thread
        try? APIViewModel.shared.login(email: email, password: password) { user_id in
            self.checkAgentWith(user_id)
        } onFailure: { (error) in
            // Other errors like No Internet show nothing
            if error == "invalid_credentials" {
                self.loginError = "Wrong email or password"
            }
        }
    }
    
    // Makes sure the user has an agent, then opens the chat
    func checkAgentWith(_ user_id: String) {
        
        try? APIViewModel.shared.create_agent(user_id: user_id) {
            DispatchQueue.main.async {
                self.gotoDashboard(user_id)
            }
        } onFailure: { (e) in
            print(e)
        }
        
    }
    
    // Everything to do once we have a user_id: subscriptions, saving the user, loading the history, showing the chat
    func gotoDashboard(_ user_id: String) {
        // Check IAP Subscription
        // Loads the subscriptions of the App Store
        IAPManager.shared.initIAP(userID: user_id)
        // Save user information to cache
        // No user saved yet
        if UserInformationCoreDataRead.count == 0 {
            // Is not logged in
            let userInformationCoreDataWrite: User = User(context: self.moc)
            userInformationCoreDataWrite.isLoggedIn = true
            userInformationCoreDataWrite.id = user_id
            userInformationCoreDataWrite.email = email
            // Errors of the save are ignored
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
            userInformationCoreDataWrite.isLoggedIn = true
            userInformationCoreDataWrite.id = user_id
            userInformationCoreDataWrite.email = email
            DispatchQueue.main.async {
                try? self.moc.save()
            }
        }
        // This runs after self.email = "" below, so the email saved here is always empty
        // Save user information to RAM
        DispatchQueue.main.async {
            self.userInformation.isLoggedIn = true
            self.userInformation.id = user_id
            self.userInformation.email = self.email
        }
        // if connected to a network, load messages from server.
        // This runs again each time the network changes, because the monitor is never stopped
        NetworkStatus.checkNetworkStatus(completion: { netStat in
            if netStat["status"] == true {
                print("Loading messages from server ...")
                DispatchQueue.main.async {
                    // Update messages
                    self.updateMessageHistoryServer(userID: user_id)
                }
            }
        })
        // Emptying the form
        // Clear LoginView states
        self.email = ""
        self.password = ""
        self.loginResp = ""
        self.loginError = ""
        // Hiding the form and showing the chat
        DispatchQueue.main.async {
            self.isHiddenLoginView = true
            self.isHiddenSignupView = true
            self.isHiddenChatView = false
        }
        // Go to chat view
    }
    
    // Adds a message saved on the phone at the start of the list. The list goes from the newest to the oldest
    func loadMessageHistoryCache(message: Message) {
        if message.id != nil {
                self.messages.list.insert(["id": message.id ?? "", "content": message.content ?? "", "isCurrentUser": message.isCurrentUser], at: self.messages.list.startIndex)
        } else {
            print("-------- Error: Unable to unwrap message ID. message = \(message) for /BytePal/Screens/Authentication/LoginView.swift")
        }
    }
    
    // Loads the history of the server in the list
    func updateMessageHistoryServer(userID: String) {
        print("----------- load SERVER(LOGIN VIEW)")
        // The saved messages are deleted before we know if the server answers
        // Clear message cache
        for message in MessagesCoreDataRead {
            moc.delete(message)
        }
        try? self.moc.save()
        // Blocks the main thread until the server answers
        // Get messages from server
        guard let history = self.messages.getHistory(userID: userID) else {return}
        // Oldest first in the answer, each one is inserted at the start so the newest ends first
        // Load messages
        for message in history {
            self.loadMessageServer(message: message)
        }
    }
    
    // Adds one message of the server. type is "bot" for the chatbot, everything else is the user
    func loadMessageServer(message: [String: String]) {
        // Load messages into RAM
        let isCurrentUser = (message["type"] as? String) == "bot" ? false : true
            self.messages.list.insert(["id": UUID(), "content": message["text"] ?? "Error can't unwrap message text", "isCurrentUser": isCurrentUser], at: self.messages.list.startIndex)
        //  Toggle the user type
        // Not used after
        isCurrentUserLoadServer.toggle()
    }
    
}

// Link with GoogleDelegate
extension LoginView: google_login_delegate {
    // Google login is finished, opening the chat
    func loginSuccessFull(userID: String) {
        DispatchQueue.main.async {
            self.gotoDashboard(userID)
        }
    }
}
