//
//  Constants.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/24/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//


import Foundation

// Product ID for subscriptions
let subscription_1 = "BytePal.AI.1000.Messages.Subscription"
let subscription_2 = "BytePal.AI.2000.Messages.Subscription"
let subscription_3 = "BytePal.AI.Premium.Messages.Subscription"

//  Shared secret API key for IAP
// Read from BytePal/Config/Secrets.xcconfig through Info.plist, never write the value here
let shared_secret = Bundle.main.object(forInfoDictionaryKey: "IAPSharedSecret") as? String ?? ""

// Terms of service text
let terms_text = "Premium subscription is required to get access to more messages. Regardless whether the subscription has free trial period or not it automatically renews with the price and duration given above unless it is canceled at least 24 hours before the end of the current period. Payment will be charged to your Apple ID account at the confirmation of purchase. Your account will be charged for renewal within 24 hours prior to the end of the current period. You can manage and cancel your subscriptions by going to your account settings on the App Store after purchase. Any unused portion of a free trial period, if offered, will be forfeited when the user purchases a subscription to that publication, where applicable."


struct app_settings {
    static let shadow = 0.2
}


struct links {
    static let termsOfUse = "https://bytepal.io/terms"
    static let privacyPolicy = "https://bytepal.io/privacy"
}
