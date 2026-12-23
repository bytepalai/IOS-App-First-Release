//
//  MessageBarView.swift
//  BytePal
//
//  Created by Scott Hom on 11/24/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Bar to write a message: camera, microphone, text and send. Also sends the messages and shows the replies of the bot
import SwiftUI
import CoreData
import Speech
import AVKit

// Which picker is open, photos or camera
enum ActiveSheet: Identifiable {
    case gallary, camera
    // Needed by Identifiable
    var id: Int {
        hashValue
    }
}

// isWaiting shows the waiting bubble in MessageHistory
struct MessageBarView: View {
    
    // Arguments
    var width: CGFloat?
    var height: CGFloat?
    
    // Speech to text, english only
    let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    @State var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    @State var recognitionTask: SFSpeechRecognitionTask?
    // Recreated each time the parent view is drawn again, so a running recording can be lost
    let audioEngine = AVAudioEngine()
    
    // Core Data
    // Never set
    var container: NSPersistentContainer!
    // Messages and user saved on the phone
    @FetchRequest(entity: Message.entity(), sortDescriptors: []) var MessagesCoreDataRead: FetchedResults<Message>
    @FetchRequest(entity: User.entity(), sortDescriptors: []) var UserInformationCoreDataRead: FetchedResults<User>
    @Environment(\.managedObjectContext) var moc
    
    // Environment Object
    @EnvironmentObject var messages: Messages
    @EnvironmentObject var userInformation: UserInformation
    
    // Observable Objects
    //    @ObservedObject var keyboard = KeyboardResponder()
    
    // States
    @State public var textFieldString: String = ""
    // Text of the last message, not read after
    @State public var messageString: String = ""
    @State private var showingSheet = false
    // Opens the picker for the photos or the camera
    @State private var showingCamera = false
    @State var activeSheet: ActiveSheet = .gallary
    // Replies since the last emoji
    @State private var chatBotCount = 0
    @State var isAudioRecording = false
    @Binding var isWaiting: Bool
    
