//
//  TokenManager.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-12.
//

import Foundation

class TokenManager {
    
    static let shared = TokenManager()
    
    private init() {}
    
    enum TokenRecType {
        case marketcap
        case topTraded
    }

    /// 首页token（Pool）列表
    func fetchTokenList(page: Int = 1, pageSize: Int = 10, creatorAddr: String? = nil, completion: @escaping (TokenListData?, Error?) -> Void) {
        NetworkManager.shared.request(.getTokenList(chainId: TokenChain.base.rawValue, page: page, pageSize: pageSize, creatorAddr: creatorAddr),
                                      type: ResponseObj<TokenListData>.self) { result in
            switch result {
            case .success(let response):
                completion(response.data, nil)
            case .failure(let error):
                completion(nil, error)
            }
        }
    }
    
    ///
    func fetchCoinPosition(tokenAddress: String) {
        NetworkManager.shared.request(.getCoinPosition(chainId: TokenChain.base.rawValue, tokenAddress: tokenAddress),
                                      type: ResponseObj<TokenListData>.self) { result in
            switch result {
            case .success(let response):
//                completion(response.data, nil)
                print()
            case .failure(let error):
//                completion(nil, error)
                print()
            }
        }
    }
    
    /// token详情
    func fetchTokenDetail(_ address: String, completion: @escaping (TokenItem?, Error?) -> Void) {
        NetworkManager.shared.request(.getTokenDetail(address: address, chainId: TokenChain.base.rawValue), type: ResponseObj<TokenItem>.self) { result in
            switch result {
            case .success(let response):
                completion(response.data, nil)
            case .failure(let error):
                completion(nil, error)
            }
        }
    }
    
    /// 根据名字搜索token（Pool）
    func searchByName(_ name: String, completion: @escaping (TokenListData?, Error?) -> Void) {
        NetworkManager.shared.request(.searchToken(keyword: name), type: ResponseObj<TokenListData>.self) { result in
            switch result {
            case .success(let response):
                completion(response.data, nil)
            case .failure(let error):
                completion(nil, error)
            }
        }
    }
    
    /// 首页推荐列表
    func fetchRecList(page: Int = 1, pageSize: Int = 10,
                      recType: TokenManager.TokenRecType,
                      completion: @escaping (TokenListData?, Error?) -> Void)
    {
        NetworkManager.shared.request(.getRecList(page: page, pageSize: pageSize, recType: recType), type: ResponseObj<TokenListData>.self) { result in
            switch result {
            case .success(let response):
                completion(response.data, nil)
            case .failure(let error):
                completion(nil, error)
            }
        }
    }
    
    /// 指定token（pool）的持仓列表
    func fetchCoinMarketHolders(address: String, chainId: Int = 8453, limit: Int = 500) {
        NetworkManager.shared.request(.getCoinMartketHolders(address: address, chainId: chainId, limit: limit),
                                      type: ResponseObj<CoinMarketHoldersResponse>.self) { result in
            switch result {
            case .success(let response):
                print()
            case .failure(let error):
                print("❌ Error: \(error.localizedDescription)")
            }
        }
    }
    
    /// 指定地址（用户）的持仓列表
    func fetchUserHoldingList(address: String, chainId: Int, page: Int = 1, pageSize: Int = 100,
                              completion: @escaping ([UserHoldingItem]?, Error?) -> Void)  {
        NetworkManager.shared.request(.getUserHoldingList(address: address, chainId: chainId, page: page, pageSize: pageSize),
                                      type: ResponseObj<UserHoldingData>.self) { result in
            switch result {
            case .success(let response):
                completion(response.data.items, nil)
            case .failure(let error):
                completion(nil, error)
            }
        }
    }
    
    func fetchTokenHoldersCount(address: String, chainId: Int, completion: @escaping (TokenHoldersCountResponse?, Error?) -> Void) {
        NetworkManager.shared.request(.getTokenHoldersCount(address: address, chainId: chainId), type: ResponseObj<TokenHoldersCountResponse>.self) { result in
            switch result {
            case .success(let response):
                completion(response.data, nil)
            case .failure(let error):
                completion(nil, error)
            }
        }
    }
    
