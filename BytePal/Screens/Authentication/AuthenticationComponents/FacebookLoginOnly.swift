//
//  FacebookLoginButtonOnly.swift
//  BytePal
//
//  Created by Scott Hom on 11/5/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Look of the Facebook button without the login, for the Xcode previews
import SwiftUI

// FacebookLoginButton (height: 7%)
// Round button with the f
struct FacebookLoginButtonOnly: View {
    var width: CGFloat?
    var height: CGFloat?
    
    var body: some View {
        Button(action: {
            print("Login Facebook")
        }){
            VStack {
                Text("f")
                    .font(.custom(fontStyle, size: 30))
                    .foregroundColor(Color(UIColor.white))
                    .background(
                        Circle()
                            .fill(convertHextoRGB(hexColor: "3B5998"))
                            .frame(width: CGFloat(36), height: CGFloat(36))
                            .shadow(color: Color(UIColor.black).opacity(0.06), radius: 6, x: 3, y: 3)
                    )
                        .padding([.trailing], (width ?? CGFloat(100))*0.06)
            }
        }
    }
}


// Preview in Xcode
struct FacebookLoginButtonOnly_Previews: PreviewProvider {
    static var previews: some View {
        FacebookLoginButtonOnly(
            width: CGFloat(414),
            height: CGFloat(800)
        )
    }
}
