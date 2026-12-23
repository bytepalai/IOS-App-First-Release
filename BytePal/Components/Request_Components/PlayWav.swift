//
//  PlayWav.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/24/20.
// Copyright © 2020 BytePal AI, LLC. All rights reserved.
//

// Plays the voice of the bot. Called by MessageBarView after each reply
import AVFoundation

// Standalone Class to Play .wav files after they are received from the BytePal Server when interacting with the agent
class Sounds {
    
    // Static so the player stays in memory until the sound ends
    static var audioPlayer:AVAudioPlayer?
    
    // Plays the wav file at this path
    static func playSounds(soundfile: String) {
        
        //if let path = Bundle.main.path(forResource: soundfile, ofType: nil){
        
        do{
            // ambient follows the silent button of the phone, so no voice in silent mode
            try AVAudioSession.sharedInstance().setCategory(.ambient)
            audioPlayer = try AVAudioPlayer(contentsOf: URL(fileURLWithPath: soundfile))
            audioPlayer?.prepareToPlay()
            audioPlayer?.play()
            
        }
        // A missing or broken file is only printed
        catch {
            print("Error")
        }
        
    }
   
}
