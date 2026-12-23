//
//  Extensions.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/24/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//

// Text helpers for the subscriptions
import Foundation
import StoreKit



// Added to the product object of StoreKit
extension SKProduct {
    
    // Returns and prints if the subscription is active, expired or never bought, from the date saved on the phone. Not called today
    func subscriptionStatus() -> String {
        // Date saved by parseReceipt in IAPManager
        if let expDate = IAPManager.shared.expirationDateFor(productIdentifier) {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            formatter.timeStyle = .medium
            
            let dateString = formatter.string(from: expDate)
            
            if Date() > expDate {
                print("Subscription expired: \(localizedTitle) at: \(dateString)")
                return "Subscription expired: \(localizedTitle) at: \(dateString)"
            } else {
                print("Subscription active: \(localizedTitle) until:\(dateString)")
                return "Subscription active: \(localizedTitle) until:\(dateString)"
            }
        } else {
            print("Subscription not purchased: \(localizedTitle)")
            return "Subscription not purchased: \(localizedTitle)"
        }
    }
    
    // Price with the currency of the App Store country, only printed by PurchaseButton
    func localizedPrice() -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = priceLocale
        let text = formatter.string(from: price)
        // Crashes on a product that is not a subscription
        let period = subscriptionPeriod!.unit
        var periodString = ""
        // Period as text, built but not returned
        switch period {
        case .day:
            periodString = "day"
        case .month: 
            periodString = "month"
        case .week:
            periodString = "week"
        case .year:
            periodString = "year"
        default:
            break
        }
        let unitCount = subscriptionPeriod!.numberOfUnits
        let unitString = unitCount == 1 ? periodString : "\(unitCount) \(periodString)s"
        // Only the price is returned, the line below also had the period
        return text!
        //return (text ?? "") + "\nper \(unitString)"
    }

}
