//
//  BytepalRequest.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/24/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//

// Sends a chat message to the server and gets the reply with its voice file. Called by MessageBarView
import Foundation
import AVFoundation
import Alamofire

// Only holds sendMessage
class MakeRequest {
    // POST /interact. completion receives the text of the bot and the path of the wav file on the phone
    // completion is never called when the request fails
    static func sendMessage(message: String,
                            userID: String,
                            completion: @escaping (String, String) -> Void) {

        // Prints the user_id
        print("----------- userID (SEND): \(userID)")
        
        var responseFromChatBot: String?
        var voicePath : String?
        //      Define header of POST Request
        // Address given to Alamofire below
        let urlRequest =  "\(API_HOSTNAME)/interact"
        
        // This request is built but never sent, Download.downloadWav makes its own
        var request = URLRequest(url: URL(string: "\(API_HOSTNAME)/interact")!,
                                 timeoutInterval: Double.infinity)
        
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpMethod = "POST"
        
        // type is "user" because the message comes from the user and not the bot
        //Define body of POST Request
        let parameters: Parameters = [
            "user_id": userID,
            "text":message,
            "type":"user"
        ]
        
        // The text and the voice come together in one answer
        Download.downloadWav(url: urlRequest, parameters:parameters){
            response1, response2 in
            responseFromChatBot = response1
            voicePath = response2
            completion(responseFromChatBot!, voicePath!)
        }
    }
    
}