    /// 指定用户创建的列表
    func fetchUserCreatedList(chainId: Int, completion: @escaping (TokenListData?, Error?) -> Void) {
        guard let walletAddr = PrivyManager.shared.privyWalletAddress else {
            completion(nil, NSError(domain: "Internal", code: -1000, userInfo: [NSLocalizedDescriptionKey: "wallet error"]))
            return
        }
        NetworkManager.shared.request(.getTokenList(chainId: chainId, page: 1, pageSize: 20, creatorAddr: walletAddr),
                                      type: ResponseObj<TokenListData>.self) { result in
            switch result {
            case .success(let response):
                completion(response.data, nil)
            case .failure(let error):
                completion(nil, error)
            }
        }
    }
    
    /// 拉取内盘的历史数据
    func fetchDomesticKLine(address: String, chainId: Int, completion: @escaping ([DomesticOhlcvObj]?, Error?) -> Void) {
        NetworkManager.shared.request(.getKLine(address: address, chainId: chainId), type: ResponseObj<DomesticOhlcvData>.self) { result in
            switch result {
            case .success(let response):
                completion(response.data.kline, nil)
            case .failure(let error):
                completion(nil, error)
            }
        }
    }
    
    // MARK: - 计算
    
}

struct ResponseObj<T: Decodable>: Decodable {
    let code: Int
    let message: String
    let data: T
}

// MARK: -
struct TokenHoldersCountResponse: Decodable {
    let holders: Int
    let token_address: String?
    let chain_id: String?
}

// MARK: -
struct UploadImageResponse: Decodable {
    
}

// MARK: -

struct DomesticOhlcvData: Decodable {
    var kline: [DomesticOhlcvObj]?
}

// MARK: -
struct CheckCoinExistResponse: Decodable {
    var token: String?
    var chain_id: Int?
}

/// 内盘的历史价格，从服务器拉。外盘的从GeckoTerminal拉，GeckoOhlcvObj
struct DomesticOhlcvObj: Decodable {
    var open: String?
    var close: String?
    var high: String?
    var low: String?
    var volume: String?
    var timestamp: Int?
}

// MARK: -
/// 用户创建的
struct UserCreatedData: Decodable {
    var balance: Balance?
    var coins: [UserHoldingItem]?
}

struct Balance: Decodable {
    let token_address: Int  // 或者用 String，如果后端返回的是字符串格式
}

// MARK: -
/// 用户持有的仓位
struct UserHoldingData: Decodable {
    let total_count: Int
    let page: Int?
    let page_size: Int?
    let items: [UserHoldingItem]
}

struct UserHoldingItem: Decodable {
    let address: String
    let name: String
    let symbol: String
    let ticker: String
    let total_supply: String
    let token_decimal: Int
    let market_cap: String?
    let market_cap_usd: String?
    let coin_price: String?
    let coin_price_usd: String?
    let creator: Creator
}

// MARK: -

/// 指定代币的所有持有者
struct CoinMarketHoldersResponse: Decodable {
    let coin: TokenItem
    let balance_info: [HolderBalanceInfo]
}

struct HolderBalanceInfo: Decodable {
    let maker: Creator
    let token_amount: String
}

// MARK: -

/// 首页列表用
struct TokenListData: Decodable {
    let total_count: Int?
    let page: Int?
    let page_size: Int?
    let items: [TokenItem]?
}

/// 首页列表项
struct TokenItem: Decodable {
    let address: String
    let chain_id: String?
    let name: String
    let symbol: String
    let ticker: String?
    let description: String?
    let avatar: String?
    let media_type: String?
    let creator: Creator?
    let timestamp: String?
    let update_time: String?
    let total_supply: String?
    let decimals: Int?
    let token_decimal: Int?
    let market_cap: String?
    let coin_price: String?
    let curve_progress_bps: Int?
    let is_migrate: Bool?
    let pool: String?
    let pool_fee: Int?
    let is_external: Bool?
    let market_cap_usd: String?
    let coin_price_usd: String?

    func buildAvatarUrl() -> URL? {
        if avatar == nil { return nil }
        return URL(string: "https://smart.mypinata.cloud/ipfs/\(avatar!)?pinataGatewayToken=-3UjgcRscBvtJHj1QIgF5I9WVm9BUEkzkf8iEYhszpQuTDWVNt3Ov-bwkyWbQMpj")
    }
}

struct Creator: Decodable {
    let address: String?
    let name: String?
    let avatar: String?
}

struct TokenDetail: Decodable {
    let address: String
    let name: String
    let symbol: String
    let ticker: String
    let total_supply: String?
    let token_decimal: Int?
    let chain_id: Int?
    let creator: Creator?
    let market_cap: String?
    let coin_price: String?
    let latest_trade_time: String?
    let description: String?
    let telegram: String?
    let twitter: String?
    let website: String?
    let avatar: String?
}
