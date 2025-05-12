//
//  API.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-12.
//

import Foundation
import Alamofire

enum API {
    case getTokenDetail(address: String)
    case getTokenList(page: Int, pageSize: Int)
    
    var path: String {
        switch self {
        case .getTokenDetail(let address):
            return "/coin/\(address)"
        case .getTokenList:
            return "/coin"
        }
    }
    
    var method: HTTPMethod {
        switch self {
        case .getTokenDetail: return .get
        case .getTokenList: return .get
        }
    }
    
    var parameters: Parameters? {
        switch self {
        case .getTokenList(let page, let pageSize):
            return ["page": page, "page_size": pageSize]
        default:
            return nil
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
