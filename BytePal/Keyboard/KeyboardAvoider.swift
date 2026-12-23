//
//  KeyboardAvoider.swift
//  BytePal
//
//  Created by may on 7/14/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Follows the height of the keyboard. Not compiled, IQKeyboardManager does this job now
import SwiftUI

// Publishes the height of the keyboard and if it is open
final class KeyboardResponder: ObservableObject {
    // Extra space in points added to the keyboard height
    let keyBoardHeight: Int = 144
    private var notificationCenter: NotificationCenter
    @Published private(set) var currentHeight: CGFloat = 0
    @Published private(set) var isUp: Bool = false

    // Listening to the keyboard notifications of IOS
    init(center: NotificationCenter = .default) {
        notificationCenter = center
        notificationCenter.addObserver(self, selector: #selector(keyBoardWillShow(notification:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        notificationCenter.addObserver(self, selector: #selector(keyBoardWillHide(notification:)), name: UIResponder.keyboardWillHideNotification, object: nil)
    }

    // Stop listening when the object is gone
    deinit {
        notificationCenter.removeObserver(self)
    }

    // Called when the keyboard opens, reads its height
    @objc func keyBoardWillShow(notification: Notification) {
        if let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue {
            currentHeight = keyboardSize.height + CGFloat(keyBoardHeight)
            isUp = true
        }
    }

    // Called when the keyboard closes
    @objc func keyBoardWillHide(notification: Notification) {
        currentHeight = 0
        isUp = false
    }
}
