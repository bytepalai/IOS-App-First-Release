//
//  AppDelegate.swift
//  BytePal
//
//  Created by Scott Hom on 7/10/20.
//  Copyright © 2020 BytePal. All rights reserved.
//

// Starting point of the app: push notifications, keyboard manager, Google login setup and the Core Data store
// SceneDelegate builds the first screen after this
import UIKit
import CoreData
import FBSDKCoreKit
import GoogleSignIn
import PushNotifications
import IQKeyboardManagerSwift

// The app delegate. It also has Google login handlers, but the real Google delegate is GoogleDelegate in LoginController.swift
@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate, GIDSignInDelegate  {
    
    // Called by IOS once at launch. Sets up the keyboard, the push notifications and the Google login
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        // Text fields move up by themselves when the keyboard opens
        IQKeyboardManager.shared.enable = true
        IQKeyboardManager.shared.shouldShowToolbarPlaceholder = false
        
        let result = self.pushNotifications.start(instanceId: "9400f4c9-0860-409a-b5ea-7273af4abe98")
        let result2 = self.pushNotifications.registerForRemoteNotifications()
        try? self.pushNotifications.addDeviceInterest(interest: "hello")
        
        // OAuth client id of the IOS app at Google, also public
        GIDSignIn.sharedInstance().clientID = "538409691185-2989m2apfi9memflavoeph5s8q25r25n.apps.googleusercontent.com"
        // Google answers go to googleDelegate and not to the sign() function of this class
        GIDSignIn.sharedInstance().delegate = googleDelegate
        return true
    }
    
    // Lock orientation to portrait
    static var orientationLock = UIInterfaceOrientationMask.portrait

    // Tells IOS which rotations are allowed, always portrait
    func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        return AppDelegate.orientationLock
    }
    
    
    // Init push notificaitons
    let pushNotifications = PushNotifications.shared
    
    // Push notification handelers
    // Giving the phone's push token to Pusher so it can receive notifications
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        self.pushNotifications.registerDeviceToken(deviceToken)
    }

    // Called when a push arrives. completionHandler is never called here, IOS expects it at the end
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        self.pushNotifications.handleNotification(userInfo: userInfo)
    }
    
    // Define Google Sign Controller
    
    // Kept for the whole life of the app, SceneDelegate passes it to the views
    let googleDelegate: GoogleDelegate = GoogleDelegate()
    
    // Called when Google login comes back to the app with a url
    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any]) -> Bool {
        return GIDSignIn.sharedInstance().handle(url)
    }
    
    // Not called today because the delegate set at launch is googleDelegate. Saves the user_id after a Google login
    func sign(_ signIn: GIDSignIn!, didSignInFor user: GIDGoogleUser!,
              withError error: Error!) {
      // Login failed or there is no saved session
      if let error = error {
        if (error as NSError).code == GIDSignInErrorCode.hasNoAuthInKeychain.rawValue {
          print("The user has not signed in before or they have since signed out.")
        } else {
          print("\(error.localizedDescription)")
        }
        // [START_EXCLUDE silent]
        NotificationCenter.default.post(
          name: Notification.Name(rawValue: "ToggleAuthUINotification"), object: nil, userInfo: nil)
        // [END_EXCLUDE]
        return
      }
      // Perform any operations on signed in user here.
        // Empty text when Google does not return one of the fields
        let idToken = user.authentication.idToken ?? "" // Safe to send to the server
      let fullName = user.profile.name ?? ""          // full name
      let givenName = user.profile.givenName  ?? ""
      let familyName = user.profile.familyName  ?? ""
      let email = user.profile.email  ?? ""
        
      // [START_EXCLUDE]

      // Get userID BytePal API
        // Asking our server for the user_id, this version sends the real Google idToken
        BytePalAuth.googleLogin(id: idToken, email: email, givenName: givenName, familyName: familyName) { (userID) in
            // Saving the email and the user_id on the phone, in clear text
            UserDefaults.standard.setValue(email, forKey: "user_email")
            UserDefaults.standard.setValue(userID, forKey: "user_id")
            NotificationCenter.default.post(
              name: Notification.Name(rawValue: "ToggleAuthUINotification"),
              object: nil,
              userInfo: ["statusText": "Signed in user:\n\(fullName)"])
        } onFailure: { (e) in
            print(e)
        }

    }
    // [END signin_handler]
    
    // Old Google callback name, nothing calls it
    func signIn(signIn: GIDSignIn!, didSignInForUser user: GIDGoogleUser!,
      withError error: NSError!) {
        if (error == nil) {
          print("Callback Success!!!")
        } else {
            print("\(error.localizedDescription)")
        }
    }
    
    // Called when the app closes, nothing to do
    func applicationWillTerminate(_ application: UIApplication) {
      //IAPManager.shared.stopObserving()
    }

    // MARK: UISceneSession Lifecycle

    // Which scene setup to use for a new window, see UIApplicationSceneManifest in Info.plist
    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    // Called when a window is closed for good, nothing to clean
    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        // Called when the user discards a scene session.
        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
    }

    // MARK: - Core Data stack

    // Core Data store BytePal, with the tables User and Message. Created the first time it is used
    lazy var persistentContainer: NSPersistentContainer = {
        /*
         The persistent container for the application. This implementation
         creates and returns a container, having loaded the store for the
         application to it. This property is optional since there are legitimate
         error conditions that could cause the creation of the store to fail.
        */
        let container = NSPersistentContainer(name: "BytePal")
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                // Replace this implementation with code to handle the error appropriately.
                // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
                 
                /*
                 Typical reasons for an error here include:
                 * The parent directory does not exist, cannot be created, or disallows writing.
                 * The persistent store is not accessible, due to permissions or data protection when the device is locked.
                 * The device is out of space.
                 * The store could not be migrated to the current model version.
                 Check the error message to determine what the actual problem was.
                 */
                // The app stops here if the store can't be opened, for example when the disk is full
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        return container
    }()

    // MARK: - Core Data Saving support

    // Writes the pending Core Data changes on disk. Called by SceneDelegate when the app goes to the background
    func saveContext () {
        let context = persistentContainer.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                // Replace this implementation with code to handle the error appropriately.
                // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
                let nserror = error as NSError
                // A failed save also stops the app
                fatalError("Unresolved error \(nserror), \(nserror.userInfo)")
            }
        }
    }

}
