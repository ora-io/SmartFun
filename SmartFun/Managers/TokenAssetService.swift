//
//  TokenAssetService.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-13.
//

import Foundation

class TokenAssetService {
        
    static let shared = TokenAssetService()
    
    let erc20TokenList: [TokenAttr] = [TokenAttr.ora, TokenAttr.usdc]

    private init() {}

    /// 查询钱包地址的 Token 余额（ERC-20），返回原始 JSON
    /// bETH: 是否查询ETH
    func fetchRawTokenBalances(for walletAddress: String, chain: TokenChain = .base, bETH: Bool = false, completion: @escaping (Result<[HoldingTokenModel], Error>) -> Void) {
        let url = URL(string: chain.alchemyRPC)!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        var tokenAddressList = Array<String>()
        for attr in erc20TokenList {
            if chain == .ethereum {
                tokenAddressList.append(attr.address(for: .ethereum))
            } else {
                tokenAddressList.append(attr.address(for: .base))
            }
        }
        
        let body: [String: Any]
        if bETH {
            body = ["jsonrpc": "2.0", "id": 1,
                    "method": "eth_getBalance",
                    "params": [walletAddress, "latest"]
            ]
        } else {
            body = ["jsonrpc": "2.0", "id": 1,
                    "method": "alchemy_getTokenBalances",
                    "params": [walletAddress, tokenAddressList]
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
                            let obj = HoldingTokenModel(chain: chain, tokenAttr: .eth, hexValue: hex, readableValue: hex.convertTokenHexToDecimal())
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
                                    let obj = HoldingTokenModel(chain: chain,
                                                                tokenAttr: self.erc20TokenList[idx],
                                                                hexValue: balance,
                                                                readableValue: balance.convertTokenHexToDecimal())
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
    
    // MARK: -
    func fetchRawTokenBalancesAsync(for walletAddress: String, chain: TokenChain, bETH: Bool = false) async throws -> [HoldingTokenModel] {
        try await withCheckedThrowingContinuation { continuation in
            fetchRawTokenBalances(for: walletAddress, chain: chain, bETH: bETH) { result in
                continuation.resume(with: result)
            }
        }
    }
    
    func fetchAllTokenAssets(for wallet: String) async -> [HoldingTokenModel] {
        var allAssets = [HoldingTokenModel]()

        await withTaskGroup(of: [HoldingTokenModel].self) { group in
            // ETH on Ethereum
            group.addTask {
                (try? await TokenAssetService.shared.fetchRawTokenBalancesAsync(for: wallet, chain: .ethereum, bETH: true)) ?? []
            }

            // ETH on Base
            group.addTask {
                (try? await TokenAssetService.shared.fetchRawTokenBalancesAsync(for: wallet, chain: .base, bETH: true)) ?? []
            }

            // ERC20 on Ethereum
            group.addTask {
                (try? await TokenAssetService.shared.fetchRawTokenBalancesAsync(for: wallet, chain: .ethereum, bETH: false)) ?? []
            }

            // ERC20 on Base
            group.addTask {
                (try? await TokenAssetService.shared.fetchRawTokenBalancesAsync(for: wallet, chain: .base, bETH: false)) ?? []
            }

            for await result in group {
                allAssets.append(contentsOf: result)
            }
        }

        return allAssets
    }
}

// MARK: - CoinGecko

extension TokenAssetService {
    /// 查询多个 Token 的 USD 价格（支持 base 网络）
    /// - Parameter tokenAddresses: Token 的合约地址列表
    /// - Returns: [合约地址: 当前价格]，小写地址为 key
    @available(*, deprecated, message: "此方法已弃用，请使用 fetchDexScreenerPrices(for:) 替代")
    func fetchPrices(for tokenAddresses: [String], chain: TokenChain) async -> [String: Double] {
        guard !tokenAddresses.isEmpty else { return [:] }

        var result = [String: Double]()

        await withTaskGroup(of: (String, Double?).self) { group in
            for address in tokenAddresses {
                group.addTask {
                    let price: Double?
                    if chain == .base {
                        price = await self.fetchSinglePrice(for: address, chain: "base")
                    } else {
                        price = await self.fetchSinglePrice(for: address, chain: "ethereum")
                    }
                    return (address.lowercased(), price)
                }
            }

            for await (address, price) in group {
                if let price = price {
                    result[address] = price
                }
            }
        }

        return result
    }

    /// 查询单个 Token 的 USD 价格（base 网络）
    private func fetchSinglePrice(for address: String, chain: String) async -> Double? {
        let urlStr = "https://api.coingecko.com/api/v3/simple/token_price/\(chain)?contract_addresses=\(address)&vs_currencies=usd"
        guard let url = URL(string: urlStr) else { return nil }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            if let dict = json?[address.lowercased()] as? [String: Any],
               let price = dict["usd"] as? Double {
                return price
            }
        } catch {
            print("价格获取失败（\(address): \(error.localizedDescription)")
        }

        return nil
    }
    
    @available(*, deprecated, message: "此方法已弃用，请使用 fetchDexScreenerPrices(for:) 替代")
    func fetchNativeETHPrice() async -> Double? {
        let urlStr = "https://api.coingecko.com/api/v3/simple/price?ids=ethereum&vs_currencies=usd"
        guard let url = URL(string: urlStr) else { return nil }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            if let eth = json?["ethereum"] as? [String: Any],
               let price = eth["usd"] as? Double {
                return price
            }
        } catch {
            print("获取 ETH 价格失败: \(error.localizedDescription)")
        }

        return nil
    }
}

// MARK: - DexScreener

extension TokenAssetService {
    
