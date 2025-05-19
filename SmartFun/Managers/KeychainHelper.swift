//
//  KeychainHelper.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-19.
//

import KeychainAccess

class KeychainHelper {
    static let shared = KeychainHelper()
    
    private let keychain = Keychain(service: "io.ora.SmartFun")

    private init() {}

    func saveToken(_ token: String) {
        do {
            try keychain.set(token, key: "userToken")
            print("✅ Token saved")
        } catch {
            print("❌ Save error: \(error)")
        }
    }

    func readToken() -> String? {
        do {
            let token = try keychain.get("userToken")
            return token
        } catch {
            print("❌ Read error: \(error)")
            return nil
        }
    }

    func deleteToken() {
        do {
            try keychain.remove("userToken")
            print("✅ Token deleted")
        } catch {
            print("❌ Delete error: \(error)")
        }
    }
}
