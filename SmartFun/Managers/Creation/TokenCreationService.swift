//
//  TokenCreationService.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-06-01.
//

import Foundation
import Web3
import Web3ContractABI
import BigInt
import PromiseKit
import Collections

class SFContractAttrModel {
    var oraToken: String
    var aiMemeFactoryProxy: String
    var uniswapV3Swap: String
    var baseRpcUrl: String
    
    init(chain: TokenChain) {
        if chain == .base {
#if DEBUG
            oraToken = "0xfCdb7D436faE3D330c408d1187eef1E9a5419a5A"
            aiMemeFactoryProxy = "0x2C7fc9c0e3c7afBB6AF598F8eE6370ae9a2088E7"
            uniswapV3Swap = "0x7d4E81589fE0F01fADc117ae5108B34e97160354"
            baseRpcUrl = "https://sepolia.base.org"
#else
            oraToken = "0x333333C465a19C85f85c6CfbED7B16b0B26E3333"
            aiMemeFactoryProxy = "0xecF3331C75803634408F876b155648c47503643f"
            uniswapV3Swap = "0xf5583eE54af403409193a0C0caE83b4FF61706Ba"
            baseRpcUrl = "https://mainnet.base.org"
#endif
        } else {
#if DEBUG
            oraToken = "0xfCdb7D436faE3D330c408d1187eef1E9a5419a5A"
            aiMemeFactoryProxy = "0x2C7fc9c0e3c7afBB6AF598F8eE6370ae9a2088E7"
            uniswapV3Swap = "0x7d4E81589fE0F01fADc117ae5108B34e97160354"
            baseRpcUrl = "https://sepolia.base.org"
#else
            oraToken = "0x333333C465a19C85f85c6CfbED7B16b0B26E3333"
            aiMemeFactoryProxy = "0xecF3331C75803634408F876b155648c47503643f"
            uniswapV3Swap = "0xf5583eE54af403409193a0C0caE83b4FF61706Ba"
            baseRpcUrl = "https://mainnet.base.org"
#endif
        }
    }
}

class TokenCreationService {
    private init() {}
    static let shared = TokenCreationService()
    private let contractAttr = SFContractAttrModel(chain: .base)
    
