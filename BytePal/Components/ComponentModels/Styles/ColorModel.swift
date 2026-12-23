//
//  Color.swift
//  BytePal
//
//  Created by Scott Hom on 7/8/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Colors of the app. The named ones are in Assets.xcassets
import Foundation
import SwiftUI

// Hex values for convertHextoRGB
let greenColor: String = "109cb4"
let blueColor: String = "186ad2"

// Short names for the colors of Assets.xcassets, a missing asset gives a clear color and not an error
extension Color {
    public static let appGreen = Color("appGreen")
    
    public static let appFontColorBlack = Color("appFontColor-black")
    
    public static let appLightGray = Color("appLightGray")
    
    public static let appLightGreen = Color("appLightGreen")
    
    public static let appLightGreen2 = Color("appLightGreen2")
    
    public static let applightgreenPure = Color("applightgreenPure")

    public static let appTranspatentWhite = Color("appTranspatentWhite")
    
    public static let appTransparentGray = Color("appTransparentGray")
    
    public static let darkRed = Color("darkRed")
    
}
