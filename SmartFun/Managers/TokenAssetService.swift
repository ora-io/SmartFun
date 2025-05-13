//
//  TokenAssetService.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-13.
//

import Foundation

class TokenAssetService {
        
    static let shared = TokenAssetService()

    private init() {}

    /// 查询钱包地址的 Token 余额（ERC-20），返回原始 JSON
    /// bETH: 是否查询ETH
    func fetchRawTokenBalances(for walletAddress: String, chain: TokenChain = .base, bETH: Bool = false, completion: @escaping (Result<[HoldingTokenModel], Error>) -> Void) {
        let url = URL(string: chain.alchemyRPC)!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let otherTokenList =  [TokenAttr.ora.address(for: .base), TokenAttr.usdc.address(for: .base)]
        let body: [String: Any]
        if bETH {
            body = ["jsonrpc": "2.0", "id": 1,
                    "method": "eth_getBalance",
                    "params": [walletAddress, "latest"]
            ]
        } else {
            body = ["jsonrpc": "2.0", "id": 1,
                    "method": "alchemy_getTokenBalances",
                    "params": [walletAddress, otherTokenList]
            ]
        }

        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
        } catch {
            completion(.failure(error))
            return
        }

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let data = data else {
                completion(.failure(NSError(domain: "No data", code: -1)))
                return
            }

            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                    if bETH {
                        if let hex = json["result"] as? String {
                            let obj = HoldingTokenModel(tokenAttr: .eth, hexValue: hex, readableValue: hex.convertTokenHexToDecimal())
                            completion(.success([obj]))
                        }
                    }
                    else {
                        if let result = json["result"] as? [String: Any],
                           let tokenBalances = result["tokenBalances"] as? [[String: Any]] {
                            
                            var arr = Array<HoldingTokenModel>()
                            for (idx, token) in tokenBalances.enumerated() {
                                if let contract = token["contractAddress"] as? String,
                                   let balance = token["tokenBalance"] as? String {
                                    let obj = HoldingTokenModel(tokenAttr: .ora, hexValue: balance, readableValue: balance.convertTokenHexToDecimal())
                                    arr.append(obj)
                                }
                            }
                            completion(.success(arr))
                        }
                    }
                } else {
                    completion(.failure(NSError(domain: "Invalid JSON format", code: -2)))
                }
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
}

/// 存放从钱包中的数字资产（非SF资产）
class HoldingTokenModel {
    var chain: TokenChain = .base
    var tokenAttr: TokenAttr?
    var hexValue: String?
    var readableValue: String?
    
    init(tokenAttr: TokenAttr? = nil, hexValue: String? = nil, readableValue: String? = nil) {
        self.tokenAttr = tokenAttr
        self.hexValue = hexValue
        self.readableValue = readableValue
    }
}