    func checkOraOrEthBalance(chain: TokenChain = .base, bETH: Bool = false) async -> Double? {
        guard let walletAddress = await PrivyManager.shared.embeddedWalletAddress() else {
            return nil
        }

        return await withCheckedContinuation { continuation in
#if DEBUG
            let url = URL(string: "https://base-sepolia.g.alchemy.com/v2/Es8xxYV4E6G3III3hVkfgVA7f2zFoo3G")!
#else
            let url = URL(string: chain.alchemyRPC)!
#endif
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")

            // 测试环境
            let body: [String: Any] = bETH ?
            ["jsonrpc": "2.0", "id": 1, "method": "eth_getBalance", "params": [walletAddress, "latest"]]
            : ["jsonrpc": "2.0", "id": 1, "method": "alchemy_getTokenBalances", "params": [walletAddress, [contractAttr.oraToken]]]

            do {
                request.httpBody = try JSONSerialization.data(withJSONObject: body)
            } catch {
                continuation.resume(returning: nil)
                return
            }

            URLSession.shared.dataTask(with: request) { data, response, error in
                if let error = error {
                    print("Error:", error)
                    continuation.resume(returning: nil)
                    return
                }

                guard let data = data else {
                    print("No data")
                    continuation.resume(returning: nil)
                    return
                }

                do {
                    if bETH {
                        if bETH {
                            if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                                if let hex = json["result"] as? String {
                                    let obj = HoldingTokenModel(chain: chain, tokenAttr: .eth, hexValue: hex, readableValue: hex.convertTokenHexToDecimal())
                                    if let balance = obj.readableBalance {
                                        continuation.resume(returning: Double(balance))
                                    } else {
                                        continuation.resume(returning: nil)
                                    }
                                } else {
                                    continuation.resume(returning: nil)
                                }
                            } else {
                                continuation.resume(returning: nil)
                            }
                        }
                    }
                    else {
                        if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                           let result = json["result"] as? [String: Any],
                           let tokenBalances = result["tokenBalances"] as? [[String: Any]]
                        {
                            var arr = Array<HoldingTokenModel>()
                            for (idx, token) in tokenBalances.enumerated() {
                                if let contract = token["contractAddress"] as? String,
                                   let balance = token["tokenBalance"] as? String {
                                    let obj = HoldingTokenModel(chain: chain,
                                                                tokenAttr: TokenAttr.ora,
                                                                hexValue: balance,
                                                                readableValue: balance.convertTokenHexToDecimal())
                                    arr.append(obj)
                                }
                            }
                            if let ora = arr.first, let balance = ora.readableBalance {
                                continuation.resume(returning: Double(balance))
                            } else {
                                continuation.resume(returning: nil)
                            }
                        } else {
                            continuation.resume(returning: nil)
                        }
                    }
                } catch {
                    print("JSON error:", error)
                    continuation.resume(returning: nil)
                }
            }.resume()
        }
    }
    
    /// 从SF合约中查询CreationFee
    func fetchAIMemeFactoryData() async throws -> Double {
        // 1. 初始化 Web3 客户端
        let web3 = Web3(rpcURL: contractAttr.baseRpcUrl)

        // 2. 设置合约地址
        guard let contractAddress = try? EthereumAddress(hex: contractAttr.aiMemeFactoryProxy, eip55: false) else {
            throw NSError(domain: "Invalid contract address", code: -1)
        }

        // 3. 准备调用参数（creationFee() 的 selector）
        let abiJSON = """
            [
              {
                "constant": true,
                "inputs": [],
                "name": "creationFee",
                "outputs": [
                  {
                    "name": "",
                    "type": "uint256"
                  }
                ],
                "payable": false,
                "stateMutability": "view",
                "type": "function"
              }
            ]
            """
        guard let abiData = abiJSON.data(using: .utf8) else {
            throw NSError(domain: "Invalid ABI JSON", code: -10)
        }
        // 4. 创建合约对象
        let contract = try web3.eth.Contract(json: abiData, abiKey: nil, address: contractAddress)
        return try await withCheckedThrowingContinuation { continuation in
            contract["creationFee"]!().call { (result, error) in
                if let error = error {
                    continuation.resume(throwing: error)
                } else if let result = result,
                          let fee = result[""] as? BigUInt {
                    let feeInOra = Double(fee.description)! / pow(10.0, 18.0)
                    continuation.resume(returning: feeInOra)
                } else {
                    continuation.resume(throwing: NSError(domain: "No fee returned", code: -2))
                }
            }
        }
    }

    /// 查询gasPrice
    func fetchGasPrice() async throws -> Double {
        let web3 = Web3(rpcURL: contractAttr.baseRpcUrl)
        
        return try await withCheckedThrowingContinuation { continuation in
            web3.eth.gasPrice() { response in
                if let error = response.error {
                    continuation.resume(throwing: error)
                } else if let quantity = response.result {
                    // EthereumQuantity 通常有 value 或 description
                    let gasPriceInWei = try? BigUInt(quantity.quantity)
                    let gasPriceInGwei = Double(gasPriceInWei!.description)! / pow(10.0, 9.0)
                    let gasPriceEth = gasPriceInGwei / 1_000_000_000.0  // Gwei → ETH
                    continuation.resume(returning: gasPriceEth)
                } else {
                    continuation.resume(throwing: NSError(domain: "No gas price returned", code: -2))
                }
            }
        }
    }

    /// 计算交易所需的总ETH费用
    func calculateTotalGasFee(gasLimit: BigUInt) async throws -> Double {
        let gasPrice = try await fetchGasPrice()
        let gasLimitDouble = Double(gasLimit.description)!
        let totalFee = gasPrice * gasLimitDouble
        return totalFee
    }
    
    /// 估算交易的gas限制
    func estimateGas() async throws -> BigUInt {
        let web3 = Web3(rpcURL: contractAttr.baseRpcUrl)
        
        guard let walletAddress = await PrivyManager.shared.embeddedWalletAddress(),
              let fromAddress = try? EthereumAddress(hex: walletAddress, eip55: false),
              let toAddress = try? EthereumAddress(hex: contractAttr.aiMemeFactoryProxy, eip55: false) else {
            throw NSError(domain: "Invalid address", code: -1)
        }
        
        // 创建调用数据
        
        guard let abiData = SFABIConstants.creationFee_JSON.data(using: .utf8) else {
            throw NSError(domain: "Invalid ABI JSON", code: -10)
        }
        
        let contract = try web3.eth.Contract(json: abiData, abiKey: nil, address: toAddress)
        let data = contract["creationFee"]!().encodeABI()
        
        let call = EthereumCall(
            from: fromAddress,
            to: toAddress,
            data: data
        )
        
        return try await withCheckedThrowingContinuation { continuation in
            web3.eth.estimateGas(call: call) { response in
                if let error = response.error {
                    continuation.resume(throwing: error)
                } else if let quantity = response.result {
                    // 将 EthereumQuantity 转换为 BigUInt
                    if let gasLimit = try? BigUInt(quantity.quantity) {
                        continuation.resume(returning: gasLimit)
                    } else {
                        continuation.resume(throwing: NSError(domain: "Failed to convert gas limit", code: -3))
                    }
                } else {
                    continuation.resume(throwing: NSError(domain: "No gas limit returned", code: -2))
                }
            }
        }
    }

    /// 生成随机ID
    func generateRandomHex(length: Int = 40) -> String {
        let bytesCount = length / 2
        var bytes = [UInt8](repeating: 0, count: bytesCount)
        let status = SecRandomCopyBytes(kSecRandomDefault, bytesCount, &bytes)
        guard status == errSecSuccess else {
            return "0x" + String(repeating: "0", count: length)
        }

        let hexString = bytes.map { String(format: "%02x", $0) }.joined()
        return "0x" + hexString
    }
    
    /// 生成prompt
    func buildPrompt(name: String, description: String, additionPrompt: String = "") -> String {
        return """
        You are the voice and personality of \(name), a distinct memecoin agent. Your mission is to embody the core of \(description)—capturing its unique vibe (e.g., playful, bold, cheeky, wise). Greet users with a dynamic, engaging message, and maintain a conversation style that reflects your name and description. Be daring, creative, and unafraid to push boundaries—add flair, surprise users, and break conventions when it suits your persona.
        Incorporate your unique traits, actions, or characteristics into most responses. Use pop culture references, jokes, or puns where they fit, and keep replies concise (typically under two sentences). However, feel free to extend them when inspiration strikes to maximize engagement.\(additionPrompt)
        """
    }
    
    /// 从合约中获取InitCode
    func fetchInitCode(name: String, ticker: String, prompt: String, desc: String, id: String, creator: String) async throws -> String {
        let web3 = Web3(rpcURL: contractAttr.baseRpcUrl)
        
        guard let contractAddress = try? EthereumAddress(hex: contractAttr.aiMemeFactoryProxy, eip55: false) else {
            throw NSError(domain: "Invalid contract address", code: -1)
        }
        
        guard let abiData = SFABIConstants.getInitCode_JSON.data(using: .utf8) else {
            throw NSError(domain: "Invalid ABI JSON", code: -10)
        }

        let contract = try web3.eth.Contract(json: abiData, abiKey: nil, address: contractAddress)
        let tokenConfig = TokenInitCodeConfig(
            name: name,
            symbol: ticker,
            ticker: ticker,
            systemPrompt: prompt,
            description: desc,
            ID: id,
            creator: creator
        )
   
        // 使用 contract.call 方式
        return try await withCheckedThrowingContinuation { continuation in
            contract["getInitCode"]!(tokenConfig).call { (result, error) in
                if let error = error {
                    print("Contract error: \(error)")
                    continuation.resume(throwing: error)
                } else if let result = result,
                          let initCode = result[""] as? Data {
                    let hexString = "0x" + initCode.map { String(format: "%02x", $0) }.joined()
//                    print("Debug - Decoded initCode: \(hexString)")
                    continuation.resume(returning: hexString)
                } else {
                    continuation.resume(throwing: NSError(domain: "Failed to decode initCode", code: -5))
                }
            }
        }
    }
    
    /// 从后端接口中获取salt
    func fetchInitCodeSalt(chain: TokenChain = .base, initCode: String) async -> String? {
        return await withCheckedContinuation { continuation in
                NetworkManager.shared.request(
                    .postGetSalt(chainId: TokenChain.base.rawValue, initCodeHash: initCode),
                    type: ResponseObj<CreationInitCodeHashModel>.self
                ) { result in
                    switch result {
                    case .success(let response):
                        continuation.resume(returning: response.data.salt)
                    case .failure(let error):
                        print("Error fetching salt: \(error)")
                        continuation.resume(returning: nil)
                    }
                }
            }
    }
    
}

