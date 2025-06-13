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
        
        let encoding: ParameterEncoding = {
            switch api.method {
            case .get:
                return URLEncoding.default
            default:
                return JSONEncoding.default
            }
        }()
        
        var headers = HTTPHeaders()
        if let token = SFUserManager.shared.sfJWT?.access_token {
            headers.add(name: "Authorization", value: "Bearer \(token)")
        }
        
        var urlStr = api.url
        if case .postGetSalt = api {
#if DEBUG
            urlStr = "https://api.smart.fun\(api.path)"//"https://test.washai.co\(api.path)"
#endif
        }
        AF.request(urlStr, method: api.method, parameters: api.parameters, encoding: encoding, headers: headers)
            .validate()
            .responseData { rawResponse in
                if let data = rawResponse.data,
                   let jsonString = String(data: data, encoding: .utf8) {
                    #if DEBUG
                    print("request url: \(urlStr)")
                    if let body = rawResponse.request?.httpBody, let str = String(data: body, encoding: .utf8) {
                        print("body: \(str)")
                    }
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
}

