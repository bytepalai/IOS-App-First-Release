//
//  IAPManager.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/24/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//


import UIKit
import StoreKit

public typealias SuccessBlock = () -> Void
public typealias FailureBlock = (Error?) -> Void
public typealias ProductsBlock = ([SKProduct]) -> Void

let IAP_PRODUCTS_DID_LOAD_NOTIFICATION = Notification.Name("IAP_PRODUCTS_DID_LOAD_NOTIFICATION")

// Shown on the purchase page
enum IAPError: LocalizedError {
    case nothingToRestore
    
    var errorDescription: String? { return "There is no purchase to restore on this Apple ID" }
}

class IAPManager : NSObject{

    private var sharedSecret = ""
    
    // Make singelton object
    @objc static let shared = IAPManager()
    @objc private(set) var products = [SKProduct]()
    
    // BytePal server variable
    var userID: String?
    
    // Store Kit server variable
    private override init(){}

    private var productIds : Set<String> = []

    private var didLoadsProducts : ProductsBlock?

    private var successBlock : SuccessBlock?
    private var failureBlock : FailureBlock?

    private var refreshSubscriptionSuccessBlock : SuccessBlock?
    private var refreshSubscriptionFailureBlock : FailureBlock?

    // MARK:- Main methods

    // Init
    @objc func startWith(arrayOfIds : Set<String>!, sharedSecret : String, callback : @escaping  ProductsBlock){
        // Called at each login, removing first so we listen only once
        SKPaymentQueue.default().remove(self)
        SKPaymentQueue.default().add(self)
        self.didLoadsProducts = callback
        self.sharedSecret = sharedSecret
        self.productIds = arrayOfIds // The error is happening right here
        
        loadProducts()
    }
    
    // Called when the app closes
    func stopObserving() {
        SKPaymentQueue.default().remove(self)
    }
    
    func initIAP(userID: String) {
        IAPManager.shared.userID = userID
        ProductsStore.shared.initializeProducts()
    }

    func expirationDateFor(_ identifier : String) -> Date?{
        return UserDefaults.standard.object(forKey: identifier) as? Date
    }

    func isActive(product : SKProduct) -> Bool {
        if let date = expirationDateFor(product.productIdentifier), Date() < date {
            return true
        } else {
            return false
        }
    }

    func purchaseProduct(product : SKProduct, success: @escaping SuccessBlock, failure: @escaping FailureBlock){
        
        guard SKPaymentQueue.canMakePayments() else {
            // Without the callback the purchase screen stays blocked
            failure(nil)
            return
        }
        guard SKPaymentQueue.default().transactions.last?.transactionState != .purchasing else {
            failure(nil)
            return
        }
        self.successBlock = success
        self.failureBlock = failure
        let payment = SKPayment(product: product)
        SKPaymentQueue.default().add(payment)
    }

    func restorePurchases(success: @escaping SuccessBlock, failure: @escaping FailureBlock){
        prepareRestore(success: success, failure: failure)
        SKPaymentQueue.default().restoreCompletedTransactions()
    }

    // Keeps who to tell when Apple is done
    func prepareRestore(success: @escaping SuccessBlock, failure: @escaping FailureBlock){
        self.successBlock = success
        self.failureBlock = failure
    }

    /* It's the most simple way to send verify receipt request. Consider this code as for learning purposes. You shouldn't use current code in production apps.
     This code doesn't handle errors.
     */
    func refreshSubscriptionsStatus(userID: String, callback : @escaping SuccessBlock, failure : @escaping FailureBlock){
        guard let receiptUrl = Bundle.main.appStoreReceiptURL else {
            self.refreshSubscriptionSuccessBlock = callback
            self.refreshSubscriptionFailureBlock = failure
            refreshReceipt()
            // do not call block in this case. It will be called inside after receipt refreshing finishes.
            return
        }

        guard let receiptData = try? Data(contentsOf: receiptUrl).base64EncodedString() else {
            print("error: there is no receipt on this phone")
            failure(nil)
            return
        }
        if self.sharedSecret.isEmpty {
            print("error: IAP_SHARED_SECRET is empty, see BytePal/Config/Secrets.xcconfig.example")
        }

        #if DEBUG
        let sandbox = true
        #else
        let sandbox = false
        #endif
        verifyReceipt(userID: userID, receiptData: receiptData, receiptUrl: receiptUrl, sandbox: sandbox, callback: callback, failure: failure)
    }

