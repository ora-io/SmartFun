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
    
    var privyAccessToken: String?
    var privyWalletAddress: String?
    
    private init() {}
    
    /// 初始化 SDK（建议在 AppDelegate 调用）
    func initPrivy() {
#if DEBUG
        let logConf = PrivyLoggingConfig(logLevel: .debug)
        let appId = "cmb0fu3fr01p8jx0n8s5clh4f"
        let appClientId = "client-WY6LyGA2LU4mcPo1soqNd8mY9t1wAX4iBNF2hjn5stoAY"
//        let appId = "cm982zto600a7jp0l8xaamuw3"    // mine
//        let appClientId = "client-WY5iji5t5ivA6Rg2Z6zt7v8Pn27Egzcph9gnNf3KLsiXb"    // mine
#else
        let logConf = PrivyLoggingConfig(logLevel: .none)
        let appId = "cmb0fu3fr01p8jx0n8s5clh4f"
        let appClientId = "client-WY6LyGA2LU4mcPo1soqNd8mY9t1wAX4iBNF2hjn5stoAY"
#endif
        print("privy version: \(PrivySDKVersionNumber)")
        let config = PrivyConfig(appId: appId,
                                 appClientId: appClientId,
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
                self.privyWalletAddress = wallet.address
                return wallet.address
            } catch {
                print("创建钱包失败: \(error)")
                return nil
            }
        }
    }
    
//    func signMessage(_ message: String) async throws -> String {
//        guard let wallet = privyUser?.embeddedEthereumWallets.first else {
//            throw NSError(domain: "No embedded wallet found", code: -1)
//        }
//
//        let address = wallet.address
//        let rpcRequest = EthereumRpcRequest(
//            method: "personal_sign",
//            params: [message, address]  // 注意参数顺序
//        )
//
//        let signature = try await wallet.provider.request(rpcRequest)
//        return signature
//    }
}

extension PrivyManager {
    func sendNativeETH(to recipient: String, amount: String) async throws -> String? {
        guard let wallet = PrivyManager.shared.privyUser?.embeddedEthereumWallets.first else {
            throw NSError(domain: "No embedded wallet", code: -1)
        }

        guard let wei = BigUInt(amount, decimals: 18) else {
            throw NSError(domain: "Invalid amount", code: -2)
        }
        
        // 切换网络
        let contractAttr = SFContractAttrModel(chain: .base)
        await wallet.provider.switchChain(chainId: contractAttr.chainId, rpcUrl: contractAttr.baseRpcUrl)

        let tx = try JSONEncoder().encode([
            "to": recipient,
            "value":  "0x" + wei.toHexString(), // 100000 in hex
            "chainId": contractAttr.chainIdHex,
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
    
    func sendERC20Token(tokenAddress: String, to recipient: String, amount: String, decimals: Int) async throws -> (String?, Error?) {
        guard let wallet = privyUser?.embeddedEthereumWallets.first else {
            throw NSError(domain: "No embedded wallet", code: -1)
        }

        // 转换为整数（考虑 decimals）
        guard let value = BigUInt(amount, decimals: decimals) else {
            throw NSError(domain: "Invalid token amount", code: -2)
        }
        
        // 切换网络
        let contractAttr = SFContractAttrModel(chain: .base)
        await wallet.provider.switchChain(chainId: contractAttr.chainId, rpcUrl: contractAttr.baseRpcUrl)

        // 构造 ERC-20 transfer 函数的 calldata
        let methodId = "a9059cbb" // transfer(address,uint256)
        let toCleaned = recipient.lowercased().replacingOccurrences(of: "0x", with: "")
        let toPadded = toCleaned.leftPadded(to: 64)
        let amountHex = String(value, radix: 16).leftPadded(to: 64)
        let data = "0x" + methodId + toPadded + amountHex

        // 构造交易参数
        let tx: [String: Any] = [
            "to": tokenAddress,
            "value": "0x0",
            "data": data,
            "chainId": contractAttr.chainIdHex,
            "from": wallet.address
        ]

        // 编码为 JSON string
        let jsonData = try JSONSerialization.data(withJSONObject: tx, options: [])
        guard let jsonString = String(data: jsonData, encoding: .utf8) else {
            throw NSError(domain: "Encoding error", code: -3)
        }

        // 发起请求
        do {
            let hash = try await wallet.provider.request(
                EthereumRpcRequest(
                    method: "eth_sendTransaction",
                    params: [jsonString]
                )
            )
            return (hash, nil)
        } catch {
            print("❌ ERC20 transfer failed: \(error.localizedDescription)")
            return (nil, error)
        }
    }

//    func signTypedData(domain: [String: Any], types: [String: Any], primaryType: String, message: [String: Any]) async throws -> String {
//        guard let wallet = privyUser?.embeddedEthereumWallets.first else {
//            throw NSError(domain: "No embedded wallet", code: -1)
//        }
//        
//        // 构造完整的 typedData 对象
//        let typedData: [String: Any] = [
//            "types": types,
//            "primaryType": primaryType,
//            "domain": domain,
//            "message": message
//        ]
//        
//        // 转换为 JSON 字符串
//        guard let jsonData = try? JSONSerialization.data(withJSONObject: typedData),
//              let jsonString = String(data: jsonData, encoding: .utf8) else {
//            throw NSError(domain: "Failed to serialize typed data", code: -2)
//        }
//        
//        // 发送签名请求
//        let signature = try await wallet.provider.request(
//            EthereumRpcRequest(
//                method: "eth_signTypedData_v4",
//                params: [wallet.address, jsonString]
//            )
//        )
//        return signature
//    }
    
//    func switchToBaseSepolia() async throws {
//        let wallet = privyUser.embeddedEthereumWallets[0]
//        try await wallet.provider.switchChain(chainId: 84532, rpcUrl: "https://base-sepolia-rpc.publicnode.com/")
//        
//        // 等待网络切换完成
//        var retryCount = 0
//        while retryCount < 5 {
//            let currentChainId = await wallet.provider.chainId
//            if currentChainId == 84532 {
//                print("Successfully switched to Base Sepolia")
//                return
//            }
//            try await Task.sleep(nanoseconds: 1_000_000_000) // 等待1秒
//            retryCount += 1
//        }
//        throw NSError(domain: "Failed to switch network", code: -1)
//    }
}
