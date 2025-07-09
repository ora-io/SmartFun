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

// MARK: - Estimate - SmartFun合约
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
    ///    - targetToken: 要买入的smart token
    ///    - collateralAmount: 愿意抵押的ora token数量
    ///    - estimateObj: 调用合约estimateTokenAmount的返回值
    func buyExactIn(targetToken: String, collateralAmount: Double, estimateObj: EstimateTokenAmountResponse) async throws -> String {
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

//        let testToken = "0x64bd7e4f2e18907bdf9613c1de7e14a81facc528"
//        let bigAmount = Utils.amountToWei(100000)
//        guard let estimateRes = try await self.estimateTokenAmount(tokenAddr: targetToken, tokenIn: contractAttr.oraToken, amount: bigAmount!),
//              let tokensOut = estimateRes.tokensOut else {
//            throw NSError(domain: "Failed to estimate token amount", code: -200)
//        }
        guard let tokensOut = estimateObj.tokensOut else {
            throw NSError(domain: "Failed to get tokensOut", code: -200)
        }
        
#warning("滑点逻辑？？？？？")
        let outMin = tokensOut
        
        guard let cAmount = Utils.amountToWei(collateralAmount) else {
            throw NSError(domain: "Failed to convert params", code: -100)
        }
        
        let config = BuyExactInConfig(token: targetToken,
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
        
        // 7. 发送签名后的交易
        let transactionHash = try await wallet.provider.request(
            EthereumRpcRequest(
                method: "eth_sendRawTransaction",
                params: [signedTx]
            )
        )
        
        if let data = transactionHash.data(using: .utf8),
           let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let result = json["result"] as? String {
            print("BuyExactIn sent with hash: \(result)")
            return result
        }
        else {
            throw NSError(domain: "Failed to parse tx", code: -1)
        }
    }
    
    /// 通过 UniswapV3 买入指定数量的 userToken
    /// - Parameters:
    ///   - tokenIn: 用来支付的token
    ///   - tokenOut: 想要获得的token
    ///   - amount: 要买入的 token 数量（字符串格式）
    ///   - bOutput: exactOutputSingle or exactInputSingle
    func swap(tokenIn: String, tokenOut: String, amountOut: Double, bOutput: Bool = true) async throws -> String {
        guard let walletAddress = PrivyManager.shared.privyWalletAddress else {
            throw NSError(domain: "Invalid wallet address", code: -1)
        }
        guard let wallet = PrivyManager.shared.privyUser.embeddedEthereumWallets.first else {
            throw NSError(domain: "No embedded wallet", code: -1)
        }
        await wallet.provider.switchChain(chainId: contractAttr.chainId, rpcUrl: contractAttr.baseRpcUrl)
        
        // 1. 将用户输入的 token 数量转换为 BigUInt
        guard let tokenAmount = Utils.amountToWei(amountOut) else {
            throw NSError(domain: "Invalid token amount", code: -100)
        }
        
        // 2. 估算需要多少ORA来购买指定数量的userToken
        let tokenInNeeded = try await estimateTokenNeeded(tokenIn: tokenIn, tokenOut: tokenOut, amountOut: tokenAmount)
        let divisor = pow(10.0, 18.0)
        let v1 = Double(String(tokenInNeeded))! / divisor
        let v2 = Double(String(tokenAmount))! / divisor
        print("需要 \(v1) 来购买 \(v2)")
        
        let config: ABIEncodable
        if bOutput {
            // 3. 设置滑点保护
            let amountMax = (tokenInNeeded * BigUInt(110)) / BigUInt(100)
            // 4. 构造 exactOutputSingle 参数
            config = BuyUniswapV3OutputSingleConfig(tokenIn: tokenIn,
                                            tokenOut: tokenOut,
                                            fee: BigUInt(contractAttr.poolFee),
                                            recipient: walletAddress,
                                            amountOut: tokenAmount,
                                            amountInMaximum: amountMax,
                                            sqrtPriceLimitX96: 0
            )
        } else {
            // 3. 设置滑点保护
            let amountMin = (tokenInNeeded * BigUInt(90)) / BigUInt(100)
            
            // 4. 构造 exactOutputSingle 参数
            config = BuyUniswapV3InputSingleConfig(tokenIn: tokenIn,
                                                       tokenOut: tokenOut,
                                                       fee: BigUInt(contractAttr.poolFee),
                                                       recipient: walletAddress,
                                                       amountIn: tokenInNeeded,
                                                       amountOutMinimum: amountMin,
                                                       sqrtPriceLimitX96: BigUInt(0))
        }
        
        // 5. 编码交易数据
        let web3 = Web3(rpcURL: contractAttr.baseRpcUrl)
        let contract = try web3.eth.Contract(
            json: SFABIConstants.uniswapV3Swap_JSON.data(using: .utf8)!,
            abiKey: nil,
            address: try EthereumAddress(hex: contractAttr.uniswapV3_RouterAddress, eip55: false)
        )
        let data: EthereumData!
        if bOutput {
            data = contract["exactOutputSingle"]!(config).encodeABI()
        } else {
            data = contract["exactInputSingle"]!(config).encodeABI()
        }
        
        // 6. 构造交易体
        let nonce = try await TokenCreationService.shared.fetchTransactionNonce()
        let nonceValue = nonce.quantity + 1
        print("Buy migrated (approve) nonce: \(nonceValue)")
        let tx = try JSONEncoder().encode([
            "to": contractAttr.uniswapV3_RouterAddress,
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
        // 6. 签名 + 发送
        let signedTx = try await wallet.provider.request(
            EthereumRpcRequest(method: "eth_signTransaction", params: [trimmedTx])
        )
            
        let txHash = try await wallet.provider.request(
            EthereumRpcRequest(method: "eth_sendRawTransaction", params: [signedTx])
        )
        
        if let data = txHash.data(using: .utf8),
           let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let result = json["result"] as? String {
            print("Swap sent with hash: \(result)")
            return result
        }
        else {
            throw NSError(domain: "Failed to parse tx", code: -1)
        }
    }
    
    /// 估算购买指定token所需的tokenIn
    /// - Parameters:
    ///    - tokenIn: 用来支付的token
    ///    - tokenOut: 想要获得的token
    ///    - amountIn: 要买入的数量
    func estimateTokenNeeded(tokenIn: String, tokenOut: String, amountOut: BigUInt) async throws -> BigUInt {
        let web3 = Web3(rpcURL: contractAttr.baseRpcUrl)
        let contract = try web3.eth.Contract(
            json: SFABIConstants.uniswapV3Swap_JSON.data(using: .utf8)!,
            abiKey: nil,
            address: try EthereumAddress(hex: contractAttr.uniswapV3_QuoterV2Address, eip55: false)
        )

        let addr1 = try EthereumAddress(hex: tokenIn, eip55: false)
        let addr2 = try EthereumAddress(hex: tokenOut, eip55: false)

        // 创建参数元组 - amount 参数表示要获得的目标代币数量
        let paramsTuple: SolidityWrappedValue = .tuple(
            .address(addr1),
            .address(addr2),
            .uint(amountOut),
            .uint(BigUInt(contractAttr.poolFee)),
            .uint(BigUInt(0))
        )
        let inputTuple = SolidityTuple(paramsTuple)

        let result = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<BigUInt, Error>) in
            contract["quoteExactOutputSingle"]!(inputTuple).call { response, error in
                if let error = error {
                    print("Quote error: \(error)")
                    continuation.resume(throwing: error)
                } else if let result = response, let amountIn = result["amountIn"] as? BigUInt {
                    continuation.resume(returning: amountIn) // 返回需要支付token的数量
                } else {
                    print("Invalid response: \(String(describing: response))")
                    continuation.resume(throwing: NSError(domain: "Invalid response", code: -1))
                }
            }
        }

        return result
    }
}

