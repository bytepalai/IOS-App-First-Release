//
//  BytepalWav.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/24/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//

// Test button that sends "hi" with a fixed user_id and plays the voice. Only shown in the Xcode preview
import SwiftUI

// The button
struct BytepalWav: View {
    var body: some View {
        Button(action: {
            
            DispatchQueue.global(qos: .userInitiated).async {
                // executing functions in here sends user message first
                // A fixed user_id is written here. If the account still exists this gives access to it, so it should be removed
                MakeRequest.sendMessage(message: "hi", userID:"$2b$12$6r5AA4ajhiPSXJBbRVjk3eaeddkG20bNpENxaACMVljiE8yX3UqKu"){
                    response1, response2 in
                    print("API Result")
                    print(response1)
                    // Playing the voice of the answer
                    Sounds.playSounds(soundfile: response2)
                }
            }
            
        }){
            Text("Messaging")
        }
    }
}

// Preview in Xcode
struct BytepalWav_Previews: PreviewProvider {
    static var previews: some View {
        BytepalWav()
    }
}
