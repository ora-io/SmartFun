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
    
    func request<T: Decodable>(_ api: API, type: ResponseObj<T>.Type, completion: @escaping (Result<ResponseObj<T>, Error>) -> Void) {
        print("request: \(api.url) \n \(api.parameters)")
        
        AF.request(api.url, method: api.method, parameters: api.parameters)
            .validate()
            .responseData { rawResponse in
                if let data = rawResponse.data,
                   let jsonString = String(data: data, encoding: .utf8) {
                    #if DEBUG
                    print("📦 Raw JSON:\n\(jsonString)")
                    #endif
                }
            }
            .responseDecodable(of: ResponseObj<T>.self) { response in
                switch response.result {
                case .success(let parsed):
                    if parsed.code == 200 {
                        completion(.success(parsed))
                    } else {
                        let error = NSError(domain: "API", code: parsed.code, userInfo: [
                            NSLocalizedDescriptionKey: parsed.message
                        ])
                        completion(.failure(error))
                    }
                case .failure(let error):
                    if let data = response.data, let rawJSON = String(data: data, encoding: .utf8) {
                        print("❌ Decode error, raw data:\n\(rawJSON)")
                    }
                    completion(.failure(error))
                }
            }
    }
    
    /// 通用请求方法
//    func request<T: Decodable>(_ api: API, type: T.Type, completion: @escaping (Result<T, AFError>) -> Void) {
//        print("requeset: \(api.url) \n \(api.parameters)")
//        AF.request(api.url, method: api.method, parameters: api.parameters)
//            .validate()
//            .responseData { rawResponse in
//                if let data = rawResponse.data,
//                   let jsonString = String(data: data, encoding: .utf8) {
//                    #if DEBUG
//                    print("📦 Raw JSON:\n\(jsonString)")
//                    #endif
//                }
//            }
//            .responseDecodable(of: type) { response in
//                completion(response.result)
//            }
//    }
}

