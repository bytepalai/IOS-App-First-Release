//
//  SceneDelegate.swift
//  BytePal
//
//  Created by Scott Hom on 7/10/20.
//  Copyright © 2020 BytePal. All rights reserved.
//

// Builds the window and the first screen of the app, and passes the shared objects to every view
import UIKit
import SwiftUI
import GoogleSignIn

// Owns the window of the app
class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    // Called by IOS when the window is created
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        // Use this method to optionally configure and attach the UIWindow `window` to the provided UIWindowScene `scene`.
        // If using a storyboard, the `window` property will automatically be initialized and attached to the scene.
        // This delegate does not imply the connecting scene or session are new (see `application:configurationForConnectingSceneSession` instead).
        

        
        
        // Init view
        setKeyWindow(scene)
        
    }

    // Creates new shared objects and shows ContentView. Also called by logout() in AccountSettingsView to restart from the login screen
    func setKeyWindow(_ scene: UIScene) {
        // Get the managed object context from the shared persistent container.
        // Core Data context that every view receives through \.managedObjectContext
        let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
        
        // EnvironmentObjects (stored in RAM)
        //// Messages
        let messages = Messages()
        //// Device model (example: iPhon 12, iPhone 12 Pro Max, etc ... )
        let deviceInfo = DeviceInfo()
        //// User information
        let userInformation = UserInformation()
        
        // Observable Object
        //// Google sign in. Declared so user ID, email, etc ... can be returend from class model to the UI to store in EnvironmentObject UserInformation.
        let googleDelegate = (UIApplication.shared.delegate as! AppDelegate).googleDelegate
        
        // Every @EnvironmentObject used in a view must be added here, if not the app crashes when the view opens
        let contentView = ContentView().environment(\.managedObjectContext, context).environmentObject(messages).environmentObject(userInformation).environmentObject(googleDelegate).environmentObject(deviceInfo)

        // Use a UIHostingController as window root view controller.
        // Only a real window scene can hold a window
        if let windowScene = scene as? UIWindowScene {
            let window = UIWindow(windowScene: windowScene)
            // The app is always in light mode
            window.overrideUserInterfaceStyle = .light
            // SwiftUI screen inside a UIKit window
            window.rootViewController = UIHostingController(rootView: contentView)
            
            // Set presentingViewControll to rootViewController
            // Google needs a screen to show its login page on
            GIDSignIn.sharedInstance().presentingViewController = window.rootViewController
            
            self.window = window
            window.makeKeyAndVisible()
        }
    }
    
    // The 4 functions below are empty, IOS requires nothing in them
    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
        // This occurs shortly after the scene enters the background, or when its session is discarded.
        // Release any resources associated with this scene that can be re-created the next time the scene connects.
        // The scene may re-connect later, as its session was not neccessarily discarded (see `application:didDiscardSceneSessions` instead).
    }

    // The app is in front again
    func sceneDidBecomeActive(_ scene: UIScene) {
        // Called when the scene has moved from an inactive state to an active state.
        // Use this method to restart any tasks that were paused (or not yet started) when the scene was inactive.
    }

    // The app is about to lose the focus, for example during a phone call
    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
        // This may occur due to temporary interruptions (ex. an incoming phone call).
    }

    // The app comes back from the background
    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
        // Use this method to undo the changes made on entering the background.
    }

    // Saving Core Data when the user leaves the app
    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Use this method to save data, release shared resources, and store enough scene-specific state information
        // to restore the scene back to its current state.

        // Save changes in the application's managed object context when the application transitions to the background.
        (UIApplication.shared.delegate as? AppDelegate)?.saveContext()
    }


}

