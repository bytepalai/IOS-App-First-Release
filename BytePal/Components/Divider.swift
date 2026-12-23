//
//  Divider.swift
//  BytePal
//
//  Created by Scott Hom on 11/1/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Line between two parts of a screen
import SwiftUI

// length and width in points, width is the thickness of the line
struct DividerCustom: View {
    
    // Arguments
    
    // BytePal Objects
    
    // Core Data
    
    // Environment Object
    
    // Observable Objects
    
    // States
    
    var color: Color
    var length: Float
    var width: Float
    
    var body: some View {
        Rectangle()
            .fill(color)
            .frame(width: CGFloat(length), height: CGFloat(width))
            .edgesIgnoringSafeArea(.horizontal)
    }
}

// Preview in Xcode, it shows the Divider of SwiftUI and not DividerCustom
struct Divider_Previews: PreviewProvider {
    static var previews: some View {
        Divider()
    }
}
