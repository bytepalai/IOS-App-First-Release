//
//  ProductDB.swift
//  BytePal
//
//  Created by may on 7/12/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// List of products of the first version. Not compiled in the app
import Foundation
import StoreKit

// Use productsDB.shared
final class productsDB: ObservableObject, Identifiable {
  static let shared = productsDB()
  // Tells the views to redraw before each change
  var items:[SKProduct] = []
  {
    willSet {
      DispatchQueue.main.async {
        self.objectWillChange.send()
      }
    }
  }
}
