//
//  Settings.swift
//  BytePal
//
//  Created by Scott Hom on 7/8/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Settings screen: share, email, terms, privacy and logout
import SwiftUI
import CoreData

// The isHidden states are given to the bar at the bottom
struct AccountSettingsView: View {
    
    // Arguments
    
    let width: CGFloat?
    let height: CGFloat?
    
    // Constats
    var email: String = ""
    
    //// Contorl which view is beign shown
    @Binding var isHiddenUserBar: Bool
    @Binding var isHiddenLoginView: Bool
    @Binding var isHiddenHomeView: Bool
    @Binding var isHiddenChatView: Bool
    @Binding var isHiddenAccountSettingsView: Bool
    
    // BytePal Objects
    
    //// Controller indicate sign in status
    // Logs out of Facebook or Google
    var socialMediaAuth: SocialMediaAuth = SocialMediaAuth()
    
    
    
    // Core Data
    // Never set
    var container: NSPersistentContainer!
    // Messages and user saved on the phone, deleted at logout
    @FetchRequest(entity: Message.entity(), sortDescriptors: []) var MessagesCoreDataRead: FetchedResults<Message>
    @FetchRequest(entity: User.entity(), sortDescriptors: []) var UserInformationCoreDataRead: FetchedResults<User>
    @Environment(\.managedObjectContext) var moc
    
    // Environment Object
    @EnvironmentObject var userInformation: UserInformation
    @EnvironmentObject var messages: Messages
    
    // States
    @State var isShowingChatView: Bool = false
    @State var name: String = ""

    // Share at the top, then the list, then the bar
    var body: some View {
        
        VStack {
            
            // Share button
            ShareViewAccountSettings(width: (width ?? 100))
                
            GeometryReader { proxy in
                
                // Settigns
                List {
                    
                    // User email
                    // The email saved at login, or the one in memory
                    TitleWithSubTitleCell(title: "Email", subTitle: UserDefaults.standard.string(forKey: "user_email") ?? self.userInformation.email)
                    
                    // Terms and conditions
                    // The names must stay the same as in getWebURL below
                    TextLink(name: "Terms and Conditions")
                    
                    // Privacy Policy
                    TextLink(name: "Privacy Policy")
                    
                    // Logout button
                    // Logout has no confirmation
                    Button(action: {
                        self.logout()
                    }, label: {
                        Text("Logout")
                            .foregroundColor(.darkRed)
                            .fontWeight(.bold)
                    })
                        .buttonStyle(TransparentBackgroundButtonStyle(backgroundColor: .appLightGray))
                        .frame(height: 50, alignment: .center)
                        .cornerRadius(10)
                        .shadow(radius: 2)
                        .padding()
                    
                }
                .frame(width: proxy.size.width - 20, height: proxy.size.height + proxy.size.height/10, alignment: .center)
                .cornerRadius(20, antialiased: true)
                .shadow(radius: 0.5)
                .offset(x: 10, y: -proxy.size.height/6)
            }
                .background(Color.appLightGray)
                .edgesIgnoringSafeArea(.all)
                .onAppear(perform: {
                    // Prints the email of the user
                    print("------ email(AccountSettings): \(self.userInformation.email)")
                })
            
            // Bar at the bottom
            NavigationBar(
                width: width!,
                height: height!*0.10,
                isHiddenHomeView: self.$isHiddenHomeView,
                isHiddenChatView: self.$isHiddenChatView,
                isHiddenAccountSettingsView: self.$isHiddenAccountSettingsView
            )
            
        }
            .navigationBarTitle("")
            .navigationBarHidden(true)
        
    }
    
    // Deletes everything about the user on the phone and starts the app again from the login
    func logout() {
        // Set all other account logout status
        // Closing the Facebook or Google session
        socialMediaAuth.logout(personalLoginStatus: self.userInformation.isLoggedIn)
        
        // Clear user information on logout
        // Deleting the user and its messages in Core Data
        for userInformation in UserInformationCoreDataRead {
            moc.delete(userInformation)
        }
        for message in MessagesCoreDataRead {
            moc.delete(message)
        }
        DispatchQueue.main.async {
            try? self.moc.save()
        }
        
        // fullName is not cleared but the objects are created again below
        // Clear Environment Object
        self.userInformation.id = ""
        self.userInformation.email = ""
        self.userInformation.givenName = ""
        self.userInformation.familyName = ""
        
        //// Messages
        self.messages.list = [[String: Any]]()
        self.messages.messagesLeft = -1
        
        // A user that is not logged in, so the next login knows it can replace it
        // Set personal login status to logged out
        let userInformationCoreDataWrite: User = User(context: self.moc)
        userInformationCoreDataWrite.isLoggedIn = false
        DispatchQueue.main.async {
            try? self.moc.save()
        }
        for userInfo in UserInformationCoreDataRead {
            print("------------ LOGOUT (status): \(userInfo.isLoggedIn)")
        }
        self.userInformation.isLoggedIn = false
        
        // Got Login View
//        self.isHiddenUserBar = true
//        self.isHiddenHomeView = true
//        self.isHiddenChatView = true
//        self.isHiddenAccountSettingsView = true
//        self.isHiddenLoginView = false
        // Next launch shows the login form
        UserDefaults.standard.setValue(false, forKey: "is_login")
        UserDefaults.standard.removeObject(forKey: "user_email")
        UserDefaults.standard.removeObject(forKey: "user_id")
        // Building the whole screen again with new shared objects
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            if let sceneDelegate = scene.delegate as? SceneDelegate {
                sceneDelegate.setKeyWindow(scene)
            }
        }
        
    }

}

//MARK: Extracted Views
// A title with a text under it
struct TitleWithSubTitleCell: View {
    var title: String
    var subTitle: String
    
    var body: some View {
        VStack(alignment: .leading ,spacing: 10) {
            Text(title)
                .bold()
            Text(subTitle)
        }
        .padding([.top, .bottom], 20)
    }
}

// A text that opens a web page. name must be Terms and Conditions or Privacy Policy
struct TextLink: View {
    var name: String
    @State var isShowingDetail: Bool = false
    
    var body: some View {
        Button(action: {
            // Opening the page in WebView
            self.isShowingDetail.toggle()
        }, label: {
            Text(name)
        })
            .sheet(
                isPresented: self.$isShowingDetail,
                content: {
                    WebView(url: URL(string: self.getWebURL(name: name))!)
                }
            )
            .padding([.top, .bottom], 20)
    }
}

// Gives the page for a link
extension TextLink {
    // Old version with WebKit, not used
    func getWebPage(name: String) -> Page{
        var url: String = ""
        
        if name == "Terms and Conditions" {
            url = termsAndConditions
        } else if name == "Privacy Policy" {
            url = privacyPolicy
        } else {
            url = "Error"
        }
        
        return Page(request: URLRequest(url: URL(string: url)!))
    }
    
    // Returns the url of the link. Another name gives "Error", which is not a web address
    func getWebURL(name: String) -> String{
        var url: String = ""
        
        if name == "Terms and Conditions" {
            url = termsAndConditions
        } else if name == "Privacy Policy" {
            url = privacyPolicy
        } else {
            url = "Error"
        }
        
        return url
    }
}

// Old preview
//struct AccountSettingsView_Previews: PreviewProvider {
//    static var previews: some View {
//        Group {
//            AccountSettingsView()
//        }
//    }
//}
//
