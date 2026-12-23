//
//  ButtonStyles.swift
//  BytePal
//
//  Created by Heshan Yodagama on 10/13/20.
//

// Button styles used in the settings
import SwiftUI

// Colored background with a lighter label while the button is pressed. Used by the logout button
struct TransparentBackgroundButtonStyle: ButtonStyle {
    // cornerRadious is 0 when it is not given
    init(backgroundColor: Color,cornerRadious: CGFloat = 0) {
        self.backgroundColor = backgroundColor
        self.cornerRadious = cornerRadious
    }
    
    var backgroundColor: Color
    var cornerRadious: CGFloat
    
    // Builds the look of the button
    func makeBody(configuration: Configuration) -> some View {
        ZStack {
            Rectangle()
                .foregroundColor(backgroundColor)
                .opacity(0.8)
                .cornerRadius(cornerRadious)
            configuration.label
                .opacity( configuration.isPressed ? 0.2:1)
        }
        
    }
    
}

// Button that takes the full width, not used
struct WidthStrechyBackgroundButtonStyle: ButtonStyle {
    var backgroundColor: Color
    
    // Builds the look of the button
    func makeBody(configuration: Configuration) -> some View {
            HStack {
                Spacer()
                configuration.label
                    .opacity( configuration.isPressed ? 0.2:1)
                Spacer()
            }
            .background(backgroundColor)
    }
    
}
