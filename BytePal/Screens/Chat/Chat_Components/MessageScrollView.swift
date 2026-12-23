//
//  MessageScrollView.swift
//  BytePal
//
//  Created by Scott Hom on 11/24/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// List of the messages of the chat, the newest at the bottom
import SwiftUI

// Reads the list of Messages, which goes from the newest to the oldest
struct MessageScrollView: View {
    
    // Arguments
    var width: CGFloat?
    var height: CGFloat?
    
    // Environment Object
    
    //// Message list
    @EnvironmentObject var messages: Messages
    // Observable Objects
    
    //// Keyboard state and attributes
    //    @ObservedObject var keyboard = KeyboardResponder()

    var body: some View {
        // The list and each message are turned by 180 degrees, so the first of the list is at the bottom
        // Render messages (height: 72%)
        // LazyVStack only draws the visible messages, it needs IOS 14
        if #available(iOS 14.0, *) {
            ScrollView {
                LazyVStack(spacing: 0) {
                    // id must be a UUID and isCurrentUser a Bool, if not the app crashes here
                    ForEach((0 ..< self.messages.list.count), id: \.self) { i in
                        // Message
                        MessageView(id: self.messages.list[i]["id"] as! UUID, message: MessageInformation(content: (self.messages.list[i]["content"] as? String) ?? "", isCurrentUser: self.messages.list[i]["isCurrentUser"] as! Bool))
                            .rotationEffect(.radians(.pi))
                            .buttonStyle(PlainButtonStyle())
                    }
                }
            }
            .rotationEffect(.radians(.pi))
        // Same thing with a List for IOS 13
        } else {
            List {
                ForEach((0 ..< self.messages.list.count), id: \.self) { i in
                    // Message
                    MessageView(id: self.messages.list[i]["id"] as! UUID, message: MessageInformation(content: (self.messages.list[i]["content"] as? String) ?? "", isCurrentUser: self.messages.list[i]["isCurrentUser"] as! Bool))
                        .rotationEffect(.radians(.pi))
                        .buttonStyle(PlainButtonStyle())
                }
                
            }
            .frame(
                width: (width ?? CGFloat(100))
            )
            .listSeparatorStyle(style: .none)
            .rotationEffect(.radians(.pi))
            .onAppear {
                UITableView.appearance().separatorStyle = .none
                print("----- messages (ScrollView): ")
                // Prints all the messages of the user
                print(messages.list)
            }
            .onTapGesture(perform: {
            })
        }
    }
}


// Changes the lines between the rows of all the lists of the app
struct ListSeparatorStyle: ViewModifier {
    
    let style: UITableViewCell.SeparatorStyle
    
    // Applied when the list appears
    func body(content: Content) -> some View {
        content
            .onAppear() {
                UITableView.appearance().separatorStyle = self.style
            }
    }
}
// Added to View so it can be used like a normal modifier
extension View {
    
    // Shortcut for the modifier above
    func listSeparatorStyle(style: UITableViewCell.SeparatorStyle) -> some View {
        ModifiedContent(content: self, modifier: ListSeparatorStyle(style: style))
    }
}
