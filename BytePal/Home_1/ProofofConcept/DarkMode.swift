//
//  DarkMode.swift
//  BytePal
//
//  Created by may on 10/30/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Test to read the light or dark mode, not compiled in the app
import SwiftUI

// Shows the current mode as text
struct DarkMode: View {
    @Environment(\.colorScheme) var colorScheme
    var colorSchemeString: String = ""
    
    // The environment is not ready in init, so this does not follow the real mode
    init() {
        colorSchemeString = colorScheme == .dark ? "Dark Mode" : "Light Mode"
    }
    var body: some View {
        VStack() {
            Text("Color Scheme")
            Text("Type: \(colorSchemeString)")
        }
    }
}

// Preview in both modes
struct DarkMode_Previews: PreviewProvider {
    static var previews: some View {
        DarkMode()
            .environment(\.colorScheme, .dark)
        
        DarkMode()
            .environment(\.colorScheme, .light)
    }
}
