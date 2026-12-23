//
//  File.swift
//  BytePal
//
//  Created by may on 8/24/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Second copy of NumberController, not compiled in the app
import Foundation

// Same class name as in NumberController.swift, the two files can't be compiled together
class NumberController {
    // Returns 9350 as 9,350, the separator follows the language of the phone
    func commaSeperatedNumber(num: Int) -> String {
        let numberFormatter = NumberFormatter()
        numberFormatter.numberStyle = .decimal
        return numberFormatter.string(from: NSNumber(value: num)) ?? ""
    }
}
