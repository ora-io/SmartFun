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
    case getTokenList(page: Int, pageSize: Int)
    case searchToken(keyword: String)
    
    var path: String {
        switch self {
        case .getTokenDetail(let address, let chainId):
            return "/coin/\(address)"
        case .getTokenList:
            return "/coin"
        case .searchToken(let keyword):
            return "/coin"
        }
    }
    
    var method: HTTPMethod {
        switch self {
        case .getTokenDetail, .getTokenList, .searchToken: return .get
        }
    }
    
    var parameters: Parameters? {
        switch self {
        case .getTokenList(let page, let pageSize):
            return ["page": page, "page_size": pageSize]
        case .getTokenDetail(let address, let chainId):
            return ["address": address, "chain_id": chainId]
        case .searchToken(let keyword):
            return ["search": keyword]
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
