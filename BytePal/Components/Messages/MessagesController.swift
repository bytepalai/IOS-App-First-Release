//
//  MessagesController.swift
//  BytePal
//
//  Created by may on 8/27/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Old copy of the messages left calls. Not compiled, the good file is Screens/Chat/Chat_Components/MessagesController.swift
import Foundation

// Functions added to the Messages object
extension Messages {
    
    // POST /messages_left on the test server. Returns the number as text, crashes when the server does not answer
    func getMessagesLeft(userID: String) -> String {
            var messagesLeftResponse: String?
            // The semaphore blocks the caller until the answer is there
            let semaphore = DispatchSemaphore (value: 0)

    //      Define header of POST Request
            // TEST_SERVER_API_HOSTNAME does not exist anymore
            var request = URLRequest(url: URL(string: "\(TEST_SERVER_API_HOSTNAME)/messages_left")!,timeoutInterval: Double.infinity)
            request.addValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpMethod = "POST"
            
    //      Define body of POST Request
            // Body with the user_id
            let parameters = """
            {
            \"user_id\": \"\(userID)\"
            }
            """
            let dataPOST = parameters.data(using: .utf8)
            request.httpBody = dataPOST
            
    //      Define JSON response format
            // Expected answer
            struct responseStruct: Decodable {
                var messages_left: String
            }

    //      Create POST Request
            // Sending the request
            let task = URLSession.shared.dataTask(with: request) { data, response, error in
    //          Handle response
                // signal is not called here, so the caller waits forever without network
                guard let data = data else {
                    print(String(describing: error))
                    return
                }
                do {
                    // Reading messages_left and removing the spaces
                    let reponseObject = try JSONDecoder().decode(responseStruct.self, from: data)
                    let responseData: String = reponseObject.messages_left
                    messagesLeftResponse = responseData.trimmingCharacters(in: .whitespacesAndNewlines)
                } catch {
                    print(error)
                }
                semaphore.signal()
            }
        
            task.resume()
            // Waiting for the answer
            semaphore.wait()
            
            // Return loginStatus
            // Crashes when the answer could not be read
            return messagesLeftResponse!
    }
        
    // Older version with GET and no user_id. Returns -1 when the answer is not a number
    func getMessagesLeft() -> Int{
        var messagesLeftNum: Int = -1
        let semaphore = DispatchSemaphore (value: 0)

        // The address already had http, so this one is probably wrong
        var request = URLRequest(url: URL(string: "http://\(TEST_SERVER_API_HOSTNAME)/messages_left")!,timeoutInterval: Double.infinity)
        request.httpMethod = "GET"

        // Sending the request
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            guard let data = data else {
                // Same problem, waits forever without network
                print(String(describing: error))
                return
            }
            messagesLeftNum = Int(String(data: data, encoding: .utf8)!) ?? -1
            semaphore.signal()
        }

        task.resume()
        // Waiting for the answer
        semaphore.wait()
        return messagesLeftNum
    }

}
