//
//  PrivyManager.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import Foundation
import PrivySDK
import BigInt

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
        print("privy version: \(PrivySDKVersionNumber)")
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
    
    func embeddedWalletAddress() async -> String? {
        if privyUser == nil || privy == nil { return nil }
        let wallets = privyUser.embeddedEthereumWallets
        if wallets.count > 0 {
            return wallets[0].address
        } else {
            do {
                let wallet = try await privyUser.createEthereumWallet(allowAdditional: false)
                return wallet.address
            } catch {
                print("创建钱包失败: \(error)")
                return nil
            }
        }
    }
    
    func signMessage(_ message: String) async throws -> String {
        guard let wallet = privyUser?.embeddedEthereumWallets.first else {
            throw NSError(domain: "No embedded wallet found", code: -1)
        }

        let address = wallet.address
        let rpcRequest = EthereumRpcRequest(
            method: "personal_sign",
            params: [message, address]  // 注意参数顺序
        )

        let signature = try await wallet.provider.request(rpcRequest)
        return signature
    }
}

extension PrivyManager {
    func sendNativeETH(to recipient: String, amount: String) async throws -> String? {
        guard let wallet = PrivyManager.shared.privyUser?.embeddedEthereumWallets.first else {
            throw NSError(domain: "No embedded wallet", code: -1)
        }

        guard let wei = BigUInt(amount, decimals: 18) else {
            throw NSError(domain: "Invalid amount", code: -2)
        }

        let tx = try JSONEncoder().encode([
            "to": recipient,
            "value":  "0x" + wei.toHexString(), // 100000 in hex
            "chainId": "0x2105", // 8453 (Base) in hex
            "from": wallet.address
        ])
        
        guard let txString = String(data: tx, encoding: .utf8) else {
            print("sendNativeETH -> Data encoding error")
            return nil
        }
    
        do {
            let transactionHash = try await wallet.provider.request(
                EthereumRpcRequest(
                    method: "eth_sendTransaction",
                    params: [txString]
                )
            )
            return transactionHash
        } catch {
            print("Send failed: \(error.localizedDescription)")
            return nil
        }
    }
}
