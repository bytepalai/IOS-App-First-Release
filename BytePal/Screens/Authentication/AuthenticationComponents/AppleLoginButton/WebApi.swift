//
//  AppleLoginView.swift
//  BytePal
//
//  Created by Scott Hom on 11/24/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Left from the tutorial, the real call to our server is in AppleLoginButtonView.swift
import Foundation

// Only holds Register
struct WebApi {
  // Always returns true and does not use the tokens of Apple
  static func Register(user: UserData, identityToken: Data?, authorizationCode: Data?) throws -> Bool {
    return true
  }
}
