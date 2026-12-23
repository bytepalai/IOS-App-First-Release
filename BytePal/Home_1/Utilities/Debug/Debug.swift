//
//  Debug.swift
//  BytePal
//
//  Created by Scott Hom on 11/28/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Helper to know where a log comes from. Used by getHistory
import Foundation

// Only holds debug
class DebugBP {
    
    // Return path to file, current lien fo print statement, and function currently in
    // The default values are filled by the compiler with the place of the call
    static func debug(file: String = #file, line: Int = #line, function: String = #function) -> String {
        return "\(file):\(line) : \(function)"
    }
    
}
