//
//  PrivyManager.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import Foundation
import PrivySDK

final class PrivyManager {
    
    static let shared = PrivyManager()
    var privy: Privy!
    var privyUser: PrivyUser!
    
    private init() {}
    
    /// 初始化 SDK（建议在 AppDelegate 调用）
    func initPrivy() {
#if DEBUG
        let logConf = PrivyLoggingConfig(logLevel: .debug)
#else
        let logConf = PrivyLoggingConfig(logLevel: .none)
#endif
        
        let config = PrivyConfig(appId: "cm982zto600a7jp0l8xaamuw3",
                                 appClientId: "client-WY5iji5t5ivA6Rg2Z6zt7v8Pn27Egzcph9gnNf3KLsiXb",
                                 loggingConfig: logConf)
        privy = PrivySdk.initialize(config: config)
    }
    
    func awaitReady() async {
        await privy.awaitReady()
    }

    var authState: AuthState {
        return privy.authState
    }
    
    func embeddedWalletAddress() -> String? {
        if privyUser == nil || privy == nil { return nil }
        for account in privyUser.linkedAccounts {
            if case .embeddedWallet(let wallet) = account {
                let walletAddress = wallet.address
                return walletAddress
            }
        }
        return nil
    }
}
