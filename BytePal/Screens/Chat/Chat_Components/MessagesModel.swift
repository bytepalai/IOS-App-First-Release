//
//  MessageModel.swift
//  BytePal
//
//  Created by Scott Hom on 10/14/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

import Foundation
import SwiftUI

// Messages meta data
class Messages: ObservableObject, Identifiable {
    @Published var list: [[String: Any]] = [[String: Any]]()
    @Published var messagesLeft: Int = -1
    
    // Last message of the user or of the bot, nil when there is none. The list goes from the newest to the oldest
    func lastMessage(isCurrentUser: Bool) -> String? {
        return list.first { ($0["isCurrentUser"] as? Bool) == isCurrentUser }?["content"] as? String
    }
}
