//
//  WebView.swift
//  BytePal
//
//  Created by Scott Hom on 11/9/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Shows a web page inside the app with Safari. Used in the settings for the terms and the privacy policy
import SwiftUI
import SafariServices


// Wrap WebView UIKit View
// SwiftUI wrapper around SFSafariViewController
struct WebView: UIViewControllerRepresentable {
    
    // Arguments
    let url: URL
    
    // Creates the Safari screen with the url
    func makeUIViewController(context: UIViewControllerRepresentableContext<WebView>) -> SFSafariViewController {
        return SFSafariViewController(url: url)
    }

    // The url does not change after the screen is open, nothing to update
    func updateUIViewController(_ uiViewController: SFSafariViewController, context: UIViewControllerRepresentableContext<WebView>) {
    }

}
// Preview in Xcode
struct WebView_Previews: PreviewProvider {
    static var previews: some View {
        WebView(url: URL(string: "https://www.apple.com/")!)
    }
}
