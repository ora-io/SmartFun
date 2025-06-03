//
//  TokenCreationService.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-06-01.
//

import Foundation

class TokenCreationService {
    private init() {}
    static let shared = TokenCreationService()
    
    func checkOraBalance(chain: TokenChain = .base) async -> Double? {
        guard let walletAddress = await PrivyManager.shared.embeddedWalletAddress() else {
            return nil
        }

        return await withCheckedContinuation { continuation in
            let url = URL(string: chain.alchemyRPC)!
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")

            let body: [String: Any] = [
                "jsonrpc": "2.0",
                "id": 1,
                "method": "alchemy_getTokenBalances",
                "params": [walletAddress, [TokenAttr.ora.address(for: chain)]]
            ]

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
                } catch {
                    print("JSON error:", error)
                    continuation.resume(returning: nil)
                }
            }.resume()
        }
    }
}
