//
//  API.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-12.
//

import Foundation
import Alamofire

enum API {
    case getTokenDetail(address: String, chainId: Int)
    case getTokenList(chainId: Int, page: Int, pageSize: Int, creatorAddr: String?)
    case searchToken(keyword: String)
    case getRecList(page: Int, pageSize: Int, recType: TokenManager.TokenRecType)
    case getTokenHoldersCount(address: String, chainId: Int)
    case getCoinMartketHolders(address: String, chainId: Int=8453, limit: Int = 500)    // 指定代币的所有持有者
    case getUserHoldingList(address: String, chainId: Int, page: Int = 1, pageSize: Int = 100)
    case getUserCreatedList(chainId: Int)
    case getSignContent(address: String)
    case postJWT(address: String, message: String, signature: String)
    case getKLine(address: String, chainId: Int, interval: String = "1h")
    case postGetSalt(chainId: Int = 8453, initCodeHash: String)
    case postCoinCreate(chainId: Int, hash: String, media_type: String = "image/jpg", name: String, symbol: String, description: String)
    case getCheckCoinExist(chainId: Int, hash: String)
    case getCoinPosition(chainId: Int, tokenAddress: String)
    case getNews(page: Int, pageSize: Int)
    case getXList(page: Int, pageSize: Int)
    case getXTokens(ids: [String])
    case createCoinByNews(urlStr: String)
    
    var path: String {
        switch self {
        case .getTokenDetail(let address, let chainId):
            return "/coin/\(address)?chain_id=\(chainId)"
        case .getTokenList(let chainId, let page, let pageSize, let creator):
            if creator == nil {
                return "/coin/?chain_id=\(chainId)&page=\(page)&page_size=\(pageSize)"
            }
            return "/coin/?chain_id=\(chainId)&page=\(page)&page_size=\(pageSize)&creator=\(creator!)"
        case .searchToken(_):
            return "/coin"
        case .getTokenHoldersCount(let address, let chainId):
            return "/coin/\(address)/holders/count?chain_id=\(chainId)"
        case .getRecList(_, _, _):
            return "/coin"
        case .getCoinMartketHolders(_, _, _):
            return "/coin/market/holds"
        case .getUserHoldingList(let address, let chainId, let page, let pageSize):
            return "/profile/token/holdings?user_address=\(address)&chain_id=\(chainId)&page=\(page)&page_size=\(pageSize)"
        case .getUserCreatedList(_):
            return "/user/creator"
        case .getSignContent(let addr):
            return "/sign/\(addr)"
        
        case .postJWT(_, _, _):
            return "/token"
            
        case .getKLine(let addr, let chainId, let interval):
            return "/ohlcv/\(addr)?chain_id=\(chainId)&interval=\(interval)"
            
        case .postGetSalt(let chainId, _):
            return "/coin/create2/get_salt?chain_id=\(chainId)"
            
        case .postCoinCreate(let chainId, _, _, _, _, _):
            return "/coin/create?chain_id=\(chainId)"
            
        case .getCheckCoinExist(let chainId, let tokenAddress):
            return "/coin/check_coin_exist?chain_id=\(chainId)&hash=\(tokenAddress)"
            
        case .getCoinPosition(let chainId, let tokenAddress):
            return "/coin/position/count?chainId=\(chainId)&token_address=\(tokenAddress)"
            
        case .getNews(let page, let pageSize):
            return "/trends/news?page=\(page)&page_size=\(pageSize)"
            
        case .createCoinByNews(let urlStr):
            return "/trends/create_coin"
            
        case .getXList(let page, let pageSize):
            return "/trends/x?page=\(page)&page_size=\(pageSize)"
            
        case .getXTokens(let ids):
            return "/trends/tokens"
        }
    }
    
    var method: HTTPMethod {
        switch self {
        case .getTokenDetail, .getTokenList, .searchToken, .getRecList, .getCoinMartketHolders,
                .getUserHoldingList, .getUserCreatedList,
                .getSignContent,
                .getKLine,
                .getCheckCoinExist,
                .getTokenHoldersCount,
                .getCoinPosition,
                .getNews, .getXList, .getXTokens
            : return .get
        case .postJWT, .postGetSalt, .postCoinCreate, .createCoinByNews:
            return .post
        }
    }
    
    var parameters: Parameters? {
        switch self {
        case .getTokenList(let chainId, let page, let pageSize, let creatorAddr):
//            if creatorAddr != nil { return ["chain_id": chainId, "page": page, "page_size": pageSize, "creator": creatorAddr] }
            if creatorAddr != nil { return nil }
            return ["chain_id": chainId, "page": page, "page_size": pageSize]
        case .getTokenDetail(_, _):
            return [:]
        case .getTokenHoldersCount(_, _):
            return [:]
        case .searchToken(let keyword):
            return ["search": keyword]
        case .getRecList(let page, let pageSize, let recType):
            if recType == .marketcap { return ["page": page, "page_size": pageSize, "market_cap": "-1"] }
            else { return ["page": page, "page_size": pageSize, "trade_count": "-1"] }
        case .getCoinMartketHolders(let address, let chainId, let limit):
            return ["address": address, "chain_id": chainId, "limit": limit]
        case .getUserHoldingList(let address, let chainId, let page, let pageSize):
            return ["address": address, "chain_id": chainId, "page": page, "page_size": pageSize]
        case .getUserCreatedList(let chainId):
            return ["chain_id": chainId]
        case .getSignContent(let address):
            return ["address": address]
            
        case .postJWT(let address, let message, let signature):
            return ["address": address, "message": message, "signature": signature]
            
        case .getKLine(let address, let chainId, let interval):
            return [:]
            
        case .postGetSalt(_, let codeHash):
            return ["init_code_hash": codeHash]
            
        case .postCoinCreate(let chainId, let hash, let media_type, let name, let symbol, let description):
            return ["chain_id": chainId, "hash": hash, "media_type": media_type, "name": name, "symbol": symbol, "description": description]
            
        case .getCheckCoinExist(let chainId, let tokenAddress):
            return ["chain_id": chainId, "hash": tokenAddress]
            
        case .getCoinPosition(_, _):
            return [:]
            
        case .createCoinByNews(let urlStr):
            return ["url": urlStr]
            
        case .getNews(_, _), .getXList(_, _):
            return [:]
            
        case .getXTokens(let ids):
            return ["trend_ids": ids]
        }
    }
    
    var url: String {
        return Environment.baseURL + path
    }
}

enum Environment {
    #if DEBUG
    static let baseURL = "https://dev.api.smart.fun/v2"//"https://test.washai.co/v2"
    #else
    static let baseURL = "https://v2.api.smart.fun/v2"
    #endif
}