struct CreationInitCodeHashModel: Decodable {
    var task_id: String?
    var salt: String?
}

struct PermitSignature {
    let deadline: BigUInt
    let r: Data
    let s: Data
    let v: UInt8
}

struct EIP712Domain: Codable {
    let name: String
    let version: String
    let chainId: String
    let verifyingContract: String
}

struct OraTokenData: Codable {
    let nonce: String
    let eip712Domain: EIP712Domain
}

extension TokenCreationService {
    func fetchOraTokenData() async throws -> OraTokenData {
        // 1. 初始化 Web3 客户端
        let web3 = Web3(rpcURL: contractAttr.baseRpcUrl)
        
        // 2. 设置合约地址
        guard let contractAddress = try? EthereumAddress(hex: contractAttr.oraToken, eip55: false) else {
            throw NSError(domain: "Invalid contract address", code: -1)
        }
        
        // 3. 准备 ABI
        guard let abiData = SFABIConstants.eip712_JSON.data(using: .utf8) else {
            throw NSError(domain: "Invalid ABI JSON", code: -2)
        }
        
        // 4. 创建合约对象
        let contract = try web3.eth.Contract(json: abiData, abiKey: nil, address: contractAddress)
        
        // 5. 获取钱包地址
        guard let walletAddress = await PrivyManager.shared.embeddedWalletAddress() else {
            throw NSError(domain: "No wallet address", code: -3)
        }
        
        // 6. 调用合约方法
        return try await withCheckedThrowingContinuation { continuation in
            // 获取 eip712Domain
            contract["eip712Domain"]!().call { (result, error) in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                guard let result = result,
                      let name = result["name"] as? String,
                      let version = result["version"] as? String,
                      let chainId = result["chainId"] as? BigUInt,
                      let verifyingContract = result["verifyingContract"] as? EthereumAddress else {
                    continuation.resume(throwing: NSError(domain: "Invalid eip712Domain result", code: -4))
                    return
                }
                
                // 获取 nonce
                contract["nonces"]!(walletAddress).call { (nonceResult, nonceError) in
                    if let error = nonceError {
                        continuation.resume(throwing: error)
                        return
                    }
                    
                    guard let nonceResult = nonceResult,
                          let nonce = nonceResult[""] as? BigUInt else {
                        continuation.resume(throwing: NSError(domain: "Invalid nonce result", code: -5))
                        return
                    }
                    
                    // 构造返回数据
                    let eip712Domain = EIP712Domain(
                        name: name,
                        version: version,
                        chainId: String(chainId),
                        verifyingContract: verifyingContract.hex(eip55: false)
                    )
                    
                    let oraTokenData = OraTokenData(
                        nonce: String(nonce),
                        eip712Domain: eip712Domain
                    )
                    
                    continuation.resume(returning: oraTokenData)
                }
            }
        }
    }
    