    func fetchDexScreenerPrices(for tokenAddresses: [String], chain: String = "base") async -> [String: Double] {
        var result = [String: Double]()

        await withTaskGroup(of: (String, Double?).self) { group in
            for address in tokenAddresses {
                group.addTask {
                    let price = await self.fetchDexScreenerPrice(for: address, chain: chain)
                    return (address.lowercased(), price)
                }
            }

            for await (address, price) in group {
                if let price = price {
                    result[address] = price
                }
            }
        }

        return result
    }
    
    private func fetchDexScreenerPrice(for address: String, chain: String = "base") async -> Double? {
        let urlStr = "https://api.dexscreener.com/latest/dex/search?q=\(address)"
        guard let url = URL(string: urlStr) else { return nil }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let pairs = json["pairs"] as? [[String: Any]] else { return nil }

            let targetSymbols = ["USDC", "WETH", "USDT", "DAI"]

            let filteredPairs = pairs.filter {
                guard
                    let pairChain = $0["chainId"] as? String,
                    let quoteToken = $0["quoteToken"] as? [String: Any],
                    let quoteSymbol = quoteToken["symbol"] as? String,
                    let _ = $0["priceUsd"] as? String,
                    let liquidity = $0["liquidity"] as? [String: Any],
                    let liquidityUsd = liquidity["usd"] as? Double
                else {
                    return false
                }

                return pairChain.lowercased() == chain.lowercased()
                    && targetSymbols.contains(quoteSymbol.uppercased())
                    && liquidityUsd > 0
            }

            guard let bestPair = filteredPairs.max(by: {
                let a = ($0["liquidity"] as? [String: Any])?["usd"] as? Double ?? 0
                let b = ($1["liquidity"] as? [String: Any])?["usd"] as? Double ?? 0
                return a < b
            }),
            let priceStr = bestPair["priceUsd"] as? String,
            let price = Double(priceStr)
            else { return nil }

            return price
        } catch {
            print("DexScreener fetch error: \(error.localizedDescription)")
            return nil
        }
    }
}

// MARK: - Model
struct DexScreenerSearchResponse: Decodable {
    let pairs: [DexScreenerPair]
}

struct DexScreenerPair: Decodable {
    let chainId: String
    let dexId: String
    let pairAddress: String
    let priceUsd: Double?
    let liquidity: DexLiquidity
    let baseToken: DexToken
    let quoteToken: DexToken
}

struct DexLiquidity: Decodable {
    let usd: Double?
    let base: Double?
    let quote: Double?
}

struct DexToken: Decodable {
    let address: String
    let name: String
    let symbol: String
}


/// 存放从钱包中的数字资产（非SF资产）
class HoldingTokenModel {
    var chain: TokenChain = .base
    var tokenAttr: TokenAttr?
    var hexValue: String?
    var readableValue: String?
    var price: Double?
    
    init(chain: TokenChain, tokenAttr: TokenAttr? = nil, hexValue: String? = nil, readableValue: String? = nil) {
        self.chain = chain
        self.tokenAttr = tokenAttr
        self.hexValue = hexValue
        self.readableValue = readableValue
    }
}
