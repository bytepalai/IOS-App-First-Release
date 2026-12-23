//
//  Constants.swift
//  SwiftUIChatMessage
//
//  Created by Scott Hom on 6/28/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Address of the server and of the website. This is the file compiled in the app, Components/Networking has an old copy
import Foundation
import Network

// URL Constants
// Address of the API. The same address is written in NetWorkServices.swift, change both together
var API_HOSTNAME: String = "https://api.bytepal.io"
// Website with the terms and the privacy pages
var WEBPAGE_HOSTNAME: String = "https://www.bytepal.io"
// Not used
let navigationBarHeight: Int = 168

// Answer with only a user_id, not used
struct IDResponse: Codable {
    var user_id: String
}
