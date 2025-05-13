//
//  TokenAssetService.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-13.
//

import Foundation

class TokenAssetService {
    
    enum TokenChain: Int {
        case base = 8453
        case ethereum = 1
        
        var name: String {
            switch self {
            case .base: return "Base"
            case .ethereum: return "Ethereum"
            }
        }
        
        var alchemyRPC: String {
            switch self {
            case .ethereum: return "https://eth-mainnet.g.alchemy.com/v2/Es8xxYV4E6G3III3hVkfgVA7f2zFoo3G"
            case .base: return "https://base-mainnet.g.alchemy.com/v2/Es8xxYV4E6G3III3hVkfgVA7f2zFoo3G"
            }
        }
    }
    
    static let shared = TokenAssetService()
    
    private let address_ORA_ETH = "0x33333333FEde34409Fb7f67c6585047E1F653333"
    private let address_ORA_BASE = "0x333333C465a19C85f85c6CfbED7B16b0B26E3333"
    
    private let address_USDC_BASE = "0x833589fcd6edb6e08f4c7c32d4f71b54bda02913"

    private init() {}

    /// 查询钱包地址的 Token 余额（ERC-20），返回原始 JSON
    func fetchRawTokenBalances(for walletAddress: String, chain: TokenChain = .base, completion: @escaping (Result<[String: Any], Error>) -> Void) {
        let url = URL(string: chain.alchemyRPC)!
        print("alchemey url: \(url.absoluteString)")
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = [
            "jsonrpc": "2.0",
            "id": 1,
//            "method": "alchemy_getTokenBalances",
//            "params": [walletAddress, [oraETH]]
            "method": "eth_getBalance",
            "params": [walletAddress, "latest"]
        ]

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
                    completion(.success(json))
                } else {
                    completion(.failure(NSError(domain: "Invalid JSON format", code: -2)))
                }
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
}
