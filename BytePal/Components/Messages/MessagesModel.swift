//
//  MessagesModel.swift
//  BytePal
//
//  Created by may on 8/27/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Old copy of the Messages object. Not compiled, the good file is Screens/Chat/Chat_Components/MessagesModel.swift
import Foundation

// Use this for mainting message history between views
class Messages: ObservableObject {
    // Each message is a dictionary with id, content and isCurrentUser
    @Published var list: [[String: Any]] = [[String: Any]]()
    // -1 means we don't know yet
    @Published var messagesLeft: Int = -1
    // Last messages, only in this old version
    @Published var lastMessages: [String] = [String]()
}
