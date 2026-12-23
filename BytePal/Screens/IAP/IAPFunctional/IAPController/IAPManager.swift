//
//  IAPManager.swift
//  BytePal
//
//  Created by may on 7/2/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// First version of the purchase manager. Not compiled, the good file is Components/IAP_Components/IAPManager.swift
import SwiftUI
import StoreKit
import Combine


// Use IAPManager.shared
class IAPManager: NSObject {
    static let shared = IAPManager()
    // Private so there is only one manager
    private override init() {
    super.init()
    }
    
    // Sends (text, success) to the screen
    let purchasePublisher = PassthroughSubject<(String, Bool), Never>()
    var totalRestoredPurchases: Int = 0

    // Product ids of the first version
    func returnProductIDs() -> Set<String> {
        let productIDs: Set = Set([
            "io.bytepal.www.consumable",
            "BytePal_AI.BytePal_Temp.Subscription"
        ])
      return productIDs
    }

    // Asks Apple for the products, the answer comes in productsRequest below
    func getProductsV5() {
      let productIDs = Set(returnProductIDs())
      let request = SKProductsRequest(productIdentifiers: Set(productIDs))
      request.delegate = self
      request.start()
    }
    
    // Returns the price with the currency of the product
    func getPriceFormatted(for product: SKProduct) -> String? {
      let formatter = NumberFormatter()
      formatter.numberStyle = .currency
      formatter.locale = product.priceLocale
      return formatter.string(from: product.price)
    }
}

// Answers of Apple about the products
extension IAPManager: SKProductsRequestDelegate, SKRequestDelegate {
    // Saves the products found, prints the ids that Apple does not know
    func productsRequest(_ request: SKProductsRequest, didReceive response: SKProductsResponse) {
        let badProducts = response.invalidProductIdentifiers
        let goodProducts = response.products
        if goodProducts.count > 0 {
            productsDB.shared.items = response.products
            print("bon ",productsDB.shared.items)
        }
        else {
            print("badProducts ",badProducts)
        }
    }

    // Request failed, but it still sends true
    internal func request(_ request: SKRequest, didFailWithError error: Error) {
      print("didFailWithError ",error)
      purchasePublisher.send(("Purchase request failed ",true))
    }

    // Request ended
    internal func requestDidFinish(_ request: SKRequest) {
      print("request did finish")
    }
}

// Handle Payment and States

// Follows the payments
extension IAPManager: SKPaymentTransactionObserver {
    // Start listening, has to be called at launch
    func startObserving() {
      SKPaymentQueue.default().add(self)
    }
    
    // Stop listening
    func stopObserving() {
      SKPaymentQueue.default().remove(self)
    }
    
    // false when purchases are blocked on the phone, for example by the parents
    func canMakePayments() -> Bool {
      return SKPaymentQueue.canMakePayments()
    }

    // Starts the payment, returns false when payments are blocked
    func purchaseV5(product: SKProduct) -> Bool {
      if !IAPManager.shared.canMakePayments() {
        return false
      } else {
        let payment = SKPayment(product: product)
      SKPaymentQueue.default().add(payment)
      }
      return true
    }
    
    // Called by Apple each time a payment changes
    func paymentQueue(_ queue: SKPaymentQueue, updatedTransactions transactions: [SKPaymentTransaction]) {
        transactions.forEach { (transaction) in
            // finishTransaction tells Apple the user received the product. There is no check of the receipt here
            switch transaction.transactionState {
                case .purchased:
                    SKPaymentQueue.default().finishTransaction(transaction)
                    purchasePublisher.send(("Purchased ",true))
                case .restored:
                    totalRestoredPurchases += 1
                    SKPaymentQueue.default().finishTransaction(transaction)
                    purchasePublisher.send(("Restored ",true))
                case .failed:
                    if let error = transaction.error as? SKError {
                        purchasePublisher.send(("Payment Error \(error.code) ",false))
                        print("Payment Failed \(error.code)")
                        print("Error Code: \(error.errorCode)")
                        print("NS Error: \(error._nsError)")
                    }
                    SKPaymentQueue.default().finishTransaction(transaction)
                case .deferred:
                    print("Ask Mom ...")
                    purchasePublisher.send(("Payment Diferred ",false))
                case .purchasing:
                    print("working on it...")
                    purchasePublisher.send(("Payment in Process ",false))
                default:
                    break
            }
        }
    }

    // Asks Apple for the past purchases
    func restorePurchasesV5() {
      totalRestoredPurchases = 0
      SKPaymentQueue.default().restoreCompletedTransactions()
    }

    // Tells if something was restored
    func paymentQueueRestoreCompletedTransactionsFinished(_ queue: SKPaymentQueue) {
      if totalRestoredPurchases != 0 {
          purchasePublisher.send(("IAP: Purchases successfull restored!",true))
      } else {
          purchasePublisher.send(("IAP: No purchases to restore!",true))
      }
    }

    // Restore failed or was cancelled
    func paymentQueue(_ queue: SKPaymentQueue, restoreCompletedTransactionsFailedWithError error: Error) {
      if let error = error as? SKError {
          if error.code != .paymentCancelled {
              purchasePublisher.send(("IAP Restore Error: " + error.localizedDescription,false))
          } else {
              purchasePublisher.send(("IAP Error: " + error.localizedDescription,false))
          }
      }
    }
}
