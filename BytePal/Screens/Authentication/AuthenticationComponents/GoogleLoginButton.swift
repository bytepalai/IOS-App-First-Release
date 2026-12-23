//
//  GoogleLoginButton.swift
//  BytePal
//
//  Created by Scott Hom on 11/5/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

import SwiftUI
import CoreData
import GoogleSignIn

// GoogleLoginButton (height: 7%)
struct GoogleLoginButton: View {
    
    // Arguments
    var width: CGFloat?
    @Binding var isHiddenLoginView: Bool
    @Binding var isHiddenChatView: Bool
    
    // Core Data
    var container: NSPersistentContainer!
    @FetchRequest(entity: User.entity(), sortDescriptors: []) var UserInformationCoreDataRead: FetchedResults<User>
    @FetchRequest(entity: Message.entity(), sortDescriptors: []) var MessagesCoreDataRead: FetchedResults<Message>
    @Environment(\.managedObjectContext) var moc
    
    // Environment Object
    @EnvironmentObject var messages: Messages
    @EnvironmentObject var userInformation: UserInformation
    @EnvironmentObject var googleDelegate: GoogleDelegate

    // States (Bindings)
    @State var isPresentingTermsPopUp = false
    // Popup when the login did not work
    @State var isShowingLoginError = false
    @State var loginError: String = ""
    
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
            .actionSheet(isPresented: $isPresentingTermsPopUp, content: {
                        ActionSheet(title: Text("Terms of Use"), message: Text("By clicking continue you are agree to terms of use (EULA)."), buttons: [.destructive(Text("Terms of Use"), action: {
                            Utilities.openLink(urlString: links.termsOfUse)
                        }),
                        .default(Text("Continue"), action: {
                            self.signInWithGoogle()
                        }),
                        .cancel(Text("Cancel"))])
                    })
            .alert(isPresented: $isShowingLoginError, content: {
                Alert(title: Text("Error"), message: Text(self.loginError), dismissButton: .default(Text("OK")))
            })
        }
    }
    
    // After a login GoogleDelegate calls LoginView, which opens the chat
    func signInWithGoogle() {
        self.googleDelegate.signIn { error in
            if let error = error {
                self.loginError = error
                self.isShowingLoginError = true
            }
        }
    }


    
    

}
