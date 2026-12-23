//
//  ProductsStore.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/24/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//


import Foundation
import SwiftUI
import Combine
import StoreKit

class ProductsStore : ObservableObject {
        
    // BytePal singelton Object
    static let shared = ProductsStore()

    // Products list
    @Published var products: [SKProduct] = []
    
    // little trick to force reload ContentView from PurchaseView by just changing any Published value
    @Published var anyString = "123"
    
    func handleUpdateStore(){
        anyString = UUID().uuidString
    }
    
    func initializeProducts(){
        IAPManager.shared.startWith(arrayOfIds: [subscription_1, subscription_2, subscription_3], sharedSecret: shared_secret) { products in
            // Premium first. Sorting by id because Apple can return less than 3 products, and it was crashing here
            let order = [subscription_3, subscription_1, subscription_2]
            self.products = products.sorted {
                (order.firstIndex(of: $0.productIdentifier) ?? order.count) < (order.firstIndex(of: $1.productIdentifier) ?? order.count)
            }
        }
    }
}
