//
//  Utilities.swift
//  BytePal
//
//  Created by Zain Haider on 14/02/2021.
//  Copyright © 2021 BytePal-AI. All rights reserved.
//

import UIKit
import Security


public class Utilities: NSObject {
    
    
    static func openLink(urlString: String) {
        guard let url  = URL(string: urlString) else {return}
        guard UIApplication.shared.canOpenURL(url) else {return}
        UIApplication.shared.open(url, options: [:])
    }
}

// Builds the JSON body of a request. JSONSerialization escapes the quotes and backslashes, a text written by hand does not
func jsonBody(_ fields: [String: String]) -> Data {
    return (try? JSONSerialization.data(withJSONObject: fields)) ?? Data()
}

// Keeps the user_id in the Keychain of the phone
enum UserIDStore {
    
    // Copy in memory, so we don't read the Keychain for each call
    private static var current: String?
    private static let query: [String: Any] = [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: "BytePal",
        kSecAttrAccount as String: "user_id"
    ]
    
    // Saving the user_id after a login
    static func save(_ userID: String) {
        current = userID
        // ThisDeviceOnly keeps it out of the backups
        let value: [String: Any] = [
            kSecValueData as String: Data(userID.utf8),
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        ]
        var status = SecItemUpdate(query as CFDictionary, value as CFDictionary)
        if status == errSecItemNotFound {
            status = SecItemAdd(query.merging(value) { $1 } as CFDictionary, nil)
        }
        if status != errSecSuccess {
            print("Error: user_id not saved in the Keychain, status \(status)")
        }
    }
    
    // Returns the user_id, or nil when nobody is logged in
    static func read() -> String? {
        if let current = current { return current }
        // Old versions had it in UserDefaults, moving it to the Keychain
        if let old = UserDefaults.standard.string(forKey: "user_id") {
            UserDefaults.standard.removeObject(forKey: "user_id")
            save(old)
            return old
        }
        var search = query
        search[kSecReturnData as String] = true
        var result: AnyObject?
        guard SecItemCopyMatching(search as CFDictionary, &result) == errSecSuccess, let data = result as? Data else { return nil }
        current = String(data: data, encoding: .utf8)
        return current
    }
    
    // Called at logout
    static func delete() {
        current = nil
        UserDefaults.standard.removeObject(forKey: "user_id")
        SecItemDelete(query as CFDictionary)
    }
}
