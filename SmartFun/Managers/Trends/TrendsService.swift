//
//  TrendsService.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-07-23.
//

import Foundation

class TrendsService {
    
    private init() {}
    static let shared = TrendsService()
    
    func fetchGlobalNews(page: Int, pageSize: Int, completion: @escaping ([GlobalNewsModel]?, Error?) -> Void) {
        NetworkManager.shared.request(.getNews(page: page, pageSize: pageSize), type: ResponseObj<GlobalNewsResponseObject>.self) { result in
            switch result {
            case .success(let response):
                completion(response.data.items, nil)
            case .failure(let error):
                completion(nil, error)
            }
        }
    }
    
    func fetchTwitterList(page: Int, pageSize: Int, completion: @escaping ([GlobalNewsModel]?, Error?) -> Void) {
        NetworkManager.shared.request(.getXList(page: page, pageSize: pageSize), type: ResponseObj<GlobalNewsResponseObject>.self) { result in
            switch result {
            case .success(let response):
                completion(response.data.items, nil)
            case .failure(let error):
                completion(nil, error)
            }
        }
    }
    
    /// Hot X下，获得token的信息用于buy & sell
    func fetchTwittlerTokens(ids: [String], completion: @escaping ([TwitterTokenModel]?, Error?) -> Void) {
        NetworkManager.shared.request(.getXTokens(ids: ids), type: ResponseObj<[TwitterTokenModel]>.self) { result in
            switch result {
            case .success(let response):
                completion(response.data, nil)
            case .failure(let error):
                completion(nil, error)
            }
        }
    }
    
    /// 通过Global News创建Token时，需要首先获取推荐的信息，如title，desc等
    func fetchCreateCoinInfo(with urlStr: String, completion: @escaping ([NewsCreateCoinModel]?, Error?) -> Void) {
        NetworkManager.shared.request(.createCoinByNews(urlStr: urlStr), type: ResponseObj<[NewsCreateCoinModel]>.self) { result in
            switch result {
            case .success(let response):
                completion(response.data, nil)
            case .failure(let error):
                completion(nil, error)
            }
        }
    }
}

struct GlobalNewsResponseObject: Decodable {
    let items: [GlobalNewsModel]?
}


struct GlobalNewsModel: Decodable {
    let trend_id: String?
    let title: String?
    let href: String?
    let image: String?
    let description: String?
    let content: String?
    
    // tweet
    let avatar: String?
    let user: String?
    let author: String?
    let published_at: GlobalNewsTimestamp?
    let media_urls: [String]?
}

struct GlobalNewsTimestamp: Decodable {
    let seconds: UInt64
}

struct NewsCreateCoinResponseObj: Decodable {
    let data: [NewsCreateCoinModel]?
}

struct NewsCreateCoinModel: Decodable {
    let cover_media_url: String?
    let media_urls: [String]?
    let title: String?
    let description: String?
    let ticker: String?
    let type: String?
    let source: String?
}

struct TwitterTokenResponseObj: Decodable {
    let data: [TwitterTokenModel]?
}

struct TwitterTokenModel: Decodable {
    let address: String?
    let avatar: String?
    let market_cap: String?
    let coin_price: String?
    let chain_id: String?
    let symbol: String?
    let trend_id: String?
}
