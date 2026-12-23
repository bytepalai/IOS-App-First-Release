//
//  AppleLoginView.swift
//  BytePal
//
//  Created by Scott Hom on 11/24/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//


// Adds \.window to the environment of the views, for the Apple popup. SceneDelegate never sets it
import UIKit
import SwiftUI

// The window is weak so the views don't keep it alive
struct WindowKey: EnvironmentKey {
  // Holds the window without keeping it alive
  struct Value {
    weak var value: UIWindow?
  }
  
  // nil until a view sets the window
  static let defaultValue: Value = .init(value: nil)
}

// Added to the environment so a view can write @Environment(\.window)
extension EnvironmentValues {
  // Reads or changes the window
  var window: UIWindow? {
    get { return self[WindowKey.self].value }
    set { self[WindowKey.self] = .init(value: newValue) }
  }
}
