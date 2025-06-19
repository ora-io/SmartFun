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
import PrivySDK

class SFContractAttrModel {
    var oraToken: String
    var aiMemeFactoryProxy: String
    var uniswapV3Swap: String
    var baseRpcUrl: String
    
    init(chain: TokenChain) {
        if chain == .base {
#if DEBUG
            oraToken = "0xfCdb7D436faE3D330c408d1187eef1E9a5419a5A"
            baseRpcUrl = "https://base-sepolia-rpc.publicnode.com/"
            // v1
//            aiMemeFactoryProxy = "0x2C7fc9c0e3c7afBB6AF598F8eE6370ae9a2088E7"
//            uniswapV3Swap = "0x7d4E81589fE0F01fADc117ae5108B34e97160354"
            // v2
            aiMemeFactoryProxy = "0x5ba95822E67204129Fa2D4f86977CB362d1f70f0"
            uniswapV3Swap = "0xE3E5C04B4A6d558713f49db96690FD1c369e694F"
            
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
        // creation fee返回的永远是ORA的数量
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
    
    /// 估算交易的gas限制 == premit fee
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
            to: fromAddress,
//            data: data
            value: try EthereumQuantity(1.gwei)//try EthereumQuantity(ethereumValue: 1)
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
    let chainId: BigUInt
    let verifyingContract: String
    
    enum CodingKeys: String, CodingKey {
        case name, version, chainId, verifyingContract
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(name, forKey: .name)
        try container.encode(version, forKey: .version)
        try container.encodeNumeric(chainId, forKey: .chainId)
        try container.encode(verifyingContract, forKey: .verifyingContract)
    }
}

struct PermitMessage: Codable {
    let owner: String
    let spender: String
    let value: BigUInt
    let nonce: BigUInt
    let deadline: BigUInt
    
    enum CodingKeys: String, CodingKey {
        case owner, spender, value, nonce, deadline
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(owner, forKey: .owner)
        try container.encode(spender, forKey: .spender)
        try container.encodeNumeric(value, forKey: .value)
        try container.encodeNumeric(nonce, forKey: .nonce)
        try container.encodeNumeric(deadline, forKey: .deadline)
    }
}

// MARK: - 扩展 JSONEncoder 支持 BigUInt 裸数字编码
extension KeyedEncodingContainer {
    mutating func encodeNumeric(_ value: BigUInt, forKey key: K) throws {
        // 将 BigUInt 转换为 Decimal 编码为裸数字（不带引号）
        if let decimal = Decimal(string: value.description) {
            try encode(decimal, forKey: key)
        } else {
            throw EncodingError.invalidValue(value, EncodingError.Context(codingPath: [key], debugDescription: "Cannot encode BigUInt as number"))
        }
    }
}

struct TypedPermitData: Codable {
    let types: [String: [[String: String]]]
    let primaryType: String
    let domain: EIP712Domain
    let message: PermitMessage
}

struct OraTokenData: Codable {
    let nonce: BigUInt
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
                        chainId: chainId,
                        verifyingContract: verifyingContract.hex(eip55: false)
                    )
                    
                    let oraTokenData = OraTokenData(
                        nonce: nonce,
                        eip712Domain: eip712Domain
                    )
                    
                    continuation.resume(returning: oraTokenData)
                }
            }
        }
    }
    
    func approve() async throws -> String? {
#if DEBUG
        let chainId = TokenChain.base.rawValue
        let chainIdHex = "0x14A34"
        let rpc = "https://base-sepolia-rpc.publicnode.com/"
#else
        let chainId = TokenChain.base.rawValue
        let chainIdHex = "0x2105"
        let rpc = "https://mainnet.base.org"
#endif
        
        // 1. 获取钱包地址
        guard let walletAddress = await PrivyManager.shared.embeddedWalletAddress() else {
            throw NSError(domain: "No wallet address", code: -1)
        }
        
        // 2. 获取钱包实例
        guard let wallet = PrivyManager.shared.privyUser.embeddedEthereumWallets.first else {
            throw NSError(domain: "No embedded wallet", code: -1)
        }
        
        // 3. 切换网络到Base Sepolia
        await wallet.provider.switchChain(chainId: TokenChain.base.rawValue, rpcUrl: "https://base-sepolia-rpc.publicnode.com/")
        
        // 4. 准备合约调用数据
        let web3 = Web3(rpcURL: contractAttr.baseRpcUrl)
        guard let contractAddress = try? EthereumAddress(hex: contractAttr.oraToken, eip55: false) else {
            throw NSError(domain: "Invalid contract address", code: -1)
        }
        
        // 5. 准备ABI
        let abiJSON = """
        [
            {
                "constant": false,
                "inputs": [
                    {
                        "name": "spender",
                        "type": "address"
                    },
                    {
                        "name": "amount",
                        "type": "uint256"
                    }
                ],
                "name": "approve",
                "outputs": [
                    {
                        "name": "",
                        "type": "bool"
                    }
                ],
                "payable": false,
                "stateMutability": "nonpayable",
                "type": "function"
            }
        ]
        """
        
        guard let abiData = abiJSON.data(using: .utf8) else {
            throw NSError(domain: "Invalid ABI JSON", code: -10)
        }
        
        // 6. 创建合约对象
        let contract = try web3.eth.Contract(json: abiData, abiKey: nil, address: contractAddress)
        let args = ApproveConfig(spender: contractAttr.aiMemeFactoryProxy, amount: BigUInt(2).power(256) - 1)
//        let args = ApproveConfig(spender: contractAttr.aiMemeFactoryProxy, amount: BigUInt(10 ) * BigUInt(10).power(18))
        let data = contract["approve"]!(args).encodeABI()
        
        
        // 7. 获取nonce
        let nonce = try await fetchTransactionNonce()
        let nonceValue = try BigUInt(nonce.quantity)
        print("Approve nonce: \(nonceValue)")
        
        // 8. 构造交易参数
        let tx = try JSONEncoder().encode([
            "to": contractAttr.oraToken,
            "value": "0x0",
            "chainId": chainIdHex,
            "from": walletAddress,
            "data": data?.hex(),
            "nonce": "0x" + String(nonceValue, radix: 16),  // 确保nonce有0x前缀
            "gas": "0x" + String(BigUInt(5000000), radix: 16),
            "maxFeePerGas": "0x" + String(BigUInt(3 * 1e9), radix: 16),
            "maxPriorityFeePerGas": "0x" + String(BigUInt(1.5 * 1e9), radix: 16),
            "type": "0x2"
        ])
        
        guard let txString = String(data: tx, encoding: .utf8) else {
            throw NSError(domain: "Failed to encode transaction", code: -1)
        }
        
        // 9. Privy签名交易
        let signedTx = try await wallet.provider.request(
            EthereumRpcRequest(
                method: "eth_signTransaction",
                params: [txString]
            )
        )
        
        // 10. 发送交易
        let transactionHash = try await wallet.provider.request(
            EthereumRpcRequest(
                method: "eth_sendRawTransaction",
                params: [signedTx]
            )
        )
        print("approve: \(transactionHash)")
        return transactionHash
    }
    
    func signPermit(oraTokenData: OraTokenData, totalPayOraAmount: BigUInt) async throws -> PermitSignature {
        guard let wallet = PrivyManager.shared.privyUser?.embeddedEthereumWallets.first else {
            throw NSError(domain: "No embedded wallet", code: -1)
        }
        
        guard let walletAddress = await PrivyManager.shared.embeddedWalletAddress() else {
            throw NSError(domain: "No wallet address", code: -1)
        }
        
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
        let domain = EIP712Domain(
                name: oraTokenData.eip712Domain.name,
                version: oraTokenData.eip712Domain.version,
                chainId: oraTokenData.eip712Domain.chainId,
                verifyingContract: oraTokenData.eip712Domain.verifyingContract
            )
        
        let nonce = try await self.fetchTransactionNonce()
        print("signPermit(wallet) nonce: \(nonce), ora nonce: \(oraTokenData.nonce.description)")

        
        let types: [String: [[String: String]]] = [
                "EIP712Domain": [
                    ["name": "name", "type": "string"],
                    ["name": "version", "type": "string"],
                    ["name": "chainId", "type": "uint256"],
                    ["name": "verifyingContract", "type": "address"]
                ],
                "Permit": [
                    ["name": "owner", "type": "address"],
                    ["name": "spender", "type": "address"],
                    ["name": "value", "type": "uint256"],
                    ["name": "nonce", "type": "uint256"],
                    ["name": "deadline", "type": "uint256"]
                ]
            ]
        
        let message = PermitMessage(
            owner: walletAddress,
            spender: contractAttr.aiMemeFactoryProxy,
            value: totalPayOraAmount,
//                nonce: nonce.quantity.description,
            nonce: oraTokenData.nonce,
            deadline: deadline
        )
        
        let typedData = TypedPermitData(types: types, primaryType: "Permit", domain: domain, message: message)
        
        let encoder = JSONEncoder()
//        encoder.outputFormatting = [.sortedKeys]

        let data = try encoder.encode(typedData)
        let jsonString = String(data: data, encoding: .utf8)!
        print("typed data: \(jsonString)")
        
        // 4. 使用 Privy SDK 签名
        let signature = try await wallet.provider.request(
            EthereumRpcRequest(
                method: "eth_signTypedData_v4",
                params: [wallet.address, jsonString]
            )
        )
        
        // 5. 解析签名
        let signatureData = Data(hex: signature.stripHexPrefix())
        // 检查签名长度
        guard signatureData.count == 65 else {
            throw NSError(domain: "Invalid signature length", code: -1)
        }

        let r = signatureData[0..<32]
        let s = signatureData[32..<64]
        let v = signatureData[64]

        print("r: \(r.map { String(format: "%02x", $0) }.joined())")
        print("s: \(s.map { String(format: "%02x", $0) }.joined())")
        print("v: \(v)")
        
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
    
    /// 使用 Privy 创建 AI Meme Token (Base Sepolia)
    func createAIMemeTokenWithApprove(
        memeName: String,
        memeTicker: String,
        prompt: String,
        memeDescription: String,
        id: String,
        isInitialBuy: Bool,
        initialBuyAmount: BigUInt?,
        totalAmount: BigUInt,
        salt: String,
        memeTwitter: String? = nil,
        memeTelegram: String? = nil,
        memeWebsite: String? = nil
    ) async throws -> String {
        // 1. 获取钱包地址
        guard let walletAddress = await PrivyManager.shared.embeddedWalletAddress() else {
            throw NSError(domain: "No wallet address", code: -1)
        }

        // 2. 获取钱包实例 & 切换privy的chainid
        guard let wallet = PrivyManager.shared.privyUser.embeddedEthereumWallets.first else {
            throw NSError(domain: "No embedded wallet", code: -1)
        }
#if DEBUG
        let chainId = TokenChain.base.rawValue
        let chainIdHex = "0x14A34"
        let rpc = "https://base-sepolia-rpc.publicnode.com/"
        #else
        let chainId = TokenChain.base.rawValue
        let chainIdHex = "0x2105"
        let rpc = "https://mainnet.base.org"
#endif
        await wallet.provider.switchChain(chainId: chainId, rpcUrl: rpc)

        // 3. 准备合约调用数据
        let web3 = Web3(rpcURL: contractAttr.baseRpcUrl)
        guard let contractAddress = try? EthereumAddress(hex: contractAttr.aiMemeFactoryProxy, eip55: false) else {
            throw NSError(domain: "Invalid contract address", code: -1)
        }

        guard let abiData = SFABIConstants.createSmartTokenWithPermit_JSON.data(using: .utf8) else {
            throw NSError(domain: "Invalid ABI JSON", code: -10)
        }

        // 4. 构造合约调用参数
        
        let args: ABIEncodable
        let funcName: String
        
        if isInitialBuy {
            let obj = try await TokenTradingService.shared.estimateTokenAmount(tokenIn: contractAttr.oraToken, amount: initialBuyAmount!)
            if let obj = obj, let tokenAmountMin = obj.tokensOut, let oraAmount = obj.oraAmount {
                funcName = "createSmartTokenAndBuy"
                args = TokenCreationAndBuyConfig(
                    name: memeName,
                    symbol: memeTicker,
                    ticker: memeTicker,
                    systemPrompt: prompt,
                    description: memeDescription,
                    ID: id,
                    creator: walletAddress,
                    tokenAmountMin: tokenAmountMin,
                    collateralAmount: oraAmount,
                    tokenIn: SFContractAttrModel(chain: .base).oraToken,
                    tokenInAmount: totalAmount,
                    salt: salt
                )
            } else {
                throw NSError(domain: "Failed to estimate token amount", code: -1)
            }
        } else {
            funcName = "createSmartToken"
            args = TokenCreationConfig(
                name: memeName,
                symbol: memeTicker,
                ticker: memeTicker,
                systemPrompt: prompt,
                description: memeDescription,
                ID: id,
                creator: walletAddress,
                tokenIn: SFContractAttrModel(chain: .base).oraToken,
                tokenInAmount: totalAmount,
                salt: salt
            )
        }
        var contract = try web3.eth.Contract(json: abiData, abiKey: nil, address: contractAddress)
        var data = contract[funcName]!(args).encodeABI()

        // 5. 构造交易参数
        let nonce2 = try await self.fetchTransactionNonce()
        let nonceValue = nonce2.quantity + 1
        print("Create(approve) nonce: \(nonceValue)")
        let tx = try JSONEncoder().encode([
            "to": contractAttr.aiMemeFactoryProxy,
            "value": "0x0",
            "chainId": chainIdHex,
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
//        let trimmedTx = txString.replacingOccurrences(of: "", with: "")
        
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
        print("Transaction sent with hash: \(transactionHash)")
        return transactionHash
    }
    
    /// 使用 Privy 创建 AI Meme Token (Base Sepolia)
    func createAIMemeTokenWithPermit(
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
        nonce: BigUInt
    ) async throws -> String {
        // 1. 获取钱包地址
        guard let walletAddress = await PrivyManager.shared.embeddedWalletAddress() else {
            throw NSError(domain: "No wallet address", code: -1)
        }

        // 2. 获取钱包实例 & 切换privy的chainid
        guard let wallet = PrivyManager.shared.privyUser.embeddedEthereumWallets.first else {
            throw NSError(domain: "No embedded wallet", code: -1)
        }
#if DEBUG
        let chainId = TokenChain.base.rawValue
        let chainIdHex = "0x14A34"
        let rpc = "https://base-sepolia-rpc.publicnode.com/"
        #else
        let chainId = TokenChain.base.rawValue
        let chainIdHex = "0x2105"
        let rpc = "https://mainnet.base.org"
#endif
        await wallet.provider.switchChain(chainId: chainId, rpcUrl: rpc)

        // 3. 准备合约调用数据
        let web3 = Web3(rpcURL: contractAttr.baseRpcUrl)
        guard let contractAddress = try? EthereumAddress(hex: contractAttr.aiMemeFactoryProxy, eip55: false) else {
            throw NSError(domain: "Invalid contract address", code: -1)
        }

        guard let abiData = SFABIConstants.createSmartTokenWithPermit_JSON.data(using: .utf8) else {
            throw NSError(domain: "Invalid ABI JSON", code: -10)
        }

        // 4. 构造合约调用参数
        let args = TokenCreationConfigWithPermit(
            name: memeName,
            symbol: memeTicker,
            ticker: memeTicker,
            systemPrompt: prompt,
            description: memeDescription,
            ID: id,
            creator: walletAddress,
            permitDeadline: signature.deadline,
            v: signature.v,
            r: signature.r,
            s: signature.s,
            salt: salt,
            tokenIn: contractAttr.oraToken,
            tokenInAmount: totalAmount
        )
        let contract = try web3.eth.Contract(json: abiData, abiKey: nil, address: contractAddress)
        let data = contract["createSmartTokenWithPermit"]!(args).encodeABI()
        
        // 先检查当前网络
//        let currentChainId = try await wallet.provider.request(
//            EthereumRpcRequest(
//                method: "eth_chainId",
//                params: []
//            )
//        )
//        print("Parpare to create meme token, current chainId: \(currentChainId)")
        
        // 5. 构造交易参数
        let nonce2 = try await self.fetchTransactionNonce()
        let nonceValue = nonce2.quantity
        print("Create(permit) nonce: \(nonceValue), permit nonce: \(nonce)")
        let tx = try JSONEncoder().encode([
            "to": contractAttr.aiMemeFactoryProxy,
            "value": "0x0",
            "chainId": chainIdHex,
            "from": walletAddress,
            "data": data?.hex() ?? "",
//            "nonce": "0x" + String(nonce, radix: 16),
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
//        let trimmedTx = txString.replacingOccurrences(of: "", with: "")
//        print("trimmedTx: \(trimmedTx)")
        
        // 6. Privy签名交易
        let signedTx = try await wallet.provider.request(
            EthereumRpcRequest(
                method: "eth_signTransaction",
                params: [trimmedTx ]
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
        
        print("Transaction sent with hash: \(transactionHash)")
        return transactionHash
    }
}


extension TokenCreationService {
    func checkCoinExist(chainId: Int, addr: String, completion: @escaping (CheckCoinExistResponse?, Error?) -> Void) {
        NetworkManager.shared.request(.getCheckCoinExist(chainId: chainId, tokenAddress: addr),
                                      type: ResponseObj<CheckCoinExistResponse>.self) { result in
            switch result {
            case .success(let response):
                completion(response.data, nil)
            case .failure(let error):
                completion(nil, error)
            }
        }
    }
}

extension TokenCreationService {

    func simulateCreateTokenCall(encodedInputData: String, contractAddress: String, from: String) async throws {
        let web3 = Web3(rpcURL: contractAttr.baseRpcUrl)

        let call = EthereumCall(
            from: try EthereumAddress(hex: from, eip55: false),
            to: try EthereumAddress(hex: contractAddress, eip55: false),
            gas: nil,
            gasPrice: nil,
            value: EthereumQuantity(quantity: BigUInt(0 * pow(10.0, 18))),  // 如果合约是 payable 且需要 ETH，可改
            data: try EthereumData(ethereumValue: encodedInputData.stripHexPrefix())
        )

//        let result: EthereumData = try await withCheckedThrowingContinuation { continuation in
        let result: EthereumQuantity = try await withCheckedThrowingContinuation { continuation in
            web3.eth.estimateGas(call: call) { response in
//            web3.eth.call(call: call, block: .latest) { response in
                if let error = response.error {
                    continuation.resume(throwing: error)
                } else if let result = response.result {
                    print("✅ callStatic 成功：\(result)")
                    continuation.resume(returning: result)
                } else {
                    continuation.resume(throwing: NSError(domain: "Unknown error", code: -1))
                }
            }
        }
    }
}

