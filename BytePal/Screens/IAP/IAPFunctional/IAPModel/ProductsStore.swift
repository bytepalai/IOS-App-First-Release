//
//  ProductsStore.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/24/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//


// Keeps the subscriptions loaded from the App Store for PurchaseView
import Foundation
import SwiftUI
import Combine
import StoreKit

// Use ProductsStore.shared
class ProductsStore : ObservableObject {
        
    // BytePal singelton Object
    static let shared = ProductsStore()

    // Products list
    @Published var products: [SKProduct] = []
    
    // little trick to force reload ContentView from PurchaseView by just changing any Published value
    @Published var anyString = "123"
    
    // Changes anyString so the views that observe this object are drawn again
    func handleUpdateStore(){
        anyString = UUID().uuidString
    }
    
    // Loads the 3 subscriptions. Called by IAPManager.initIAP after each login
    func initializeProducts(){
        IAPManager.shared.startWith(arrayOfIds: [subscription_1, subscription_2, subscription_3], sharedSecret: shared_secret) { products in
            // products comes in the order of Apple, not always the order of the ids above
            self.products = products
            
            // Moving the third product to the top, then the first and the second. Crashes when Apple returns less than 3 products
            let temp = self.products[0]
            self.products[0] = self.products[2]
            let temp2 = self.products[1]
            self.products[1] = temp
            self.products[2] = temp2
            
        }
    }
}