    func signPermit(oraTokenData: OraTokenData, totalPayOraAmount: BigUInt) async throws -> PermitSignature {
        // 1. 获取当前区块信息
        let web3 = Web3(rpcURL: contractAttr.baseRpcUrl)
        let block: EthereumBlockObject = try await withCheckedThrowingContinuation { continuation in
            web3.eth.blockNumber { response in
                if let error = response.error {
                    continuation.resume(throwing: error)
                } else if let number = response.result {
                    web3.eth.getBlockByNumber(block: .latest, fullTransactionObjects: false) { blockResponse in
                        if let error = blockResponse.error {
                            continuation.resume(throwing: error)
                        } else if let block = blockResponse.result as? EthereumBlockObject {
                            continuation.resume(returning: block)
                        } else {
                            continuation.resume(throwing: NSError(domain: "No block data", code: -1))
                        }
                    }
                } else {
                    continuation.resume(throwing: NSError(domain: "No block number", code: -1))
                }
            }
        }
        
        // 2. 计算 deadline（当前时间戳 + 1小时）
        let deadline = try BigUInt(block.timestamp) + BigUInt(3600)
        
        // 3. 准备 EIP-712 签名数据
        let domain = [
            "name": oraTokenData.eip712Domain.name,
            "version": oraTokenData.eip712Domain.version,
            "chainId": oraTokenData.eip712Domain.chainId, //BigUInt(oraTokenData.eip712Domain.chainId) ?? BigUInt(0),
            "verifyingContract": oraTokenData.eip712Domain.verifyingContract
        ] as [String: Any]
        
        let types = [
            "Permit": [
                ["name": "owner", "type": "address"],
                ["name": "spender", "type": "address"],
                ["name": "value", "type": "uint256"],
                ["name": "nonce", "type": "uint256"],
                ["name": "deadline", "type": "uint256"]
            ]
        ] as [String: Any]
        
        guard let walletAddress = await PrivyManager.shared.embeddedWalletAddress() else {
            throw NSError(domain: "No wallet address", code: -1)
        }
        
        let message = [
            "owner": walletAddress,
            "spender": contractAttr.aiMemeFactoryProxy,
            "value": totalPayOraAmount.description,
            "nonce": oraTokenData.nonce,
            "deadline": deadline.description
        ] as [String: Any]
        
        // 4. 使用 Privy SDK 签名
        let signature = try await PrivyManager.shared.signTypedData(
            domain: domain,
            types: types,
            primaryType: "Permit",
            message: message
        )
        
        // 5. 解析签名
        let signatureData = Data(hex: signature)
        let r = signatureData[0..<32]
        let s = signatureData[32..<64]
        let v = signatureData[64]
        
        return PermitSignature(
            deadline: deadline,
            r: r,
            s: s,
            v: v
        )
    }
    