    // Asks Apple to check the receipt. The callbacks are parameters so two checks at the same time don't mix
    private func verifyReceipt(userID: String, receiptData: String, receiptUrl: URL, sandbox: Bool, callback : @escaping SuccessBlock, failure : @escaping FailureBlock) {
        let urlString = sandbox ? "https://sandbox.itunes.apple.com/verifyReceipt" : "https://buy.itunes.apple.com/verifyReceipt"
        let requestData = ["receipt-data" : receiptData, "password" : self.sharedSecret, "exclude-old-transactions" : true] as [String : Any]
        var request = URLRequest(url: URL(string: urlString)!)
        request.httpMethod = "POST"
        request.setValue("Application/json", forHTTPHeaderField: "Content-Type")
        let httpBody = try? JSONSerialization.data(withJSONObject: requestData, options: [])
        request.httpBody = httpBody

        URLSession.shared.dataTask(with: request)  { (data, response, error) in
            DispatchQueue.main.async {
                guard let data = data, let json = (try? JSONSerialization.jsonObject(with: data, options: .allowFragments)) as? [String: Any] else {
                    print("error validating receipt: \(error?.localizedDescription ?? "")")
                    failure(error)
                    return
                }
                // 21007 is a sandbox receipt sent to production. It happens with TestFlight and the App Review
                if json["status"] as? Int == 21007 && !sandbox {
                    self.verifyReceipt(userID: userID, receiptData: receiptData, receiptUrl: receiptUrl, sandbox: true, callback: callback, failure: failure)
                    return
                }
                self.parseReceipt(userID: userID, json, url: receiptUrl, callback: callback, failure: failure)
            }
        }.resume()
    }

    /* It's the most simple way to get latest expiration date. Consider this code as for learning purposes. You shouldn't use current code in production apps.
     This code doesn't handle errors or some situations like cancellation date.
     */
    private func parseReceipt(userID:String, _ json : Dictionary<String, Any>, url:URL, callback : @escaping SuccessBlock, failure : @escaping FailureBlock) {
        guard let receipts_array = json["latest_receipt_info"] as? [Dictionary<String, Any>],
              let latestReceipt = json["latest_receipt"] as? String else {
            print("error: no subscription in the receipt, status \(json["status"] ?? "missing")")
            failure(nil)
            return
        }
        
        // Waiting until our server saved every subscription
        let group = DispatchGroup()
        var isEverythingSaved = true

        for receipt in receipts_array {
            guard let productID = receipt["product_id"] as? String,
                  let originalTransactionId = receipt["original_transaction_id"] as? String,
                  let purchaseDateMs = receipt["purchase_date_ms"] as? String,
                  let expiresDateMs = receipt["expires_date_ms"] as? String,
                  let webOrderLineItemId = receipt["web_order_line_item_id"] as? String else {
                print("error: a field is missing in the receipt")
                isEverythingSaved = false
                continue
            }

            let receiptUrl = "\(url)" // URL Type to String to be saved in the database

            // Post the receipt data to the backend
            group.enter()
            Receipt.sendReceipt(userID: userID,
                                productID: productID,
                                receiptUrl: receiptUrl,
                                originalTransactionId: originalTransactionId,
                                purchaseDateMs: purchaseDateMs,
                                expiresDateMs: expiresDateMs,
                                latestReceipt:latestReceipt,
                                webOrderLineItemId: webOrderLineItemId) { isSaved in
                isEverythingSaved = isEverythingSaved && isSaved
                group.leave()
            }

            if let date = Self.date(fromMilliseconds: expiresDateMs) {
                if date > Date() || UserDefaults.standard.object(forKey: productID) == nil{
                    // do not save expired date to user defaults to avoid overwriting with expired date
                    UserDefaults.standard.set(date, forKey: productID)
                }
            }
        }
        group.notify(queue: .main) {
            isEverythingSaved ? callback() : failure(nil)
        }
    }

    // Apple gives the dates in milliseconds as text. The text date was not read on a phone with another calendar
    static func date(fromMilliseconds text: String) -> Date? {
        guard let milliseconds = Double(text) else { return nil }
        return Date(timeIntervalSince1970: milliseconds / 1000)
    }

    /*
     Private method. Should not be called directly. Call refreshSubscriptionsStatus instead.
     */
    private func refreshReceipt() {
        let request = SKReceiptRefreshRequest(receiptProperties: nil)
        request.delegate = self
        request.start()
    }

