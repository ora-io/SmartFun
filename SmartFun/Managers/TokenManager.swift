//
//  TokenManager.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-12.
//

class TokenManager {
    
    static let shared = TokenManager()
    
    private init() {}

    ///
    func fetchTokenList(page: Int = 1, pageSize: Int = 10, completion: @escaping (TokenListData?, Error?) -> Void) {
        NetworkManager.shared.request(.getTokenList(page: page, pageSize: pageSize), type: TokenListResponse.self) { result in
            switch result {
            case .success(let response):
                let tokens = response.data.items
                completion(response.data, nil)
            case .failure(let error):
                completion(nil, error)
            }
        }
    }
}


struct TokenListResponse: Decodable {
    let code: Int
    let message: String
    let data: TokenListData
}

struct TokenListData: Decodable {
    let total_count: Int?
    let page: Int?
    let page_size: Int?
    let items: [TokenItem]?
}

struct TokenItem: Decodable {
    let address: String?
    let name: String?
    let symbol: String?
    let ticker: String?
    let total_supply: String?
    let token_decimal: Int?
    let chain_id: Int?
    let creator: Creator?
    let market_cap: String?
    let coin_price: String?
    let latest_trade_time: String?
    let market_cap_usd: String?
    let coin_price_usd: String?
}

struct Creator: Decodable {
    let address: String?
    let name: String?
    let avatar: String?
}