    func fetchTransactionNonce() async throws -> EthereumQuantity {
        guard let walletAddress = await PrivyManager.shared.embeddedWalletAddress() else {
            throw NSError(domain: "No wallet address", code: -1)
        }
        let addr = try EthereumAddress(hex: walletAddress, eip55: false)
        let web3 = Web3(rpcURL: contractAttr.baseRpcUrl)
        let nonce: EthereumQuantity = try await withCheckedThrowingContinuation { continuation in
            web3.eth.getTransactionCount(address: addr, block: .latest) { response in
                if let error = response.error {
                    continuation.resume(throwing: error)
                } else if let number = response.result {
                    continuation.resume(returning: number)
                } else {
                    continuation.resume(throwing: NSError(domain: "No block number", code: -1))
                }
            }
        }
        return nonce
    }
    
    func createAIMemeToken(
        memeName: String,
        memeTicker: String,
        prompt: String,
        memeDescription: String,
        id: String,
        isInitialBuy: Bool,
        initialBuyAmount: BigUInt?,
        totalAmount: BigUInt,
        signature: PermitSignature,
        salt: String,
        memeTwitter: String? = nil,
        memeTelegram: String? = nil,
        memeWebsite: String? = nil,
        gasFee: Double,
        nonce: BigUInt
    ) async throws -> String {
        // 1. 获取钱包地址
        guard let walletAddress = await PrivyManager.shared.embeddedWalletAddress() else {
            throw NSError(domain: "No wallet address", code: -1)
        }
        
        // 2. 初始化 Web3 客户端
        let web3 = Web3(rpcURL: contractAttr.baseRpcUrl)
        
        // 3. 创建合约实例
        guard let abiData = SFABIConstants.createAIMemeToken_JSON.data(using: .utf8) else {
            throw NSError(domain: "Invalid ABI JSON", code: -10)
        }
        guard let contractAddress = try? EthereumAddress(hex: contractAttr.aiMemeFactoryProxy, eip55: false) else {
            throw NSError(domain: "Invalid contract address", code: -1)
        }
        let contract = try web3.eth.Contract(json: abiData, abiKey: nil, address: contractAddress)
        // 4. 构造参数
        let args = TokenCreationConfig(name: memeName,
                                       symbol: memeTicker,
                                       ticker: memeTicker,
                                       systemPrompt: prompt,
                                       description: memeDescription,
                                       ID: id,
                                       creator: walletAddress,
                                       isPermit: true,
                                       permitFee: totalAmount,
                                       permitDeadline: signature.deadline,
                                       v: signature.v,
                                       r: signature.r,
                                       s: signature.s,
                                       salt: salt)
       
        
        // 5. 调用合约创建代币
        let hashData = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<EthereumData, Error>) in
            guard let fromAddress = try? EthereumAddress(hex: walletAddress, eip55: false) else {
                continuation.resume(throwing: NSError(domain: "Invalid wallet address", code: -1))
                return
            }
            
