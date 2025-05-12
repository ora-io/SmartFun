//
//  NetworkManager.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-12.
//

import Alamofire
import Foundation

class NetworkManager {
    static let shared = NetworkManager()
    
    private init() {}
    
    /// 通用请求方法
    func request<T: Decodable>(_ api: API, type: T.Type, completion: @escaping (Result<T, AFError>) -> Void) {
        AF.request(api.url, method: api.method, parameters: api.parameters)
            .validate()
            .responseDecodable(of: type) { response in
                completion(response.result)
            }
    }
}
