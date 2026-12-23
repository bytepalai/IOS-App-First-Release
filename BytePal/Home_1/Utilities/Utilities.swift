//
//  Utilities.swift
//  BytePal
//
//  Created by Zain Haider on 14/02/2021.
//  Copyright © 2021 BytePal-AI. All rights reserved.
//

// Small helpers for the whole app
import UIKit


// Only holds openLink
public class Utilities: NSObject {
    
    
    // Opens the url in Safari. Does nothing when the url is wrong or can't be opened
    static func openLink(urlString: String) {
        guard let url  = URL(string: urlString) else {return}
        guard UIApplication.shared.canOpenURL(url) else {return}
        UIApplication.shared.open(url, options: [:])
    }
}


