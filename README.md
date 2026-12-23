# BytePal iOS Mobile App

The first version of the BytePal app that was sent to the App Store: chat with a virtual friend by text, voice and picture, login by email, Apple, Google or Facebook, and three subscriptions.

<center class="BytePal-Login-Screen">
    <img src="./documentationImages/BytePal_Login_Screen.png" width = 300>
</center>

## State of the project
An older version of the app, kept for its history. The app in the App Store today comes from another repository. The server this version was made for is not maintained anymore, so the login and the chat can fail even when the app builds and starts.

## Features
These application features need to be reported to Apple and included in the Terms of Service.
- In-app Purchase
- Push Notifications

## What is in the folders
| Path | What it is |
| --- | --- |
| `BytePal/Screens/` | The pages: login, signup, home, chat, settings, purchases |
| `BytePal/Components/` | Buttons, navigation, purchases, sound |
| `BytePal/Managers/`, `BytePal/APIViewModel/`, `BytePal/GlobalConstants/` | Calls to the server |
| `BytePal/BytePal.xcdatamodeld/` | What is saved on the phone |
| `BytePal/Config/` | Build settings |
| `BytePalUnitTests/` | Unit tests |
| `appStoreConnectImages/`, `documentationImages/` | Pictures for the App Store and for this page |


## What you need
- iOS 15.0 or newer on the phone
- A Mac with Xcode. It was built with Xcode 27.3

The libraries come with Swift Package Manager and Xcode downloads them at the first opening. CocoaPods is not used anymore.

## Install
```
git clone https://github.com/bytepalai/IOS-App-First-Release.git
cd IOS-App-First-Release
```

Create the file with the App Store shared secret. It is not in git. The app builds without it, only the purchases need the one of App Store Connect:
```
cp BytePal/Config/Secrets.xcconfig.example BytePal/Config/Secrets.xcconfig
```

```
open BytePal.xcodeproj
```

## Run
Select the device in the top bar, to the right of the play button.

![Select the device](./documentationImages/select_device.png)

Then click the play button. The simulator takes some time to load and shows a black screen while the app starts. On a real phone, choose your own team in Signing & Capabilities first.

## Tests
In Xcode, Product > Test. Or in the terminal, with the name of a simulator you have:
```
xcodebuild -project BytePal.xcodeproj -scheme BytePal -destination "platform=iOS Simulator,name=iPhone 17" CODE_SIGNING_ALLOWED=NO test
```
6 tests with a made-up server, no network.

## How it works in short
1. `SceneDelegate.swift` opens the login page, or the chat when somebody is already logged in.
2. The login goes to the server with the email, Google, Apple or Facebook. The app keeps the user in the Keychain.
3. Each message is sent to the server, and the answer is added to the list and saved on the phone with Core Data.
4. The purchases use StoreKit. Pusher sends the notifications.

## Known limits
- The purchases use the first version of StoreKit, which Apple keeps but does not improve.
- The texts next to the prices are written in English in the code. The prices come from the App Store.
- The interface was made for the phones of 2020.


## Credits
[Alamofire](https://github.com/Alamofire/Alamofire), [Google Sign-In](https://github.com/google/GoogleSignIn-iOS), [Facebook SDK](https://github.com/facebook/facebook-ios-sdk), [Pusher Beams](https://github.com/pusher/push-notifications-swift), [Moya](https://github.com/Moya/Moya), [IQKeyboardManager](https://github.com/hackiftekhar/IQKeyboardManager). Each one has its own licence.
