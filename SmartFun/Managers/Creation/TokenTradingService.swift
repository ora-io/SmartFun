//
//  TokenTradingService.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-06-18.
//

import Web3
import Web3ContractABI
import Foundation
import PrivySDK

class TokenTradingService {
    private init() {}
    static let shared = TokenTradingService()
    private let contractAttr = SFContractAttrModel(chain: .base)
    
    // MARK: -
    private func getContractAddress() -> EthereumAddress? {
        guard let contractAddress = try? EthereumAddress(hex: contractAttr.aiMemeFactoryProxy, eip55: false) else {
            return nil
        }
        return contractAddress
    }
    
    private func getWeb3Client() -> Web3 {
        return Web3(rpcURL: contractAttr.baseRpcUrl)
    }
}

// MARK: - Estimate
extension TokenTradingService {
    /// Estimate token amount
    /// - Parameters:
    ///     - tokenAddr: SmartToken地址（查询初始化数量时，即create时，传0）
    ///     - tokenIn: 支付的抵押资产地址（如oraToken，USDC等）
    ///     - amount: 支持的抵押资产的数量
    func estimateTokenAmount(tokenAddr: String = "0x0000000000000000000000000000000000000000", tokenIn: String, amount: BigUInt) async throws -> EstimateTokenAmountResponse? {
        guard let contractAddress = getContractAddress() else {
            throw NSError(domain: "Invalid contract address", code: -1)
        }
        guard let abiData = SFABIConstants.estimateTokenAmount_JSON.data(using: .utf8) else {
            throw NSError(domain: "Invalid ABI JSON", code: -10)
        }
        
        let args = EstimateTokenAmountConfig(tokenAddr: tokenAddr, tokenIn: tokenIn, amountCollateral: amount)
        let web3 = getWeb3Client()
        do {
            let contract = try web3.eth.Contract(json: abiData, abiKey: nil, address: contractAddress)
            return try await withCheckedThrowingContinuation { continuation in
                contract["estimateTokenAmount"]!(args).call { (result, error) in
                    if let error = error {
                        continuation.resume(throwing: error)
                    } else if let result = result {
                        let obj = EstimateTokenAmountResponse(from: result)
                        continuation.resume(returning: obj)
                    } else {
                        continuation.resume(throwing: NSError(domain: "No dadta returned", code: -2))
                    }
                }
            }
        } catch {
            throw error
        }
    }
    
    /// Estimate collateral amount
    func estimateCollateralAmount(tokenAddr: String, amount: BigUInt) async throws -> EstimateCollateralAmountResponse? {
        guard let contractAddress = getContractAddress() else {
            throw NSError(domain: "Invalid contract address", code: -1)
        }
        guard let abiData = SFABIConstants.estimateCollateralAmount_JSON.data(using: .utf8) else {
            throw NSError(domain: "Invalid ABI JSON", code: -10)
        }
        
        let args = EstimateCollateralConfig(tokenAddr: tokenAddr, tokenAmount: amount)
        let web3 = getWeb3Client()
        do {
            let contract = try web3.eth.Contract(json: abiData, abiKey: nil, address: contractAddress)
            return try await withCheckedThrowingContinuation { continuation in
                contract["estimateCollateralAmount"]!(args).call { (result, error) in
                    if let error = error {
                        continuation.resume(throwing: error)
                    } else if let result = result {
                        let obj = EstimateCollateralAmountResponse(from: result)
                        continuation.resume(returning: obj)
                    } else {
                        continuation.resume(throwing: NSError(domain: "No dadta returned", code: -2))
                    }
                }
            }
        } catch {
            throw error
        }
    }
}

// MARK: - BuyExactIn
extension TokenTradingService {
    
