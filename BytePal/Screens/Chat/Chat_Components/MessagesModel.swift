//
//  MessageModel.swift
//  BytePal
//
//  Created by Scott Hom on 10/14/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Messages of the chat, only in memory. Shared by all the screens
import Foundation
import SwiftUI

// Messages meta data
// Created by SceneDelegate
class Messages: ObservableObject, Identifiable {
    // Newest first. Each message is a dictionary with id (UUID), content (String) and isCurrentUser (Bool)
    @Published var list: [[String: Any]] = [[String: Any]]()
    // Not used, only reset at logout
    @Published var messagesLeft: Int = -1
}
