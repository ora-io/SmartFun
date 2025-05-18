//
//  API.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-12.
//

import Foundation
import Alamofire

enum API {
    case getTokenDetail(address: String, chainId: Int = 8453)
    case getTokenList(page: Int, pageSize: Int, creatorAddr: String?)
    case searchToken(keyword: String)
    case getRecList(page: Int, pageSize: Int, recType: TokenManager.TokenRecType)
    case getCoinMartketHolders(address: String, chainId: Int=8453, limit: Int = 500)
    
    var path: String {
        switch self {
        case .getTokenDetail(let address, let chainId):
            return "/coin/\(address)"
        case .getTokenList:
            return "/coin"
        case .searchToken(let keyword):
            return "/coin"
        case .getRecList(_, _, _):
            return "/coin"
        case .getCoinMartketHolders(_, _, _):
            return "/coin/market/holds"
        }
    }
    
    var method: HTTPMethod {
        switch self {
        case .getTokenDetail, .getTokenList, .searchToken, .getRecList, .getCoinMartketHolders: return .get
        }
    }
    
    var parameters: Parameters? {
        switch self {
        case .getTokenList(let page, let pageSize, let creatorAddr):
            if creatorAddr != nil { return ["chain_id": 8453, "page": page, "page_size": pageSize, "creator": creatorAddr] }
            return ["chain_id": 8453, "page": page, "page_size": pageSize]
        case .getTokenDetail(let address, let chainId):
            return ["address": address, "chain_id": chainId]
        case .searchToken(let keyword):
            return ["search": keyword]
        case .getRecList(let page, let pageSize, let recType):
            if recType == .marketcap { return ["page": page, "page_size": pageSize, "market_cap": "-1"] }
            else { return ["page": page, "page_size": pageSize, "trade_count": "-1"] }
        case .getCoinMartketHolders(let address, let chainId, let limit):
            return ["address": address, "chain_id": chainId, "limit": limit]
        }
    }
    
    var url: String {
        return Environment.baseURL + path
//        guard let url = URL(string: Environment.baseURL + path) else {
//            fatalError("Invalid URL: \(Environment.baseURL + path)")
//        }
//        return url
    }
}

enum Environment {
    #if DEBUG
    static let baseURL = "https://api.smart.fun"//"https://test.washai.co"
    #else
    static let baseURL = "https://api.smart.fun"
    #endif
}

enum Chain: Int {
    case BASE = 8453
}
