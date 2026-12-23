//
//  PersonalLoginButtonOnly.swift
//  BytePal
//
//  Created by Scott Hom on 11/5/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Look of the email button without the action, for the Xcode previews
import SwiftUI

// PersonalLoginButton (height: 7%)
// Round image with the envelope
struct PersonalLoginButtonOnly: View {
    
    // Arguments
    var width: CGFloat?
    var height: CGFloat?
    
    var body: some View {
        Image(systemName: "envelope.fill")
            .font(.system(size: 20))
            .foregroundColor(Color(UIColor.white))
            .shadow(color: Color(UIColor.black).opacity(app_settings.shadow), radius: 6, x: 3, y: 3)
            .background(
                Circle()
                    .fill(convertHextoRGB(hexColor: "1757A8"))
                    .frame(width: CGFloat(36), height: CGFloat(36))
                    .shadow(color: Color(UIColor.black).opacity(app_settings.shadow), radius: 6, x: 3, y: 3)
            )
                .padding(EdgeInsets(top: 0, leading: (width ?? CGFloat(100))*0.04, bottom: 0, trailing: (width ?? CGFloat(100))*0.06))
    }
}

// Preview in Xcode
struct PersonalLoginButtonOnly_Previews: PreviewProvider {
    static var previews: some View {
        PersonalLoginButtonOnly(
            width: CGFloat(414),
            height: CGFloat(800)
        )
    }
}