    // Line, then the row of buttons
    var body: some View {
        
        DividerCustom(color: Color(UIColor.systemGray3), length: Float(width ?? CGFloat(100)), width: 1)
            .shadow(color: Color(UIColor.systemGray4), radius: 1, x: 0, y: -1)
        
        // Message bar
        HStack {
            
            // Send message button
            // Opens the choice between camera and photos
            Button(action: {
                DispatchQueue.main.async {
                    self.showingSheet = true
                }
            }){
                Image("cameraBackground")
                    .font(.system(size: 24))
                    .foregroundColor(convertHextoRGB(hexColor: greenColor))
                    .shadow(color: convertHextoRGB(hexColor: "000000").opacity(app_settings.shadow), radius: 6, x: 3, y: 6)
                    .scaledToFit()
            }
            .padding(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 0))
            // Camera or photos
            .actionSheet(isPresented: $showingSheet) {
                ActionSheet(title: Text("Select Option"), message: nil, buttons: [.default(Text("Camera"), action: {
                    DispatchQueue.main.async {
                        self.activeSheet = .camera
                        self.showingCamera = true
                    }
                }),
                .default(Text("Gallery"), action: {
                    DispatchQueue.main.async {
                        self.activeSheet = .gallary
                        self.showingCamera = true
                    }
                }),
                .cancel(Text("Cancel"))])
            }
            // Picker, the picture is sent as soon as it is chosen
            .sheet(isPresented: $showingCamera, content: {
                if self.activeSheet == .gallary {
                    ImagePicker(sourceType: .photoLibrary) { (img) in
                        self.sendImage(image: img)
                    }
                } else {
                    ImagePicker(sourceType: .camera) { (img) in
                        self.sendImage(image: img)
                    }
                }
            })
            
            // Send message button
            // Starts or stops the recording, the text goes in the field
            Button(action: {
                self.requestTranscribePermissions()
            }){
                Image(self.isAudioRecording ? "pause" : "mic")
                    .font(.system(size: 24))
                    .foregroundColor(convertHextoRGB(hexColor: greenColor))
                    .shadow(color: convertHextoRGB(hexColor: "000000").opacity(app_settings.shadow), radius: 6, x: 3, y: 6)
                    .scaledToFit()
            }
            .padding(EdgeInsets(top: 0, leading: 4, bottom: 0, trailing: 0))
            
            // Text field
            // Text field
            ZStack{
                RoundedRectangle(cornerRadius: 25, style: .continuous)                           // Text box border
                    .fill(Color(UIColor.white))
                    .frame(width: (width ?? CGFloat(66)) - 160 , height: 40)
                    .padding(EdgeInsets(top: 0, leading: 4, bottom: 0, trailing: 0))
                    .shadow(color: convertHextoRGB(hexColor: "000000").opacity(app_settings.shadow), radius: 6, x: 3, y: 3)
                // Text box entry area
                // Single Line Text Field
                TextField("Enter text here", text: self.$textFieldString)
                    .padding(EdgeInsets(top: 4, leading: 20, bottom: 8, trailing: 48))
            }
            .padding([.top], 8)
            
            // Send button
            // Send button, does nothing with an empty text
            Button(action: {
                if !(self.textFieldString.trimmingCharacters(in: .whitespaces).isEmpty) {
                    // Send message
                    // Runs outside of the main thread, but it uses Core Data and the states of the view
                    DispatchQueue.global(qos: .userInitiated).async {
                        self.sendUserMessage(self.textFieldString)
                        self.sendChatbotMessage(self.textFieldString)
                        self.textFieldString = ""
                        // Stopping the microphone if the text was spoken
                        if isAudioRecording {
                            isAudioRecording = false
                            self.audioEngine.stop()
                            self.recognitionRequest?.endAudio()
                        }
                    }
                }
            }){
                Image(systemName: "paperplane.fill")
                    .font(.system(size: 24))
                    .foregroundColor(convertHextoRGB(hexColor: greenColor))
                    .shadow(color: convertHextoRGB(hexColor: "000000").opacity(app_settings.shadow), radius: 6, x: 3, y: 6)
            }
            .padding(EdgeInsets(top: 0, leading: 4, bottom: 0, trailing: 16))
            
        }
        .frame(
            width: width,
            height: (height ?? CGFloat(200))*0.02,
            alignment: .top
        )
        .padding([.bottom], (height ?? CGFloat(200))*0.06)
        
    }
    
    // Saves the message of the user on the phone and shows it
    func sendUserMessage(_ text: String) {
        // No date is saved, so the order is lost when we read them again
        // Save user information and message to cache
        let messageListCoreData = Message(context: self.moc)
        messageListCoreData.id = UUID()
        messageListCoreData.isCurrentUser = true
        messageListCoreData.content = text
        try? self.moc.save()
        if text != "" {
            // Update message history with user message
            // The start of the list is the bottom of the screen
            DispatchQueue.main.async {
                // Store message in RAM
                self.messages.list.insert(["id": UUID(), "content": text, "isCurrentUser": true], at: self.messages.list.startIndex)
                // Store in temporary variable
                self.messageString = text
            }
        } else {
            print("Error: User message is blank")
        }
    }
    
    // Sends the text to the bot, plays the voice and shows the reply
    func sendChatbotMessage(_ text: String){
        // Created before the answer, so an empty message stays in Core Data when the call fails
        let messageListCoreData = Message(context: self.moc)
        var message: String = ""
        // Prints the message of the user
        print("Sent message: ", text)
        // Shows the waiting bubble. It stays there when the call fails because nothing calls us back
        withAnimation {
            self.isWaiting = true
        }
        // user_id in memory, the other calls read the one of UserDefaults
        MakeRequest.sendMessage(message: text, userID: self.userInformation.id){
            response1, response2 in
            
            message = response1
            // Playing the voice
            Sounds.playSounds(soundfile: response2)
//            ZHAudio.sharedInstance.playSound(soundFilePath: response2)
            // Saving the reply on the phone and showing it
            //Save bot message to cache
            messageListCoreData.id = UUID()
            messageListCoreData.content = message
            messageListCoreData.isCurrentUser = false
            try? self.moc.save()
            // Every third reply also gets an emoji
            self.chatBotCount += 1
            self.sendEmojiMessage(text: text)
            DispatchQueue.main.async {
                withAnimation {
                    // Hiding the waiting bubble
                    self.isWaiting = false
                }
                self.messages.list.insert(["id": UUID(), "content": message, "isCurrentUser": false], at: self.messages.list.startIndex)
            }
        }
    }
    
    // Sends a picture to the server and shows the caption of the bot
    func sendImage(image: UIImage) {
        sendThanksMessage()
        // Created before the answer, same problem as above
        let messageListCoreData = Message(context: self.moc)
        
        // 0.1 is a strong compression, to send less data
        let data = image.jpegData(compressionQuality: 0.1)
        withAnimation {
            self.isWaiting = true
        }
        // Goes back to the main thread by itself
        APIViewModel.shared.imageInteract(imageData: data) {(message) in
            //Save bot message to cache
            messageListCoreData.id = UUID()
            messageListCoreData.content = message
            messageListCoreData.isCurrentUser = false
            try? self.moc.save()
            self.chatBotCount += 1
            // Every third reply also gets an emoji
            self.sendEmojiMessage(text: message)
//            self.sendResponseToInteract(message)
            DispatchQueue.main.async {
                withAnimation {
                    self.isWaiting = false
                }
                self.messages.list.insert(["id": UUID(), "content": message, "isCurrentUser": false], at: self.messages.list.startIndex)
            }
        // The user sees nothing when it fails
        } onFailure: { (error) in
            withAnimation {
                self.isWaiting = false
            }
            print(error)
        }
    }
    
    // After 3 replies, asks the server for an emoji and shows it as a message of the bot
    func sendEmojiMessage(text: String) {
        if self.chatBotCount >= 3 {
            // Created before the answer, same problem as above
            let messageListCoreData = Message(context: self.moc)
            APIViewModel.shared.sendEmoji(text: text) {(message) in
                //Save bot message to cache
                messageListCoreData.id = UUID()
                messageListCoreData.content = message
                messageListCoreData.isCurrentUser = false
                try? self.moc.save()
                self.chatBotCount = 0
                DispatchQueue.main.async {
                    self.messages.list.insert(["id": UUID(), "content": message, "isCurrentUser": false], at: self.messages.list.startIndex)
                }
            } onFailure: { (error) in
                print(error)
            }
        }
    }
    
    // Shows a thank you message before the picture is sent
    func sendThanksMessage() {
        let message = "Thanks for sharing the image"
        let messageListCoreData = Message(context: self.moc)
        messageListCoreData.id = UUID()
        messageListCoreData.content = message
        messageListCoreData.isCurrentUser = false
        try? self.moc.save()
//        self.sendResponseToInteract(message)
        DispatchQueue.main.async {
            self.messages.list.insert(["id": UUID(), "content": message, "isCurrentUser": false], at: self.messages.list.startIndex)
        }
        // Only reads the history, the message is not sent to the server
        sendResponseToHistory()
    }
    
    // Calls /history and ignores the messages
    func sendResponseToHistory() {
        APIViewModel.shared.historyMessage {
            print("Uploaded to history")
        } onFailure: { (error) in
            print(error)
        }
        
    }
    
    // Asks IOS for the right to use the speech recognition, then starts or stops
    func requestTranscribePermissions() {
        SFSpeechRecognizer.requestAuthorization { authStatus in
            DispatchQueue.main.async {
                if authStatus == .authorized {
                    print("Good to go!")
                    self.checkRecording()
                } else {
                    print("Transcription permission was declined.")
                }
            }
        }
    }
    
    // Starts the recording, or stops it when it is running
    func checkRecording() {
        isAudioRecording.toggle()
        if audioEngine.isRunning {
            self.audioEngine.stop()
            // The tap on the microphone is removed later, when the last text arrives
            self.recognitionRequest?.endAudio()
//            audioEngine.inputNode.removeTap(onBus: 0)
//            self.recognitionRequest = nil
//            do {
//
//                try AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
//            } catch let error {
//                print(error.localizedDescription)
//            }
        } else {
            self.startRecording()
        }
    }
    
    // Records the microphone and writes the text in the field while the user speaks
    func startRecording() {
        // Only one recognition at a time
        // Clear all previous session data and cancel task
        if recognitionTask != nil {
            recognitionTask?.cancel()
            recognitionTask = nil
        }
        // Audio session that can record and play
        // Create instance of audio session to record voice
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.playAndRecord, mode: .measurement, options: .mixWithOthers)
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch (let e) {
            print("audioSession properties weren't set because of an error.", e.localizedDescription)
        }
        self.recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        let inputNode = audioEngine.inputNode
        // Stops the app if the request can't be created
        guard let recognitionRequest = recognitionRequest else {
            fatalError("Unable to create an SFSpeechAudioBufferRecognitionRequest object")
        }
        // Text while the user speaks and not only at the end
        recognitionRequest.shouldReportPartialResults = true
        // Called for each new text and at the end
        self.recognitionTask = speechRecognizer?.recognitionTask(with: recognitionRequest, resultHandler: { (result, error) in
            var isFinal = false
            if result != nil {
                // After a send we ignore the late texts, if not the field fills again
                if self.isAudioRecording {
                    self.textFieldString = result?.bestTranscription.formattedString ?? ""
                }
                isFinal = (result?.isFinal)!
            }
            // End of the text or error: freeing the microphone
            if error != nil || isFinal {
                self.audioEngine.stop()
                inputNode.removeTap(onBus: 0)
                self.recognitionRequest = nil
                self.recognitionTask = nil
            }
        })
        // Sound format of the microphone
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        // 1024 samples per piece. Crashes when a tap is already there, for example with two fast touches on the button
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { (buffer, when) in
            self.recognitionRequest?.append(buffer)
        }
        // Starting the microphone
        self.audioEngine.prepare()
        do {
            try self.audioEngine.start()
        } catch (let e){
            print("audioEngine couldn't start because of an error.", e.localizedDescription)
        }
    }
    
    
}