    /// 买入smart token
    ///  - parameters:
    ///      - targetToken: 要买入的smart token
    ///      - collateralAmount: 愿意抵押的ora token数量
    func buyExactIn(targetToken: String, collateralAmount: Double) async throws {
        guard let walletAddress = PrivyManager.shared.privyWalletAddress else {
            throw NSError(domain: "Invalid wallet address", code: -1)
        }
        guard let wallet = PrivyManager.shared.privyUser.embeddedEthereumWallets.first else {
            throw NSError(domain: "No embedded wallet", code: -1)
        }
        await wallet.provider.switchChain(chainId: contractAttr.chainId, rpcUrl: contractAttr.baseRpcUrl)
        
        guard let contractAddress = getContractAddress() else {
            throw NSError(domain: "Invalid contract address", code: -1)
        }
        guard let abiData = SFABIConstants.buyExactIn_JSON.data(using: .utf8) else {
            throw NSError(domain: "Invalid ABI JSON", code: -10)
        }
        
        let web3 = getWeb3Client()
        let contract = try web3.eth.Contract(json: abiData, abiKey: nil, address: contractAddress)

        let testToken = "0x64bd7e4f2e18907bdf9613c1de7e14a81facc528"
        let bigAmount = Utils.amountToWei(collateralAmount)
        guard let estimateRes = try await self.estimateTokenAmount(tokenAddr: testToken, tokenIn: contractAttr.oraToken, amount: bigAmount!),
              let tokensOut = estimateRes.tokensOut else {
            throw NSError(domain: "Failed to estimate token amount", code: -200)
        }
        
#warning("滑点逻辑？？？？？")
        let outMin = tokensOut
        
        // 先假设抵押100个ora
        guard let cAmount = Utils.amountToWei(collateralAmount) else {
            throw NSError(domain: "Failed to convert params", code: -100)
        }
        
        let config = BuyExactInConfig(token: testToken,
                                      amountOutMin: outMin,
                                      collateralAmount: cAmount,
                                      tokenIn: contractAttr.oraToken,
                                      amountIn: cAmount)
        let data = contract["buyExactIn"]!(config).encodeABI()
        
        // 5. 构造交易参数
        let nonce2 = try await TokenCreationService.shared.fetchTransactionNonce()
        let nonceValue = nonce2.quantity + 1
        print("Buy (approve) nonce: \(nonceValue)")
        let tx = try JSONEncoder().encode([
            "to": contractAttr.aiMemeFactoryProxy,
            "value": "0x0",
            "chainId": contractAttr.chainIdHex,
            "from": walletAddress,
            "data": data?.hex() ?? "",
            "nonce": "0x" + String(nonceValue, radix: 16),
            "gas": "0x" + String(BigUInt(50000000), radix: 16),
            "maxFeePerGas": "0x" + String(BigUInt(3 * 1e9), radix: 16),
            "maxPriorityFeePerGas": "0x" + String(BigUInt(1.5 * 1e9), radix: 16),
            "type": "0x2"
        ])
        
        guard let txString = String(data: tx, encoding: .utf8) else {
            throw NSError(domain: "Failed to encode transaction", code: -1)
        }
        let trimmedTx = txString.replacingOccurrences(of: "0000000000000000000000000000000000000000000000000000000000000020", with: "")
        
        // 6. Privy签名交易
        let signedTx = try await wallet.provider.request(
            EthereumRpcRequest(
                method: "eth_signTransaction",
                params: [trimmedTx]
            )
        )
//        print("Transaction signed: \(signedTx)")

        // 7. 发送签名后的交易
        let transactionHash = try await wallet.provider.request(
            EthereumRpcRequest(
                method: "eth_sendRawTransaction",
                params: [signedTx]
            )
        )
        print("BuyExactIn sent with hash: \(transactionHash)")
    }
}

// MARK: - sell
extension TokenTradingService {
    func sellExactIn(targetToken: String, tokenAmount: Double) async throws {
        guard let walletAddress = PrivyManager.shared.privyWalletAddress else {
            throw NSError(domain: "Invalid wallet address", code: -1)
        }
        guard let wallet = PrivyManager.shared.privyUser.embeddedEthereumWallets.first else {
            throw NSError(domain: "No embedded wallet", code: -1)
        }
        await wallet.provider.switchChain(chainId: contractAttr.chainId, rpcUrl: contractAttr.baseRpcUrl)
        
        guard let contractAddress = getContractAddress() else {
            throw NSError(domain: "Invalid contract address", code: -1)
        }
        guard let abiData = SFABIConstants.sellExactIn_JSON.data(using: .utf8) else {
            throw NSError(domain: "Invalid ABI JSON", code: -10)
        }
        
        let web3 = getWeb3Client()
        let contract = try web3.eth.Contract(json: abiData, abiKey: nil, address: contractAddress)

        let testToken = "0x64Bd7E4f2E18907BDf9613c1de7e14A81FAcC528"
        // 调用合约估算获得的收入
        let bigAmount = Utils.amountToWei(tokenAmount)
        guard let estimateRes = try await self.estimateCollateralAmount(tokenAddr: testToken, amount: bigAmount!),
              let tokensOut = estimateRes.collateralOut else {
            throw NSError(domain: "Failed to estimate token amount", code: -200)
        }
        let config = SellExactInConfig(token: testToken, tokenAmount: bigAmount!, amountCollateralMin: tokensOut)
        let data = contract["sellExactIn"]!(config).encodeABI()
        
        let nonce2 = try await TokenCreationService.shared.fetchTransactionNonce()
        let nonceValue = nonce2.quantity + 1
        print("Buy (approve) nonce: \(nonceValue)")
        let tx = try JSONEncoder().encode([
            "to": contractAttr.aiMemeFactoryProxy,
            "value": "0x0",
            "chainId": contractAttr.chainIdHex,
            "from": walletAddress,
            "data": data?.hex() ?? "",
            "nonce": "0x" + String(nonceValue, radix: 16),
            "gas": "0x" + String(BigUInt(50000000), radix: 16),
            "maxFeePerGas": "0x" + String(BigUInt(3 * 1e9), radix: 16),
            "maxPriorityFeePerGas": "0x" + String(BigUInt(1.5 * 1e9), radix: 16),
            "type": "0x2"
        ])
        
        guard let txString = String(data: tx, encoding: .utf8) else {
            throw NSError(domain: "Failed to encode transaction", code: -1)
        }
        let trimmedTx = txString.replacingOccurrences(of: "0000000000000000000000000000000000000000000000000000000000000020", with: "")
        let signedTx = try await wallet.provider.request(
            EthereumRpcRequest(
                method: "eth_signTransaction",
                params: [trimmedTx]
            )
        )

        let transactionHash = try await wallet.provider.request(
            EthereumRpcRequest(
                method: "eth_sendRawTransaction",
                params: [signedTx]
            )
        )
        print("BuyExactIn sent with hash: \(transactionHash)")
    }
}