    private func loadProducts(){
        let request = SKProductsRequest.init(productIdentifiers: productIds)
        request.delegate = self
        request.start()
    }
    
//    private func sortProducts(products: [SKProduct], completion: @escaping ([SKProduct]) -> Void) {
//        for index in 1..<products.count {
//            var value = products[index].price.doubleValue
//            var product = products[index]
//            var position = index
//
//            while position > 0 && products[position - 1].price.doubleValue > value {
//                self.products[position] = products[position - 1]
//                position -= 1
//            }
//
//            self.products[position] = product
//        }
//
//        completion(products)
//    }

    private func cleanUpRefeshReceiptBlocks(){
        self.refreshSubscriptionSuccessBlock = nil
        self.refreshSubscriptionFailureBlock = nil
    }
}

// MARK:- SKReceipt Refresh Request Delegate

extension IAPManager : SKRequestDelegate {

    func requestDidFinish(_ request: SKRequest) {
        if request is SKReceiptRefreshRequest {
            guard let userID = self.userID else { return }
            let callback = self.refreshSubscriptionSuccessBlock ?? {}
            let failure = self.refreshSubscriptionFailureBlock ?? {_ in}
            self.cleanUpRefeshReceiptBlocks()
            refreshSubscriptionsStatus(userID: userID, callback: callback, failure: failure)
        }
    }

    func request(_ request: SKRequest, didFailWithError error: Error){
        if request is SKReceiptRefreshRequest {
            self.refreshSubscriptionFailureBlock?(error)
            self.cleanUpRefeshReceiptBlocks()
        }
        print("error: \(error.localizedDescription)")
    }
}

extension SKProduct {
    
}

// MARK:- SKProducts Request Delegate

extension IAPManager: SKProductsRequestDelegate {

    public func productsRequest(_ request: SKProductsRequest, didReceive response: SKProductsResponse) {
        
        // Load products
        products = response.products
        
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: IAP_PRODUCTS_DID_LOAD_NOTIFICATION, object: nil)
            
            if response.products.count > 0 {
                self.didLoadsProducts?(self.products)
                self.didLoadsProducts = nil
            }

        }
    }
}

// MARK:- SKPayment Transaction Observer

extension IAPManager: SKPaymentTransactionObserver {

    public func paymentQueue(_ queue: SKPaymentQueue, updatedTransactions transactions: [SKPaymentTransaction]) {
        // Purchases that Apple must keep until our server saved them
        var paidTransactions = [SKPaymentTransaction]()
        for transaction in transactions {
            switch (transaction.transactionState) {
            case .purchased:
                paidTransactions.append(transaction)
                break
            case .failed:
                SKPaymentQueue.default().finishTransaction(transaction)
                print("purchase error : \(transaction.error?.localizedDescription ?? "")")
                self.failureBlock?(transaction.error)
                cleanUp()
                break
            case .restored:
                paidTransactions.append(transaction)
                break
            case .deferred:
                // Waiting for the parents, it can take days. Giving the screen back to the user
                self.failureBlock?(nil)
                cleanUp()
                break
            case .purchasing:
                break
            default:
                break
            }
        }
        if !paidTransactions.isEmpty {
            notifyIsPurchased(transactions: paidTransactions)
        }
    }

    // Apple calls it at the end of a restore. The purchases themselves come in updatedTransactions
    func paymentQueueRestoreCompletedTransactionsFinished(_ queue: SKPaymentQueue) {
        restoreFinished(hasPurchase: queue.transactions.contains { $0.transactionState == .restored })
    }
    
    func paymentQueue(_ queue: SKPaymentQueue, restoreCompletedTransactionsFailedWithError error: Error) {
        self.failureBlock?(error)
        cleanUp()
    }
    
    // Without this answer the page said nothing when there was nothing to restore
    func restoreFinished(hasPurchase: Bool) {
        if !hasPurchase {
            self.failureBlock?(IAPError.nothingToRestore)
            cleanUp()
        }
    }

    private func notifyIsPurchased(transactions: [SKPaymentTransaction]) {
        guard let userID = self.userID else { return }
        refreshSubscriptionsStatus(
            userID: userID,
            callback: {
            // Finished only now. Before, a network problem after the payment lost the purchase
            transactions.forEach { SKPaymentQueue.default().finishTransaction($0) }
            self.successBlock?()
            self.cleanUp()
        }) { (error) in
            // couldn't verify receipt. Not finished, so Apple gives it again at the next launch
            self.failureBlock?(error)
            self.cleanUp()
        }
    }

    func cleanUp(){
        self.successBlock = nil
        self.failureBlock = nil
    }
}
