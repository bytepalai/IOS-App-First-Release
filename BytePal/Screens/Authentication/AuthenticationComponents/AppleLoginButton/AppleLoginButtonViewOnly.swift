//
//  AppleLoginView.swift
//  BytePal
//
//  Created by Scott Hom on 11/24/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Look of the Apple button without the login, for the Xcode previews
import UIKit
import SwiftUI

// Round button with the Apple logo
struct AppleLoginButtonViewOnly: View {

    var body: some View {

        Button(action: {
            print("Display Applep Login")
        }, label: {
            Image("White Logo Square")
                .frame(width: CGFloat(37), height: CGFloat(37))
                .clipShape(Circle())
                .shadow(color: Color(UIColor.black).opacity(app_settings.shadow), radius: 6, x: 2, y: 2)
        })
            .buttonStyle(PlainButtonStyle())
        
    }
    
}

// Preview in Xcode
struct AppleLoginButtonViewOnly_Previews: PreviewProvider {
    static var previews: some View {
        AppleLoginButtonViewOnly()
    }
}

