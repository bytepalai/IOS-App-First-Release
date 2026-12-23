//
//  File.swift
//  BytePal
//
//  Created by Scott Hom on 8/24/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Formats numbers for the screen. Only HomeViewOnly creates it and it is not called
import Foundation

// Add commas to number
class NumberController {
    // Returns 9350 as 9,350, the separator follows the language of the phone
    func commaSeperatedNumber(num: Int) -> String {
        let numberFormatter = NumberFormatter()
        numberFormatter.numberStyle = .decimal
        return numberFormatter.string(from: NSNumber(value: num)) ?? ""
    }
}