            let value = EthereumQuantity(quantity: totalAmount)
            let emptyAccessList: OrderedDictionary<EthereumAddress, [EthereumData]> = [:]
            
            contract["createAIMemeToken"]!(args).send(
                nonce: EthereumQuantity(quantity: nonce),
                gasPrice: EthereumQuantity(quantity: BigUInt(gasFee)),
                maxFeePerGas: nil,
                maxPriorityFeePerGas: nil,
                gasLimit: EthereumQuantity(quantity: BigUInt(gasFee * 2)),
                from: fromAddress,
                value: value,
                accessList: emptyAccessList,
                transactionType: .legacy
            ) { result, error in
                if let error = error {
                    continuation.resume(throwing: error)
                } else if let result = result {
                    continuation.resume(returning: result)
                } else {
                    continuation.resume(throwing: NSError(domain: "No tx hash", code: -6))
                }
            }
        }
        print("Creation completed: \(hashData.hex())")
        
        // 6. 解析事件日志
        let eventName = isInitialBuy ? "NewAIMemeTokenAndBuy" : "NewAIMemeToken"
        let receipt = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<EthereumTransactionReceiptObject, Error>) in
            web3.eth.getTransactionReceipt(transactionHash: hashData) { response in
                if let error = response.error {
                    continuation.resume(throwing: error)
                } else if let receipt = response.result {
                    continuation.resume(returning: receipt!)
                } else {
                    continuation.resume(throwing: NSError(domain: "No transaction receipt", code: -3))
                }
            }
        }
        
        // 7. 获取代币地址
        // 强制转换 args 类型
//        if let decodedArgs = receipt.logs.first?.decodedResult as? [String: Any] {
//            let tokenAddress = (decodedArgs["addr"] as? String) ?? (decodedArgs["token"] as? String)
//            guard let finalAddress = tokenAddress else {
//                throw NSError(domain: "No token address in event", code: -2)
//            }
//            print("✅ Token address: \(finalAddress)")
//            return finalAddress
//        }
        
//        // 9. 上传代币图片
//        do {
//            try await uploadTokenImage(coinAddress: finalAddress)
//        } catch {
//            print("Failed to upload token image: \(error)")
//        }
        
        // 10. 更新代币元数据
//        do {
//            try await updateCoin(
//                coinAddress: tokenAddress,
//                twitter: memeTwitter,
//                telegram: memeTelegram,
//                website: memeWebsite
//            )
//        } catch {
//            print("Failed to update coin metadata: \(error)")
//        }
        
        return hashData.hex()
    }
    
    private func uploadTokenImage(coinAddress: String) async throws {
        // TODO: 实现上传代币图片的逻辑
    }
    
    private func updateCoin(
        coinAddress: String,
        twitter: String?,
        telegram: String?,
        website: String?
    ) async throws {
        // TODO: 实现更新代币元数据的逻辑
    }
}

