//
//  Download.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/24/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//

// Downloads the reply of the bot. The voice is the body of the answer and the text is in the "text" header
import Foundation
import Alamofire
import AVFoundation

// Only holds downloadWav
class Download {
    
    // Sends parameters as JSON to url, saves the voice in Documents/voice.wav and gives (text, path) to completion
    static func downloadWav(url: String, parameters:Parameters,
                            completion: @escaping (String, String) -> Void) {

        // We say we want JSON, but a good answer is a wav file
        let headers: HTTPHeaders = [
            "Accept": "application/json"
        ]
        
        // Where to save the voice. Always the same file, so each reply replaces the one before
        let destination: DownloadRequest.Destination = { _, _ in
            let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            let fileURL = documentsURL.appendingPathComponent("voice.wav")
            return (fileURL, [.removePreviousFile, .createIntermediateDirectories])
            
        }

        // The body is JSON and the answer goes directly to the file
        AF.download(
            url,
            method: .post,
            parameters: parameters,
            encoding: JSONEncoding.default,
            headers: headers,
            to: destination)
            // Not used
            .downloadProgress(closure: { (progress) in
                //progress closure
                
            })
            // Runs on the main thread
            .responseData { response in
                // Without network nothing is called back and the chat stays on waiting
                if response.error == nil, let voicePath = response.fileURL?.path {
                    // The text of the bot is in the header "text"
                    if let message = response.response?.allHeaderFields["text"] as? String {
                        
                        completion(message, voicePath)
                        
                    // Bad request, only printed
                    } else if response.response?.statusCode == 400 {
                        print("Error: Bad request. HTTP Error: 400")
                    }
                    
                }
        }
        
    }
    
}
