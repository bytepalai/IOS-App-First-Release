//
//  ContactView.swift
//  BytePal
//
//  Created by Scott Hom on 7/8/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Contact screen, only a title. No button opens it
import SwiftUI

// Shows Contact
struct ContactSettingsView: View {
    var body: some View {
        Text("Contact")
            .font(.custom(fontStyle, size: 42))
    }
}

// Preview in Xcode
struct ContactSettingsView_Previews: PreviewProvider {
    static var previews: some View {
        ContactSettingsView()
    }
}
