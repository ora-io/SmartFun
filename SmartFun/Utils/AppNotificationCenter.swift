//
//  Untitled.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-20.
//

import Foundation

final class AppNotificationCenter {
    static let shared = AppNotificationCenter()
    private init() {}

    func post(_ name: Notification.Name, object: Any? = nil, userInfo: [AnyHashable: Any]? = nil) {
        NotificationCenter.default.post(name: name, object: object, userInfo: userInfo)
    }

    func observe(_ name: Notification.Name, using block: @escaping (Notification) -> Void) -> NSObjectProtocol {
        NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main, using: block)
    }

    func remove(_ observer: Any) {
        NotificationCenter.default.removeObserver(observer)
    }
}

extension Notification.Name {
    static let userDidLogin = Notification.Name("userDidLogin")
    static let totalAssetsUpdated = Notification.Name("totalAssetsUpdated")
}
