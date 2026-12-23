//
//  ContentView.swift
//  BytePal
//
//  Created by Scott Hom on 8/24/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//

// First screen of the app. It only shows LoginView, which then decides between login, signup and chat
import SwiftUI
import Foundation

// Root view created by SceneDelegate
struct ContentView: View {
    
    var body: some View {
        LoginView()
    }
}