// MARK: - sell
extension TokenTradingService {
    func sellExactIn(targetToken: String, tokenAmount: Double, amountCollateralMin: BigUInt) async throws -> String {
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
//        guard let tokensOut = estimateObj.tokensOut else {
//            throw NSError(domain: "Failed to get tokensOut", code: -200)
//        }
        
        let web3 = getWeb3Client()
        let contract = try web3.eth.Contract(json: abiData, abiKey: nil, address: contractAddress)

//        let testToken = "0x64Bd7E4f2E18907BDf9613c1de7e14A81FAcC528"
        // 调用合约估算获得的收入
//        let bigAmount = Utils.amountToWei(tokenAmount)
//        guard let estimateRes = try await self.estimateCollateralAmount(tokenAddr: targetToken, amount: bigAmount!),
//              let tokensOut = estimateRes.collateralOut else {
//            throw NSError(domain: "Failed to estimate token amount", code: -200)
//        }
        guard let cAmount = Utils.amountToWei(tokenAmount) else {
            throw NSError(domain: "Failed to convert params", code: -100)
        }
        
        // 滑点
        let min = amountCollateralMin * 90 / 100
        
        let config = SellExactInConfig(token: targetToken, tokenAmount: cAmount, amountCollateralMin: min)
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
        
        if let data = transactionHash.data(using: .utf8),
           let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let result = json["result"] as? String {
            print("SellExactIn sent with hash: \(result)")
            return result
        }
        else {
            throw NSError(domain: "Failed to parse tx", code: -1)
        }
    }
}

extension TokenTradingService {

    func waitForTransactionConfirmed(chain: TokenChain, txHash: String, maxAttempts: Int = 30, interval: TimeInterval = 2.0) async -> Bool {
        for attempt in 1...maxAttempts {
            print("⏳ 等待第 \(attempt) 次确认... \(txHash)")

            let confirmed = await checkTransactionStatus(chain: chain, txHash: txHash)
            if confirmed {
                print("✅ 交易成功确认")
                return true
            }

            // 如果不是成功，但也不是失败（比如还没打包），继续等待
            try? await Task.sleep(nanoseconds: UInt64(interval * 1_000_000_000))
        }

        print("❌ 等待超时，交易未确认")
        return false
    }

    private func checkTransactionStatus(chain: TokenChain, txHash: String) async -> Bool {
        let url = URL(string: chain.alchemyRPC)!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let rpcPayload: [String: Any] = [
            "jsonrpc": "2.0",
            "method": "eth_getTransactionReceipt",
            "params": [txHash],
            "id": 1
        ]

        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: rpcPayload)

            let (data, _) = try await URLSession.shared.data(for: request)
            guard
                let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                let result = json["result"] as? [String: Any],
                let statusHex = result["status"] as? String
            else {
                print("❌ 交易回执不存在或格式无效")
                return false
            }

            // status 通常为 "0x1" 表示成功，"0x0" 表示失败
            let isSuccess = statusHex == "0x1"
            print("✅ 交易状态：\(isSuccess ? "成功" : "失败")")
            return isSuccess

        } catch {
            print("❌ 请求失败: \(error)")
            return false
        }
    }
}
