//
//  ChatModel.swift
//  BytePal
//
//  Created by Scott Hom on 8/4/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// User shown by the screens, only in memory
import Foundation

// User information meta data
// Created by SceneDelegate and filled after each login. id is our user_id
class UserInformation: ObservableObject {
    @Published var id: String = ""
    @Published var email: String = ""
    @Published var givenName: String = ""
    @Published var familyName: String = ""
    @Published var fullName: String = ""
    // Not used, the home screen keeps its own text
    @Published var messagesLeft: Int = 0
    @Published var isLoggedIn: Bool = false
}
