//
//  NetworkingController.swift
//  BytePal
//
//  Created by Scott Hom on 8/4/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Checks if the phone has a network. Used by LoginView and the social login buttons before loading the history
import Foundation
import Network
import SwiftUI

// Old version, kept as a comment
//extension NetStatus {
//    static func startNetworkMonitoring() {
//        let monitor = NWPathMonitor()
//        let queue = DispatchQueue(label: "Monitor")
//        monitor.start(queue: queue)
//    }
//
//    static func getNetworkConnectionStatus() -> Bool {
//        return self.monitor.currentPath.status == .satisfied
//    }
//
//    static func getCellularConnectionStatus() -> Bool {
//        return self.monitor.currentPath.isExpensive
//    }
//
//    static func createJSON(data: [String: String]) -> String {
//        let jsonData = try! JSONSerialization.data(withJSONObject: data)
//        let jsonNSString = NSString(data: jsonData, encoding: String.Encoding.utf8.rawValue)
//        let jsonString = jsonNSString! as String
//        return jsonString
//    }
//}

import Network

// Kinds of connection, not used
public enum ConnectionType {
    case wifi
    case ethernet
    case cellular
    case unknown
}

// Wrapper around NWPathMonitor
class NetworkStatus {
    
    // Does nothing, the monitor is created and thrown away
    static func getNetworkStatus() {
        let monitor = NWPathMonitor()
    }
    
    // Gives ["status": true or false, "cellular": true or false] to completion
    // completion runs on the "Monitor" thread and not on the main thread, so the caller must go back to main before touching the UI
    static func checkNetworkStatus(completion: @escaping ([String : Bool]) -> Void) {
        let monitor = NWPathMonitor()
        var connectionStatus = [String: Bool]()
        
        // Called with the current state, and called again each time the network changes because the monitor is never cancelled
        monitor.pathUpdateHandler = { path in
            if path.status == .satisfied {
                connectionStatus["status"] = true
            } else {
                connectionStatus["status"] = false
            }

            // isExpensive is also true for a personal hotspot
            connectionStatus["cellular"] = path.isExpensive ? true : false
            completion(connectionStatus)
        }
        
        // Own queue so the main thread is not blocked
        let queue = DispatchQueue(label: "Monitor")
        monitor.start(queue: queue)
    }

}

