//
//  SignupBar.swift
//  BytePal
//
//  Created by Scott Hom on 11/5/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Row with the 4 ways to login: Facebook, Google, email and Apple
import SwiftUI
import CoreData
import GoogleSignIn
import FBSDKCoreKit
import FBSDKLoginKit

// SignupBar (height: 40%)
// Passes the isHidden states to each button so they can change the screen
struct SignupBar: View {
    
    // Arguments
    var width: CGFloat?
    var height: CGFloat?
    
    // States (bindings)
    @Binding var isHiddenLoginView: Bool
    @Binding var isHiddenChatView: Bool
    @Binding var isHiddenSignupView: Bool

    var body: some View {
        HStack {

            // SignupBar (height: 10%, heighest is TextView)
            FacebookLoginButton(
                width: width,
                isHiddenLoginView: self.$isHiddenLoginView,
                isHiddenChatView: self.$isHiddenChatView
            )
            GoogleLoginButton(
                width: width,
                isHiddenLoginView: self.$isHiddenLoginView,
                isHiddenChatView: self.$isHiddenChatView
            )
            PersonalLoginButton(
                width: width,
                isHiddenLoginView: self.$isHiddenLoginView,
                isHiddenChatView: self.$isHiddenChatView,
                isHiddenSignupView: self.$isHiddenSignupView
            )
            AppleLoginButton(
                isHiddenLoginView: self.$isHiddenLoginView,
                isHiddenSignupView: self.$isHiddenSignupView,
                isHiddenChatView: self.$isHiddenChatView
            )
            
        }
            .padding(EdgeInsets(top: 0, leading: 0, bottom: (height ?? CGFloat(200))*0.30, trailing: 0))
    }
}
