//
//  ViewMod.swift
//  BytePal
//
//  Created by Scott Hom on 11/1/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Adds isHidden to every view. The whole navigation of the app is made with it
import SwiftUI

// Added to View so it works on any view
extension View {
    
    /// Hide or show the view based on a boolean value.
    ///
    /// Example for visibility:
    /// ```
    /// Text("Label")
    ///     .isHidden(true)
    /// ```
    ///
    /// Example for complete removal:
    /// ```
    /// Text("Label")
    ///     .isHidden(true, remove: true)
    /// ```
    ///
    /// - Parameters:
    ///   - hidden: Set to `false` to show the view. Set to `true` to hide the view.
    ///   - remove: Boolean value indicating whether or not to remove the view.
    @ViewBuilder func isHidden(_ hidden: Bool, remove: Bool = false) -> some View {
        // Hidden and remove means the view is not in the screen at all, so its onAppear runs again when it comes back
        if hidden {
            if !remove {
                // Keeps the empty space of the view
                self.hidden()
            }
        } else {
            self
        }
    }
}
