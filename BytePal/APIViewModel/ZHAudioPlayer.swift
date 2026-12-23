//
//  ZAudioPlayer.swift
//  FidgetWidget
//
//  Created by Zain Haider on 18/02/2021.
//  Copyright © 2021 DevStudio. All rights reserved.
//

// Sound player that can play several files at the same time. Not used, the chat plays the voice with Sounds in PlayWav.swift
import AVFoundation

// Use ZHAudio.sharedInstance
class ZHAudio: NSObject, AVAudioPlayerDelegate {
    
    static let sharedInstance = ZHAudio()
    
    // Private so there is only one player object
    private override init() {}
    
    // One player per file, kept so the second play is faster
    var players = [NSURL:AVAudioPlayer]()
    // Extra players when the same file is played twice at once
    var duplicatePlayers = [AVAudioPlayer]()
    
    // Plays the file at this path. Creates a player the first time and reuses it after
    func playSound (soundFilePath: String){
        
        let soundFileNameURL = NSURL(fileURLWithPath: soundFilePath)
        
        if let player = players[soundFileNameURL] { //player for sound has been found
            if player.isPlaying == false { //player is not in use, so use that one
                player.prepareToPlay()
                player.play()
            } else { // player is in use, create a new, duplicate, player and use that instead
                do {
                    let duplicatePlayer = try AVAudioPlayer(contentsOf: soundFileNameURL as URL)
                    //use 'try!' because we know the URL worked before.
                    duplicatePlayer.delegate = self
                    //assign delegate for duplicatePlayer so delegate can remove the duplicate once it's stopped playing
                    duplicatePlayers.append(duplicatePlayer)
                    //add duplicate to array so it doesn't get removed from memory before finishing
                    duplicatePlayer.prepareToPlay()
                    duplicatePlayer.play()
                } catch (let error) {
                    print(error.localizedDescription)
                }
            }
        } else { //player has not been found, create a new player with the URL if possible
            do{
                let player = try AVAudioPlayer(contentsOf: soundFileNameURL as URL)
                players[soundFileNameURL] = player
                player.prepareToPlay()
                player.play()
            } catch {
                print("Could not play sound file!")
            }
        }
    }
    
    
    // Plays all the files at the same time
    func playSounds(soundFileNames: [String]){
        for soundFileName in soundFileNames {
            playSound(soundFilePath: soundFileName)
        }
    }
    
    // Same thing with the files given one by one
    func playSounds(soundFileNames: String...){
        for soundFileName in soundFileNames {
            playSound(soundFilePath: soundFileName)
        }
    }
    
    // Plays the files one after the other, withDelay seconds between two starts
    func playSounds(soundFileNames: [String], withDelay: Double) { //withDelay is in seconds
        for (index, soundFileName) in soundFileNames.enumerated() {
            let delay = withDelay*Double(index)
            // The timer calls playSoundNotification with the file name
            let _ = Timer.scheduledTimer(timeInterval: delay, target: self, selector: #selector(self.playSoundNotification(notification:)), userInfo: ["fileName":soundFileName], repeats: false)
        }
    }
    
    // Called by the timer above. It receives the Timer and not a NSNotification, both have a userInfo
    @objc func playSoundNotification(notification: NSNotification) {
        if let soundFileName = notification.userInfo?["fileName"] as? String {
            playSound(soundFilePath: soundFileName)
        }
    }
    
    // Called by IOS when a sound ends, frees the extra player
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        guard let index = duplicatePlayers.index(of: player) else {return}
        duplicatePlayers.remove(at: index)
        //Remove the duplicate player once it is done
    }
    
}
