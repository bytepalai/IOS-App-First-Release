//
//  PurchaseButton.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/24/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//


// Button around one subscription card. Used by PurchaseView
import Foundation
import SwiftUI
import StoreKit

// block runs on a tap, product is the subscription to show
struct PurchaseButton : View {
    
    // Arguments
    
    //// Closure for sotre kit success indication
    // Both are optional with !, forgetting one crashes at the first use
    var block : SuccessBlock!
    
    var product : SKProduct!
    
    var body: some View {
        
        Button(action: {
            
            // Starting the purchase, then printing the price for debug
            self.block()
            print("price is", self.product.localizedPrice())
            print(self.product.localizedPrice())
           
        }) {
            
            // The card finds its text with the product id
            IAPCard(identifier: String(self.product.productIdentifier))
            
            }
//        .shadow(color: convertHextoRGB(hexColor: "000000").opacity(0.48), radius: 3, x: 3, y: 6)
        .padding([.leading, .trailing])
//        .cornerRadius(20, antialiased: true)
    }
        
}
