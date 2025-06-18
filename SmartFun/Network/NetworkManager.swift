//
//  NetworkManager.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-12.
//

import Alamofire
import Foundation
import UIKit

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
//        if let token = SFUserManager.shared.sfJWT?.access_token {
//            headers.add(name: "Authorization", value: "Bearer \(token)")
//        }
        // 使用privy token
        if let token = PrivyManager.shared.privyAccessToken {
            headers.add(name: "Authorization", value: "Bearer \(token)")
        }
        if let addr = PrivyManager.shared.privyWalletAddress {
            headers.add(name: "Wallet-Address", value: addr)
        }
        
        var urlStr = api.url
//        if case .postGetSalt = api {
//#if DEBUG
//            urlStr = "https://api.smart.fun\(api.path)"//"https://test.washai.co\(api.path)"
//#endif
//        }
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
    
    func uploadImage<T: Decodable>(
        _ api: API,
        image: UIImage,
        imageKey: String = "file",  // 后端字段名，默认叫 file
        type: ResponseObj<T>.Type,
        completion: @escaping (Result<ResponseObj<T>, Error>) -> Void
    ) {
//        guard let imageData = image.pngData() else {
        guard let imageData = image.jpegData(compressionQuality: 0.75) else {
            let error = NSError(domain: "Upload", code: -1, userInfo: [NSLocalizedDescriptionKey: "无法获取图片数据"])
            completion(.failure(error))
            return
        }
        
        var headers = HTTPHeaders()
        if let token = PrivyManager.shared.privyAccessToken {
            headers.add(name: "Authorization", value: "Bearer \(token)")
        }
        if let addr = PrivyManager.shared.privyWalletAddress {
            headers.add(name: "Wallet-Address", value: addr)
        }
        
        let urlStr = api.url
        
        AF.upload(multipartFormData: { formData in
            // 1. 添加图片
            formData.append(imageData, withName: imageKey, fileName: "image.jpg", mimeType: "image/jpeg")
            
            // 2. 添加额外参数（如 chain_id）
            api.parameters?.forEach { key, value in
                if let stringData = "\(value)".data(using: .utf8) {
                    formData.append(stringData, withName: key)
                    print("params: \(key): \(value)")
                }
            }
        }, to: urlStr, method: api.method, headers: headers)
        .validate()
        .responseData { rawResponse in
            if let data = rawResponse.data,
               let jsonString = String(data: data, encoding: .utf8) {
#if DEBUG
                print("📤 Upload URL: \(urlStr)")
                print("📦 Upload Response Raw:\n\(jsonString)")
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
                    print("❌ Upload decode error, raw data:\n\(rawJSON)")
                }
                completion(.failure(error))
            }
        }
    }
}