// Camera or photo picker of UIKit for SwiftUI. onImagePicked receives the picture
struct ImagePicker: UIViewControllerRepresentable {
    
    @Environment(\.presentationMode)
    private var presentationMode
    
    // photoLibrary or camera, the camera crashes on a device without one
    let sourceType: UIImagePickerController.SourceType
    let onImagePicked: (UIImage) -> Void
    
    // Receives the answers of the picker
    final class Coordinator: NSObject,
                             UINavigationControllerDelegate,
                             UIImagePickerControllerDelegate {
        
        @Binding
        private var presentationMode: PresentationMode
        private let sourceType: UIImagePickerController.SourceType
        private let onImagePicked: (UIImage) -> Void
        
        // Keeps the closure to call with the picture
        init(presentationMode: Binding<PresentationMode>,
             sourceType: UIImagePickerController.SourceType,
             onImagePicked: @escaping (UIImage) -> Void) {
            _presentationMode = presentationMode
            self.sourceType = sourceType
            self.onImagePicked = onImagePicked
        }
        
        // A picture was chosen: give it to the chat and close
        func imagePickerController(_ picker: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            // Crashes if IOS does not give the original picture
            let uiImage = info[UIImagePickerController.InfoKey.originalImage] as! UIImage
            onImagePicked(uiImage)
            presentationMode.dismiss()
            
        }
        
        // Cancelled, only close
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            presentationMode.dismiss()
        }
        
    }
    
    // SwiftUI calls this first
    func makeCoordinator() -> Coordinator {
        return Coordinator(presentationMode: presentationMode,
                           sourceType: sourceType,
                           onImagePicked: onImagePicked)
    }
    
    // Creates the picker
    func makeUIViewController(context: UIViewControllerRepresentableContext<ImagePicker>) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.delegate = context.coordinator
        return picker
    }
    
    // Nothing to update
    func updateUIViewController(_ uiViewController: UIImagePickerController,
                                context: UIViewControllerRepresentableContext<ImagePicker>) {
        
    }
    
}
