//
//  TokenCreationService.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-06-01.
//

import Foundation

class SFContractModel {
    var oraToken: String?
    var aiMemeFactoryProxy: String?
    var uniswapV3Swap: String?
    
    init(chain: TokenChain) {
        if chain == .base {
#if DEBUG
            oraToken = "0xfCdb7D436faE3D330c408d1187eef1E9a5419a5A"
            aiMemeFactoryProxy = "0x2C7fc9c0e3c7afBB6AF598F8eE6370ae9a2088E7"
            uniswapV3Swap = "0x7d4E81589fE0F01fADc117ae5108B34e97160354"
#else
            oraToken = "0x333333C465a19C85f85c6CfbED7B16b0B26E3333"
            aiMemeFactoryProxy = "0xecF3331C75803634408F876b155648c47503643f"
            uniswapV3Swap = "0xf5583eE54af403409193a0C0caE83b4FF61706Ba"
#endif
        }
    }
}

class TokenCreationService {
    private init() {}
    static let shared = TokenCreationService()
    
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
            let obj = SFContractModel(chain: .base)

            let body: [String: Any] = bETH ?
            ["jsonrpc": "2.0", "id": 1, "method": "eth_getBalance", "params": [walletAddress, "latest"]]
            : ["jsonrpc": "2.0", "id": 1, "method": "alchemy_getTokenBalances", "params": [walletAddress, [obj.oraToken]]]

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
}
