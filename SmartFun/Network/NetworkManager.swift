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
        print("requeset: \(api.url) \n \(api.parameters)")
        AF.request(api.url, method: api.method, parameters: api.parameters)
            .validate()
            .responseData { rawResponse in
                if let data = rawResponse.data,
                   let jsonString = String(data: data, encoding: .utf8) {
                    #if DEBUG
//                    print("📦 Raw JSON:\n\(jsonString)")
                    #endif
                }
            }
            .responseDecodable(of: type) { response in
                completion(response.result)
            }
    }
}
