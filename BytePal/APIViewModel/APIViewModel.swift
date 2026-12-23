//
//  ViewControllerViewModel.swift
//  CargoLine
//
//  Created by Zain
//  Copyright © 2020 ZeeTech. All rights reserved.
//

// One function per call to the BytePal API made with Moya: login, register, create_agent, interact, history, image_interact, emoji, report
// The other calls (facebook, google, appleSignIn, messages_left, save_receipt) are in their own files
// Moya calls onSuccess and onFailure on the main thread
import Foundation

// Use APIViewModel.shared, there is only one object
class APIViewModel: NSObject {
    static let shared = APIViewModel()
    
    // Private so nobody creates a second one
    private override init() {
    }
    /// ErrorHandling Experiment in first time.
    // Errors thrown inside this file only
    enum LoginErrors: Error {
        case invalidResponse
        case failToParse
        case invalidDowncasting
        case invalid_credentials
    }
    /**
     This method will call login api,download user data into Model.
     It has two Clousers will be called in Controller.
     - Parameter email: The User email in String formate.
     - Parameter password: Password entered by user in string formate.
     - Parameter onSuccess: If everything goes right.
     - Parameter onFailure: In case of any error.
     - Returns: Nothing.
     */
    // POST /login. Gives the user_id to onSuccess, or one of invalid_credentials, No Internet, Something went wrong to onFailure
    func login(email: String, password: String, onSuccess: @escaping (_ userID: String) -> Void, onFailure: @escaping (_ error: String) -> Void) throws {
        // The email is saved before we know if the login worked
        UserDefaults.standard.setValue(email, forKey: "user_email")
        MoyaApiManager.shared.provider.request(.login(email: email, password: password)) { (result) in
            switch result {
                
            case let .success(moyaResponse):
                let statusCode = moyaResponse.statusCode
                switch statusCode {
                case 200:
                    // A wrong password can come back as the plain text "Wrong Password", then mapJSON fails and we go to the catch
                    do {
                        // No callback at all when the answer has no user_id, the screen just stays there
                        guard let response = try moyaResponse.mapJSON() as? [String:Any] else {return}
                        // Prints the full answer, with the user_id
                        print(response)
                        guard let id = response["user_id"] as? String else {return}
                        // The user_id is the only thing the API asks for later, so whoever has it can act as the user
                        UserDefaults.standard.setValue(id, forKey: "user_id")
                        // is_login makes LoginView skip the login form at the next launch
                        UserDefaults.standard.setValue(true, forKey: "is_login")
                        onSuccess(id)
                    } catch {
                        onFailure("invalid_credentials")
                    }
                // Any other status is shown as wrong credentials, even an error 500 of the server
                default:
                    do {
                      // Kept for debugging
                      //  let dic = try! moyaResponse.mapJSON()
                    //    print(dic)
                        let _ = try moyaResponse.mapString()
                        onFailure("invalid_credentials")
                    } catch {
                        onFailure("Something went wrong")
                    }
                }
            // No network or timeout
            case let .failure(error):
                print(error.errorDescription ?? "Error")
                onFailure("No Internet")
            }
        }
    }
    /**
     This method will call register api.
     It has two Clousers will be called in Controller.
     - Parameter email: The User email in String formate.
     - Parameter password: Password entered by user in string formate.
     - Parameter first_name: First name of user in string formate.
     - Parameter last_name: Last name of user in string formate.
     - Parameter onSuccess: If everything goes right.
     - Parameter onFailure: In case of any error.
     - Returns: Nothing.
     */
    // POST /register. Creates the account with email and password and gives the user_id to onSuccess
    func register(first_name: String, last_name: String, email: String, password: String, onSuccess: @escaping (_ user_id: String) -> Void, onFailure: @escaping (_ error: String) -> Void) throws {
        // Saved before the answer, same as in login
        UserDefaults.standard.setValue(email, forKey: "user_email")
        MoyaApiManager.shared.provider.request(.register(first_name: first_name, last_name: last_name, email: email, password: password)) { (result) in
            switch result {
                
            case let .success(moyaResponse):
                let statusCode = moyaResponse.statusCode
                switch statusCode {
                case 200:
                    // When the email is taken the server can answer in plain text, then the JSON parsing fails and we answer already_exist
                    do {
                        guard let response = try moyaResponse.mapJSON() as? [String:Any] else {return}
                        print(response)
                        // No callback when user_id is missing
                        guard let id = response["user_id"] as? String else {return}
                        UserDefaults.standard.setValue(id, forKey: "user_id")
                        onSuccess(id)
                    } catch {
                        onFailure("already_exist")
                    }
                // Other status codes are also reported as already_exist
                default:
                    do {
                        let _ = try moyaResponse.mapString()
                        onFailure("already_exist")
                    } catch {
                        onFailure("Something went wrong")
                    }
                }
            // No network or timeout
            case let .failure(error):
                print(error.errorDescription ?? "Error")
                onFailure("No Internet")
            }
        }
    }
    /**
     This method will call create_agent api,
     It has two Clousers will be called in Controller.
     - Parameter user_id: The User id of the user in String formate.
     - Parameter onSuccess: If everything goes right.
     - Parameter onFailure: In case of any error.
     - Returns: Nothing.
     */
    // POST /create_agent. Creates the chatbot agent of this user on the server, must be done before the first message
    func create_agent(user_id: String, onSuccess: @escaping () -> Void, onFailure: @escaping (_ error: String) -> Void) throws {
        MoyaApiManager.shared.provider.request(.create_agent(user_id: user_id)) { (result) in
            switch result {
                
            case let .success(moyaResponse):
                let statusCode = moyaResponse.statusCode
                switch statusCode {
                // The answer is plain text, "New Agent created" or that it already exists. Both are fine
                case 200:
                    do {
                        let response = try moyaResponse.mapString()
                        print(response)
                        // From here the app opens directly on the chat
                        UserDefaults.standard.setValue(true, forKey: "is_login")
                        onSuccess()
                    } catch {
                        onFailure("Something went wrong")
                    }
                // Error status, trying to read status_message from the JSON
                default:
                    do {
                      //  let dic = try! moyaResponse.mapJSON()
                    //    print(dic)
                        guard let dict: [String: Any] = try moyaResponse.mapJSON() as? [String: Any] else {throw LoginErrors.invalidResponse}
                        guard let message = dict["status_message"] else {throw LoginErrors.invalidResponse}
                        onFailure(message as? String ?? "No Value")
                    } catch {
                        onFailure("Something went wrong")
                    }
                }
            // No network or timeout
            case let .failure(error):
                print(error.errorDescription ?? "Error")
                onFailure("No Internet")
            }
        }
    }
    /**
     This method will call register api.
     It has two Clousers will be called in Controller.
     - Parameter user_id: The UserID of user  in String formate.
     - Parameter text: Message text  entered by user in string formate.
     - Parameter onSuccess: If everything goes right.
     - Parameter onFailure: In case of any error.
     - Returns: Nothing.
     */
    // POST /interact without the audio. Nothing calls it, the chat uses MakeRequest.sendMessage which also downloads the voice
    func sendMessage(text: String, type: String, onSuccess: @escaping () -> Void, onFailure: @escaping (_ error: String) -> Void) {
        // Empty user_id when nobody saved it, which is the case after a Facebook login
        let id = UserDefaults.standard.string(forKey: "user_id") ?? ""
        
        MoyaApiManager.shared.provider.request(.interact(user_id: id, text: text, type: type)) { (result) in
            switch result {
                
            case let .success(moyaResponse):
                let statusCode = moyaResponse.statusCode
                switch statusCode {
                case 200:
                   // The reply of the bot is not read here
                   onSuccess()
                // Error status, trying to read status_message from the JSON
                default:
                    do {
                      //  let dic = try! moyaResponse.mapJSON()
                    //    print(dic)
                        guard let dict: [String: Any] = try moyaResponse.mapJSON() as? [String: Any] else {
                            onFailure("Failed to parse")
                            return
                        }
                        guard let message = dict["status_message"] else {
                            onFailure("Failed to parse")
                            return
                        }
                        onFailure(message as? String ?? "No Value")
                    } catch {
                        onFailure("Something went wrong")
                    }
                }
            case let .failure(error):
                print(error.errorDescription ?? "Error")
                onFailure("No Internet")
            }
        }
    }
    /**
     This method will call register api.
     It has two Clousers will be called in Controller.
     - Parameter user_id: The UserID of user  in String formate.
     - Parameter text: Message text  entered by user in string formate.
     - Parameter onSuccess: If everything goes right.
     - Parameter onFailure: In case of any error.
     - Returns: Nothing.
     */
    // POST /history. Only checks that the call works, the messages in the answer are not used
    func historyMessage(onSuccess: @escaping () -> Void, onFailure: @escaping (_ error: String) -> Void) {
        // user_id saved at login
        let id = UserDefaults.standard.string(forKey: "user_id") ?? ""
        
        MoyaApiManager.shared.provider.request(.history(user_id: id)) { (result) in
            switch result {
                
            case let .success(moyaResponse):
                let statusCode = moyaResponse.statusCode
                switch statusCode {
                case 200:
                   // The body is ignored, use getHistory in MessagesController.swift to read the messages
                   onSuccess()
                // Error status, trying to read status_message from the JSON
                default:
                    do {
                      //  let dic = try! moyaResponse.mapJSON()
                    //    print(dic)
                        guard let dict: [String: Any] = try moyaResponse.mapJSON() as? [String: Any] else {
                            onFailure("Failed to parse")
                            return
                        }
                        guard let message = dict["status_message"] else {
                            onFailure("Failed to parse")
                            return
                        }
                        onFailure(message as? String ?? "No Value")
                    } catch {
                        onFailure("Something went wrong")
                    }
                }
            case let .failure(error):
                print(error.errorDescription ?? "Error")
                onFailure("No Internet")
            }
        }
    }
    /**
     This method will call register api.
     It has two Clousers will be called in Controller.
     - Parameter user_id: The UserID of user  in String formate.
     - Parameter text: Message text  entered by user in string formate.
     - Parameter onSuccess: If everything goes right.
     - Parameter onFailure: In case of any error.
     - Returns: Nothing.
     */
    // POST /image_interact. Sends the picture as multipart and gives the caption written by the bot to onSuccess
    // imageData is a jpeg, without it only the fields are sent
    func imageInteract(imageData: Data?, onSuccess: @escaping (_ message: String) -> Void, onFailure: @escaping (_ error: String) -> Void) {
        // user_id saved at login
        let id = UserDefaults.standard.string(forKey: "user_id") ?? ""
        // The personality is always Happy
        let params: [String: Any] = ["personality": "Happy",
                                     "user_id": id]
        // Prints the user_id
        print(params)
        MoyaApiManager.shared.provider.request(.imageInteract(image: imageData, params: params)) { (result) in
            switch result {
                
            case let .success(moyaResponse):
                let statusCode = moyaResponse.statusCode
                switch statusCode {
                case 200:
                    do {
                        // No callback when there is no caption, the waiting bubble stays on the screen
                        guard let response = try moyaResponse.mapJSON() as? [String:Any] else {return}
                        print(response)
                        guard let message = response["caption"] as? String else {return}
                        onSuccess(message)
                    } catch {
                        onFailure("Something went wrong")
                    }
                // Error status, trying to read status_message from the JSON
                default:
                    do {
                      //  let dic = try! moyaResponse.mapJSON()
                    //    print(dic)
                        guard let dict: [String: Any] = try moyaResponse.mapJSON() as? [String: Any] else {
                            onFailure("Failed to parse")
                            return
                        }
                        guard let message = dict["status_message"] else {
                            onFailure("Failed to parse")
                            return
                        }
                        onFailure(message as? String ?? "No Value")
                    } catch {
                        onFailure("Something went wrong")
                    }
                }
            case let .failure(error):
                print(error.errorDescription ?? "Error")
                onFailure("No Internet")
            }
        }
    }
    /**
     This method will call register api.
     It has two Clousers will be called in Controller.
     - Parameter user_id: The UserID of user  in String formate.
     - Parameter text: Message text  entered by user in string formate.
     - Parameter onSuccess: If everything goes right.
     - Parameter onFailure: In case of any error.
     - Returns: Nothing.
     */
    // POST /emoji. Asks for an emoji that fits the text and gives it to onSuccess
    func sendEmoji(text: String, onSuccess: @escaping (_ message: String) -> Void, onFailure: @escaping (_ error: String) -> Void) {
        // user_id saved at login
        let id = UserDefaults.standard.string(forKey: "user_id") ?? ""
        MoyaApiManager.shared.provider.request(.emoji(text: text, user_id: id)) { (result) in
            switch result {
                
            case let .success(moyaResponse):
                let statusCode = moyaResponse.statusCode
                switch statusCode {
                case 200:
                    do {
                        // No callback when the answer has no emoji
                        guard let response = try moyaResponse.mapJSON() as? [String:Any] else {return}
                        print(response)
                        guard let message = response["emoji"] as? String else {return}
                        onSuccess(message)
                    } catch {
                        onFailure("Something went wrong")
                    }
                // Error status, trying to read status_message from the JSON
                default:
                    do {
                      //  let dic = try! moyaResponse.mapJSON()
                    //    print(dic)
                        guard let dict: [String: Any] = try moyaResponse.mapJSON() as? [String: Any] else {
                            onFailure("Failed to parse")
                            return
                        }
                        guard let message = dict["status_message"] else {
                            onFailure("Failed to parse")
                            return
                        }
                        onFailure(message as? String ?? "No Value")
                    } catch {
                        onFailure("Something went wrong")
                    }
                }
            case let .failure(error):
                print(error.errorDescription ?? "Error")
                onFailure("No Internet")
            }
        }
    }
    /**
     This method will call register api.
     It has two Clousers will be called in Controller.
     - Parameter user_id: The UserID of user  in String formate.
     - Parameter text: Message text  entered by user in string formate.
     - Parameter onSuccess: If everything goes right.
     - Parameter onFailure: In case of any error.
     - Returns: Nothing.
     */
    // POST /report. Reports a bad message of the bot, both callbacks are optional
    func reportMessage(message: String, onSuccess: (() -> Void)? = nil, onFailure: ((_ error: String) -> Void)? = nil) {
        // user_id saved at login
        let id = UserDefaults.standard.string(forKey: "user_id") ?? ""
        MoyaApiManager.shared.provider.request(.reportMessage(user_id: id, message: message)) { (result) in
            switch result {
            case let .success(moyaResponse):
                let statusCode = moyaResponse.statusCode
                switch statusCode {
                case 200:
                    onSuccess?()
                // Error status, trying to read status_message from the JSON
                default:
                    do {
                        //  let dic = try! moyaResponse.mapJSON()
                        //    print(dic)
                        guard let dict: [String: Any] = try moyaResponse.mapJSON() as? [String: Any] else {
                            onFailure?("Failed to parse")
                            return
                        }
                        guard let message = dict["status_message"] else {
                            onFailure?("Failed to parse")
                            return
                        }
                        onFailure?(message as? String ?? "No Value")
                    } catch {
                        onFailure?("Something went wrong")
                    }
                }
            case let .failure(error):
                print(error.errorDescription ?? "Error")
                onFailure?("No Internet")
            }
        }
    }
   
    
    
}
