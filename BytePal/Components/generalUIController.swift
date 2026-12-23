//
//  generalUIController.swift
//  BytePal
//
//  Created by Scott Hom on 10/26/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Tells if the app runs for the first time on this phone. Used by LoginView
import SwiftUI

// Added to UIApplication so it can be called from anywhere
extension UIApplication {
    
    // Indicate wether this is the firs time the app has been launched
    // Returns true only the first time it is called, because it also writes the flag
    class func isFirstLaunch() -> Bool {
        
        if !UserDefaults.standard.bool(forKey: "hasBeenLaunchedBeforeFlag") {
            UserDefaults.standard.set(true, forKey: "hasBeenLaunchedBeforeFlag")
            // Not needed anymore, IOS saves by itself
            UserDefaults.standard.synchronize()
            return true
        }
        return false
    }
    
}
