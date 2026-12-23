//
//  MapIAP.swift
//  BytePal
//
//  Created by Paul Ngouchet on 9/1/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//


// Text and image of each subscription card, read by IAPCard
import Foundation

//  Product information for IAP
// product id: [image name, title, price, button text]
// The prices are written by hand, they don't follow App Store Connect
let MAPIAP = [subscription_1:["message1", "1000 Messages","$1.99/month", "select"],
               subscription_2:["message2", "2000 Messages", "$2.99/month", "select"],
               subscription_3:["message3", "Unlimited Messages", "$3.99/month", "select"]]
