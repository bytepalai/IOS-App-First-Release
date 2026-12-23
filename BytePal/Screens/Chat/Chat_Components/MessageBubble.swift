//
//  MessageBubble.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/25/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//

// One bubble of the chat, with a Report button on the messages of the bot
import SwiftUI

// Message bubble
struct MessageBubble: View {
    
    // Arguments
    
    //// Message text
    var message: String
    //// Indicates if the message is the curent user or chatbot
    var isCurrentUser: Bool
    @State var isPresenting = false
    @State var showReportedAlert = false
    
    var body: some View {
        // Green for the user, gray for the bot
        HStack {
            Text(message)
                .padding(12)
                .background(isCurrentUser ? convertHextoRGB(hexColor: greenColor) : convertHextoRGB(hexColor: "ccd6d3"))
                .foregroundColor(isCurrentUser ? Color.white : Color.black)
//                .background(convertHextoRGB(hexColor: "ccd6d3"))
//                .foregroundColor(Color.black)
                .cornerRadius(15)
                .shadow(color: convertHextoRGB(hexColor: "000000").opacity(app_settings.shadow), radius: 6, x: 3, y: 7)
                .font(.custom(fontStyle, size:18))
            // Empty button that only carries the alert, because IOS 13 shows only one alert per view
            Button(action: {
                
            }, label: {
                Text("")
            })
            .alert(isPresented: $showReportedAlert, content: {
                Alert(title: Text("Success"), message: Text("We have received your request."), dismissButton: .cancel(Text("OK")))
            })
            
            // Report button, hidden on the messages of the user
            Button(action: {
                self.isPresenting = true
            }){
                Text("Report")
            }
            .padding(EdgeInsets(top: 0, leading: 4, bottom: 0, trailing: 0))
            .isHidden(isCurrentUser, remove: isCurrentUser)
            // Asking before sending the report
            .alert(isPresented: $isPresenting, content: {
                Alert(title: Text("Report Message?"), message: Text("Your feedback is really important to us. Your feedback will help us to improve communication."), primaryButton: .destructive(Text("Report"), action: {
                    self.reportMessage()
                }), secondaryButton: .cancel(Text("Cancel")))
            })
        }
    }
    
    // Sends the message to /report and thanks the user. Nothing is shown when it fails
    func reportMessage() {
        APIViewModel.shared.reportMessage(message: self.message) {
            DispatchQueue.main.async {
                self.showReportedAlert = true
            }
        }
    }
}

// Preview in Xcode
struct MessageBubble_Previews: PreviewProvider {
    static var previews: some View {
        MessageBubble(message:"Good, morning to you to John",isCurrentUser:false)
    }
}
