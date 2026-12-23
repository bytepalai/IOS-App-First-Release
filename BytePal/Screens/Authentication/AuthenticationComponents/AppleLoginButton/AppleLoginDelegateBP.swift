//
//  AppleLoginView.swift
//  BytePal
//
//  Created by Scott Hom on 11/24/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Receives the answer of Apple and gives it to AppleLoginButtonView as a list of texts
import UIKit
import AuthenticationServices
import Contacts

// userData is called with [email, first name, last name, Apple id, "true"] for a new user or [Apple id, "true"] for a known one
class AppleLoginDelegateBP: NSObject, ObservableObject {
    
    // Arguments
    // Window that shows the popup
    private weak var window: UIWindow!
    
    // Personal defined closure
    private let userData: ([String]) -> Void
    
    // Not used
    // Constants
    let numSharedDataVar: Int = 5
    
    // Observable Objects
    @Published var email: String = ""
    @Published var givenName: String = ""
    @Published var familyName: String = ""
    @Published var userIdentifier: String = ""
    @Published var signedIn: Bool = false
    
    // window comes from the button, data is the closure that gets the list
    init(window: UIWindow?, data: @escaping([String]) -> Void) {
        self.window = window
        self.userData = data
  }
}

// Answers of Apple
extension AppleLoginDelegateBP: ASAuthorizationControllerDelegate {
  // First login: Apple gives the name and the email
  private func registerNewAccount(credential: ASAuthorizationAppleIDCredential) {
    // 1
    
    print("----- new")
    
    // email and fullName were checked before, see authorizationController
    let userInformationApple = UserData(email: credential.email!,
                            name: credential.fullName!,
                            identifier: credential.user)
    
    
    var userDataArray: [String] = [String]()
    
    self.email = String(userInformationApple.email)
    // These 2 crash when the Apple account has no first or last name
    self.givenName = String(userInformationApple.name.givenName!)
    self.familyName = String(userInformationApple.name.familyName!)
    self.userIdentifier = String(userInformationApple.identifier)
    
    // 3
    // Always true, WebApi.Register does nothing
    do {
    
        let success = try WebApi.Register(user: userInformationApple,
                                        identityToken: credential.identityToken,
                                        authorizationCode: credential.authorizationCode)
    
        // Never empty here because this function only runs when there is an email
        // Parse sign in status and user information
        if self.email == nil || self.email == "" {
            
            // Not all user information returned from Apple
            userDataArray.append(self.userIdentifier)
            userDataArray.append("true")
    
        } else {
            
            // All user information returned from Apple
            userDataArray.append(self.email)
            userDataArray.append(self.givenName)
            userDataArray.append(self.familyName)
            userDataArray.append(self.userIdentifier)
            userDataArray.append("true")
    
        }

        // Going back to the button
        // Handle sign in status and user information
        self.userData(userDataArray)

    // Can't happen today because Register never fails
    } catch {

        // Error Apple Login or Store to Keychain
        userDataArray.append("false")
        self.userData(userDataArray)
        
    }
    
  }

  // Known user: Apple only gives its id
  private func signInWithExistingAccount(credential: ASAuthorizationAppleIDCredential) {
    // You *should* have a fully registered account here.  If you get back an error from your server
    // that the account doesn't exist, you can look in the keychain for the credentials and rerun setup

    // if (WebAPI.Login(credential.user, credential.identityToken, credential.authorizationCode)) {
    //   ...
    // }
    
    print("----- existing")
    
    let identifier: String = credential.user
    
    var userDataArray: [String] = [String]()
    userDataArray.append(identifier)
    userDataArray.append("true")
    self.userData(userDataArray)
  }

  // Login with a password saved in the keychain, only possible with performExistingAccountSetupFlows
  private func signInWithUserAndPassword(credential: ASPasswordCredential) {
    // You *should* have a fully registered account here.  If you get back an error from your server
    // that the account doesn't exist, you can look in the keychain for the credentials and rerun setup

    // if (WebAPI.Login(credential.user, credential.password)) {
    //   ...
    // }
    let identifier: String = credential.user
    
    var userDataArray: [String] = [String]()
    userDataArray.append(identifier)
    userDataArray.append("true")
    self.userData(userDataArray)
  }
  
  // Called by Apple when the login worked
  func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
    switch authorization.credential {
    case let appleIdCredential as ASAuthorizationAppleIDCredential:
      // The email is only there the first time
      if let _ = appleIdCredential.email, let _ = appleIdCredential.fullName {
        registerNewAccount(credential: appleIdCredential)
      } else {
        signInWithExistingAccount(credential: appleIdCredential)
      }

      break
      
    case let passwordCredential as ASPasswordCredential:
      signInWithUserAndPassword(credential: passwordCredential)

      break
      
    default:
      break
    }
  }
  
  // Cancelled or failed, nothing is shown
  func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
    // Handle error.
  }

    
}

// Tells Apple where to show the popup
extension AppleLoginDelegateBP: ASAuthorizationControllerPresentationContextProviding {
  // Returns the window given by the button
  func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
    // window is nil because nobody sets it, so this line crashes when Apple asks for it
    return self.window
  }
}
