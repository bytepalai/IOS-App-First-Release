//
//  AppleLoginView.swift
//  BytePal
//
//  Created by Scott Hom on 11/24/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Official Apple button for SwiftUI, not used. The app has its own image instead
import SwiftUI
import AuthenticationServices

// Wrap UIKit Apple Login View 
// Not used. Usually this is a struct and not a class
final class SignInWithApple: UIViewRepresentable {
  // Creates the button
  func makeUIView(context: Context) -> ASAuthorizationAppleIDButton {
    return ASAuthorizationAppleIDButton()
  }
  
  // Nothing to update
  func updateUIView(_ uiView: ASAuthorizationAppleIDButton, context: Context) {
  }
}
