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
    
    private func getUniswapV3ContractAddress() -> EthereumAddress? {
        guard let contractAddress = try? EthereumAddress(hex: contractAttr.smartFunSwapAddress, eip55: false) else {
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
    
    /// Estimate ORA amount needed for UniswapV3 swap
    func estimateUniswapV3OraAmount(tokenAddr: String, tokenAmount: BigUInt) async throws -> UniswapV3QuoteResponse? {
        guard let contractAddress = getUniswapV3ContractAddress() else {
            throw NSError(domain: "Invalid UniswapV3 contract address", code: -1)
        }
        guard let abiData = SFABIConstants.uniswapV3Swap_JSON.data(using: .utf8) else {
            throw NSError(domain: "Invalid ABI JSON", code: -10)
        }
        
        // 使用 0.3% 的费率（3000）
        let fee: UInt32 = 10000
        // sqrtPriceLimitX96 = 0 表示没有价格限制
        let sqrtPriceLimitX96 = BigUInt(0)
        
        let args = UniswapV3QuoteConfig(
            tokenIn: contractAttr.oraToken,
            tokenOut: tokenAddr,
            fee: fee,
            amountIn: tokenAmount,
            sqrtPriceLimitX96: sqrtPriceLimitX96
        )
        
        let web3 = getWeb3Client()
        do {
            let contract = try web3.eth.Contract(json: abiData, abiKey: nil, address: contractAddress)
            return try await withCheckedThrowingContinuation { continuation in
                contract["quoteExactInputSingle"]!(args).call { (result, error) in
                    if let error = error {
                        continuation.resume(throwing: error)
                    } else if let result = result {
                        let obj = UniswapV3QuoteResponse(from: result)
                        continuation.resume(returning: obj)
                    } else {
                        continuation.resume(throwing: NSError(domain: "No data returned", code: -2))
                    }
                }
            }
        } catch {
            throw error
        }
    }
    
    /// Estimate how many userTokens can be bought with given ORA amount
    func estimateUniswapV3TokenAmount(tokenAddr: String, oraAmount: BigUInt) async throws -> UniswapV3QuoteResponse? {
        guard let contractAddress = getUniswapV3ContractAddress() else {
            throw NSError(domain: "Invalid UniswapV3 contract address", code: -1)
        }
        guard let abiData = SFABIConstants.uniswapV3Swap_JSON.data(using: .utf8) else {
            throw NSError(domain: "Invalid ABI JSON", code: -10)
        }
        
        // 使用 1% 的费率（10000）
        let fee: UInt32 = 10000
        // sqrtPriceLimitX96 = 0 表示没有价格限制
        let sqrtPriceLimitX96 = BigUInt(0)
        
        let args = UniswapV3QuoteConfig(
            tokenIn: contractAttr.oraToken,
            tokenOut: tokenAddr,
            fee: fee,
            amountIn: oraAmount,
            sqrtPriceLimitX96: sqrtPriceLimitX96
        )
        
        let web3 = getWeb3Client()
        do {
            let contract = try web3.eth.Contract(json: abiData, abiKey: nil, address: contractAddress)
            return try await withCheckedThrowingContinuation { continuation in
                contract["quoteExactInputSingle"]!(args).call { (result, error) in
                    if let error = error {
                        continuation.resume(throwing: error)
                    } else if let result = result {
                        let obj = UniswapV3QuoteResponse(from: result)
                        continuation.resume(returning: obj)
                    } else {
                        continuation.resume(throwing: NSError(domain: "No data returned", code: -2))
                    }
                }
            }
        } catch {
            throw error
        }
    }
    
    /// Estimate how much ORA is needed to buy given amount of userToken
    func estimateUniswapV3OraAmountForToken(tokenAddr: String, tokenAmount: BigUInt) async throws -> UniswapV3QuoteOutputResponse? {
        guard let contractAddress = getUniswapV3ContractAddress() else {
            throw NSError(domain: "Invalid UniswapV3 contract address", code: -1)
        }
        guard let abiData = SFABIConstants.uniswapV3Swap_JSON.data(using: .utf8) else {
            throw NSError(domain: "Invalid ABI JSON", code: -10)
        }
        
        // 使用 1% 的费率（10000）
        let fee: UInt32 = 10000
        // sqrtPriceLimitX96 = 0 表示没有价格限制
        let sqrtPriceLimitX96 = BigUInt(0)
        
        let args = UniswapV3QuoteOutputConfig(
            tokenIn: contractAttr.oraToken,
            tokenOut: tokenAddr,
            fee: fee,
            amountOut: tokenAmount,
            sqrtPriceLimitX96: sqrtPriceLimitX96
        )
        
        let web3 = getWeb3Client()
        do {
            let contract = try web3.eth.Contract(json: abiData, abiKey: nil, address: contractAddress)
            return try await withCheckedThrowingContinuation { continuation in
                contract["quoteExactOutputSingle"]!(args).call { (result, error) in
                    if let error = error {
                        continuation.resume(throwing: error)
                    } else if let result = result {
                        let obj = UniswapV3QuoteOutputResponse(from: result)
                        continuation.resume(returning: obj)
                    } else {
                        continuation.resume(throwing: NSError(domain: "No data returned", code: -2))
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
    
    /// 通过 UniswapV3 买入指定数量的 userToken
    /// - Parameters:
    ///   - tokenAddr: 要买入的 userToken 地址
    ///   - amount: 要买入的 userToken 数量（字符串格式）
    func buyUniswapV3(tokenAddr: String, amount: String) async throws {
        guard let walletAddress = PrivyManager.shared.privyWalletAddress else {
            throw NSError(domain: "Invalid wallet address", code: -1)
        }
        guard let wallet = PrivyManager.shared.privyUser.embeddedEthereumWallets.first else {
            throw NSError(domain: "No embedded wallet", code: -1)
        }
        await wallet.provider.switchChain(chainId: contractAttr.chainId, rpcUrl: contractAttr.baseRpcUrl)
        
        // 1. 将用户输入的 token 数量转换为 BigUInt
        guard let tokenAmount = Utils.amountToWei(Double(amount) ?? 0) else {
            throw NSError(domain: "Invalid token amount", code: -100)
        }
        
        let quoteResponse = try await getUserTokenAmountOut(userTokenAddress: tokenAddr, amountIn: tokenAmount)
        print(quoteResponse)
        print()
        
//        // 2. 直接通过 UniswapV3 查询需要多少 ORA 来购买指定数量的 userToken
//        guard let quoteResponse = try await estimateUniswapV3OraAmountForToken(tokenAddr: tokenAddr, tokenAmount: tokenAmount) else {
//            throw NSError(domain: "Failed to estimate ORA amount", code: -200)
//        }
//        
//        let oraAmountNeeded = quoteResponse.amountIn
//        print("需要 \(oraAmountNeeded) ORA 来购买 \(tokenAmount) 个 userToken")
//        
//        // 3. 设置滑点保护（这里设置为 1% 的滑点）
//        let slippageTolerance = BigUInt(101) // 101% = 1% 滑点
//        let amountInMaximum = (oraAmountNeeded * slippageTolerance) / BigUInt(100)
//        
//        // 4. 设置交易截止时间（当前时间 + 20 分钟）
//        let deadline = BigUInt(Date().timeIntervalSince1970) + BigUInt(1200) // 20 分钟
//        
//        // 5. 准备 UniswapV3 交换参数
//        guard let contractAddress = getUniswapV3ContractAddress() else {
//            throw NSError(domain: "Invalid UniswapV3 contract address", code: -1)
//        }
//        guard let abiData = SFABIConstants.uniswapV3Swap_JSON.data(using: .utf8) else {
//            throw NSError(domain: "Invalid ABI JSON", code: -10)
//        }
//        
//        let web3 = getWeb3Client()
//        let contract = try web3.eth.Contract(json: abiData, abiKey: nil, address: contractAddress)
//        
//        // 使用 1% 的费率（10000）
//        let fee: UInt32 = 10000
//        // sqrtPriceLimitX96 = 0 表示没有价格限制
//        let sqrtPriceLimitX96 = BigUInt(0)
//        
//        let swapConfig = UniswapV3SwapOutputConfig(
//            tokenIn: contractAttr.oraToken,
//            tokenOut: tokenAddr,
//            fee: fee,
//            recipient: walletAddress,
//            deadline: deadline,
//            amountOut: tokenAmount,
//            amountInMaximum: amountInMaximum,
//            sqrtPriceLimitX96: sqrtPriceLimitX96
//        )
//        
//        let data = contract["exactOutputSingle"]!(swapConfig).encodeABI()
//        
//        // 6. 构造交易参数
//        let nonce = try await TokenCreationService.shared.fetchTransactionNonce()
//        let nonceValue = nonce.quantity + 1
//        print("UniswapV3 swap nonce: \(nonceValue)")
//        
//        let tx = try JSONEncoder().encode([
//            "to": contractAttr.uniswapV3Swap,
//            "value": "0x0",
//            "chainId": contractAttr.chainIdHex,
//            "from": walletAddress,
//            "data": data?.hex() ?? "",
//            "nonce": "0x" + String(nonceValue, radix: 16),
//            "gas": "0x" + String(BigUInt(500000), radix: 16),
//            "maxFeePerGas": "0x" + String(BigUInt(3 * 1e9), radix: 16),
//            "maxPriorityFeePerGas": "0x" + String(BigUInt(1.5 * 1e9), radix: 16),
//            "type": "0x2"
//        ])
//        
//        guard let txString = String(data: tx, encoding: .utf8) else {
//            throw NSError(domain: "Failed to encode transaction", code: -1)
//        }
//        let trimmedTx = txString.replacingOccurrences(of: "0000000000000000000000000000000000000000000000000000000000000020", with: "")
//        
//        // 7. Privy 签名交易
//        let signedTx = try await wallet.provider.request(
//            EthereumRpcRequest(
//                method: "eth_signTransaction",
//                params: [trimmedTx]
//            )
//        )
//        
//        // 8. 发送签名后的交易
//        let transactionHash = try await wallet.provider.request(
//            EthereumRpcRequest(
//                method: "eth_sendRawTransaction",
//                params: [signedTx]
//            )
//        )
//        print("UniswapV3 swap sent with hash: \(transactionHash)")
    }
    
    func getUserTokenAmountOut(userTokenAddress: String, amountIn: BigUInt ) async throws -> BigUInt {
        let web3 = Web3(rpcURL: contractAttr.baseRpcUrl)
        
        let abi = """
        [
          {
            "inputs": [
              {
                "internalType": "address",
                "name": "tokenIn",
                "type": "address"
              },
              {
                "internalType": "address",
                "name": "tokenOut",
                "type": "address"
              },
              {
                "internalType": "uint24",
                "name": "fee",
                "type": "uint24"
              },
              {
                "internalType": "uint256",
                "name": "amountIn",
                "type": "uint256"
              },
              {
                "internalType": "uint160",
                "name": "sqrtPriceLimitX96",
                "type": "uint160"
              }
            ],
            "name": "quoteExactInputSingle",
            "outputs": [
              {
                "internalType": "uint256",
                "name": "amountOut",
                "type": "uint256"
              }
            ],
            "stateMutability": "view",
            "type": "function"
          }
        ]
        """
        
        let contract = try web3.eth.Contract(json: abi.data(using: .utf8)!, abiKey: nil, address: try EthereumAddress(hex: contractAttr.uniswapV3_QuoterV2Address, eip55: false))
        let result = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<BigUInt, Error>) in
            contract["quoteExactInputSingle"]!(
                contractAttr.oraToken,
                userTokenAddress,
                10000,
                amountIn,
                0 // sqrtPriceLimitX96 = 0 means no price limit
            ).call { response, error in
                if let error = error {
                    continuation.resume(throwing: error)
                } else if let result = response, let out = result["amountOut"] as? BigUInt {
                    continuation.resume(returning: out)
                } else {
                    continuation.resume(throwing: NSError(domain: "Invalid output", code: -1))
                }
            }
        }
        
        return result
    }
    
    func checkPoolExists(tokenA: String, tokenB: String, fee: UInt32) async throws -> String? {
        let web3 = Web3(rpcURL: contractAttr.baseRpcUrl)
        
        let abi = """
        [
          {
            "inputs": [
              { "internalType": "address", "name": "tokenA", "type": "address" },
              { "internalType": "address", "name": "tokenB", "type": "address" },
              { "internalType": "uint24", "name": "fee", "type": "uint24" }
            ],
            "name": "getPool",
            "outputs": [
              { "internalType": "address", "name": "pool", "type": "address" }
            ],
            "stateMutability": "view",
            "type": "function"
          }
        ]
        """
        
        let contract = try web3.eth.Contract(
            json: abi.data(using: .utf8)!,
            abiKey: nil,
            address: try EthereumAddress(hex: contractAttr.uniswapV3_FactoryAddress, eip55: false)
        )

        return try await withCheckedThrowingContinuation { continuation in
            contract["getPool"]!(
                contractAttr.oraToken,
                tokenB,
                fee
            ).call { result, error in
                if let error = error {
                    continuation.resume(throwing: error)
                } else if let result = result, let poolAddress = result["pool"] as? EthereumAddress {
                    continuation.resume(returning: poolAddress.hex(eip55: true))
                } else {
                    continuation.resume(returning: nil) // pool 不存在
                }
            }
        }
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
