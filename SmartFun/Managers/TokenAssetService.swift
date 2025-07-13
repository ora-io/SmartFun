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
    let geckoKey = "CG-jn2nDN8f5Uh5VWwhEmCadkrw"

    private init() {}

    /// 查询钱包地址的 Token 余额（ERC-20），返回原始 JSON
    ///  - Parameters:
    ///   - walletAddress: 要查询的钱包地址
    ///   - chain: chain
    ///   - bUseDefaultList: 是否使用erc20TokenList（SmartFun平台的token通过自有接口拉持仓
    ///   - bETH: 是否查询ETH
    func fetchRawTokenBalances(for walletAddress: String,
                               chain: TokenChain = .base,
                               bUseDefaultList: Bool,
                               bETH: Bool = false,
                               completion: @escaping (Result<[HoldingTokenModel], Error>) -> Void) {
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
            if bUseDefaultList {
                body = ["jsonrpc": "2.0", "id": 1,
                        "method": "alchemy_getTokenBalances",
                        "params": [walletAddress, tokenAddressList]
                ]
            } else {
                body = ["jsonrpc": "2.0", "id": 1,
                        "method": "alchemy_getTokenBalances",
                        "params": [walletAddress, "erc20"]
                ]
            }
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
                        } else {
                            completion(.failure(NSError(domain: "ETH balance not found", code: -3)))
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
                                                                addr: contract,
                                                                tokenAttr: nil, //self.erc20TokenList[idx],
                                                                hexValue: balance,
                                                                readableValue: balance.convertTokenHexToDecimal())
                                    if bUseDefaultList && idx < self.erc20TokenList.count {
                                        obj.tokenAttr = self.erc20TokenList[idx]
                                    }
                                    arr.append(obj)
                                }
                            }
                            completion(.success(arr))
                        } else {
                            completion(.failure(NSError(domain: "ERC20 tokenBalances not found", code: -4)))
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
    func fetchRawTokenBalancesAsync(for walletAddress: String, chain: TokenChain, bUseDefaultList: Bool = true, bETH: Bool = false) async throws -> [HoldingTokenModel] {
        try await withCheckedThrowingContinuation { continuation in
            fetchRawTokenBalances(for: walletAddress, chain: chain, bUseDefaultList: bUseDefaultList, bETH: bETH) { result in
                continuation.resume(with: result)
            }
        }
    }
    
    func fetchAllTokenAssets(for wallet: String, bIncludingMainnet: Bool = false) async -> [HoldingTokenModel] {
        var allAssets = [HoldingTokenModel]()

        await withTaskGroup(of: [HoldingTokenModel].self) { group in
            if bIncludingMainnet {
                group.addTask {    // ETH on Ethereum
                    (try? await TokenAssetService.shared.fetchRawTokenBalancesAsync(for: wallet, chain: .ethereum, bETH: true)) ?? []
                }
                
                group.addTask {    // ERC20 on Ethereum
                    (try? await TokenAssetService.shared.fetchRawTokenBalancesAsync(for: wallet, chain: .ethereum, bETH: false)) ?? []
                }
            }
            group.addTask {    // ETH on Base
                (try? await TokenAssetService.shared.fetchRawTokenBalancesAsync(for: wallet, chain: .base, bETH: true)) ?? []
            }
            group.addTask {    // ERC20 on Base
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

    /// 使用geckoterminal查询指定Token和ORA的pooll
    func fetchPoolByTokenAddress(_ addr: String) async -> GeckoTerminalPoolObj? {
        let urlStr = "https://api.geckoterminal.com/api/v2/networks/base/tokens/\(addr)/pools?page=1"
        guard let url = URL(string: urlStr) else { return nil }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue(self.geckoKey, forHTTPHeaderField: "x-cg-pro-api-key")

        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            
            guard let dataArray = json?["data"] as? [[String: Any]] else {
                print("无池子数据")
                return nil
            }
            
            for item in dataArray {
                guard
                    let relationships = item["relationships"] as? [String: Any],
                    let base = relationships["base_token"] as? [String: Any],
                    let quote = relationships["quote_token"] as? [String: Any],
                    let baseId = (base["data"] as? [String: Any])?["id"] as? String,
                    let quoteId = (quote["data"] as? [String: Any])?["id"] as? String,
                    let attributes = item["attributes"] as? [String: Any],
                    let address = attributes["address"] as? String
                else { continue }

                    // 检查是否为 fwog/ora 池（双向匹配）
                if baseId.lowercased().contains(TokenAttr.ora.address(for: .base).lowercased()) ||
                    quoteId.lowercased().contains(TokenAttr.ora.address(for: .base).lowercased()) {
                    
                    let obj = GeckoTerminalPoolObj(address: address,
                                                   fdvUSD: (attributes["fdv_usd"] as? String) ?? "",
                                                   created: (attributes["pool_created_at"] as? String) ?? "",
                                                   tokenPriceUSD: (attributes["token_price_usd"] as? String) ?? "")
                    return obj
                }
            }
            
        } catch {
            print("fetchPoolByTokenAddress failed: \(error.localizedDescription)")
        }
        return nil
    }
    
    func fetchOhlcvByPoolAddress(_ addr: String, network: String = "base", timeframe: String = "day") async -> [GeckoOhlcvObj]? {
        let urlStr = "https://api.geckoterminal.com/api/v2/networks/\(network)/pools/\(addr)/ohlcv/\(timeframe)?include_empty_intervals=true"
        guard let url = URL(string: urlStr) else { return nil }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue(self.geckoKey, forHTTPHeaderField: "x-cg-pro-api-key")
        
        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            
            guard let data = json?["data"] as? [String: Any],
                  let attributes = (json?["data"] as? [String: Any])?["attributes"] as? [String: Any],
                  let ohlcvList = attributes["ohlcv_list"] as? [[Any]]
            else {
                print("无ohlcv data")
                return nil
            }
            // 转为 [[Double]]
            let doubleList = ohlcvList.compactMap { row in
                row as? [Double]
            }
            var results = Array<GeckoOhlcvObj>()
            for obj in doubleList {
                let model = GeckoOhlcvObj(obj)
                results.append(model)
            }
            if results.count > 0 {
                return results
            }
        } catch {
            print("fetchPoolByTokenAddress failed: \(error.localizedDescription)")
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
    
    private func fetchDexScreenerPrice(for address: String, chain: String) async -> Double? {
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

// MARK: - Gecko Model

struct GeckoTerminalPoolObj {
    var address: String?
    var fdvUSD: String?
    var created: String?
    var tokenPriceUSD: String?
}

struct GeckoOhlcvObj {
    var formattedDate: String?
    var date: Double?
    var open: Double?
    var close: Double?
    var high: Double?
    var low: Double?
    var volume: Double?
    
    init(_ arr: [Double]) {
        self.formattedDate = Utils.formatTimestamp(arr[0])
        self.date = arr[0]
        self.open = arr[1]
        self.high = arr[2]
        self.low = arr[3]
        self.close = arr[4]
        self.volume = arr[5]
    }
}


// MARK: - DexScreener Model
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
    var contractAddress: String?
    var tokenAttr: TokenAttr?
    var hexBalance: String?
    var readableBalance: String?
    var price: Double?
    
    init(chain: TokenChain, addr: String? = nil, tokenAttr: TokenAttr? = nil, hexValue: String? = nil, readableValue: String? = nil) {
        self.chain = chain
        self.contractAddress = addr
        self.tokenAttr = tokenAttr
        self.hexBalance = hexValue
        self.readableBalance = readableValue
    }
}
