//
//  SFUserManager.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-19.
//

import Foundation
import PrivySDK

/// 原本用于与后端通信请求JWT，后改变了验证方式（直接使用Privy的AccessToken），所以没用了
class SFUserManager {
    static let shared = SFUserManager()
    private init() {}
    
    var sfJWT: SFJWTResult?
    
    /// 拉取需要签名的字符串
//    func fetchSignContent(address: String, completion: @escaping (SFJWTResult?, Error?) -> Void) {
//        NetworkManager.shared.request(.getSignContent(address: address),
//                                      type: ResponseObj<SFGetSignContentResult>.self) { result in
//            switch result {
//            case .success(let obj):
//                Task {
//                    let signed = await self.signMessage(obj.data.sign)
//                    if let signed = signed {
//                        print("signature: \(signed)")
//                        self.fetchJWT(addr: address, msg: obj.data.sign, signature: signed) { jwt, error in
//                            if jwt != nil {
//                                self.sfJWT = jwt
//                                KeychainHelper.shared.saveToken(jwt!.access_token)
//                                completion(jwt, nil)
//                            }
//                            else {
//                                completion(nil, error)
//                            }
//                        }
//                    }
//                }
//                
//            case .failure(let error):
//                print()
//            }
//        }
//    }
    
    /// 使用privy签名并请求JWT
//    func signMessage(_ message: String) async -> String? {
//        do {
//            let result = try await PrivyManager.shared.signMessage(message)
//            return result
//        } catch {
//            print("Sign failed: \(error.localizedDescription)")
//            return nil
//        }
//    }
    
//    func fetchJWT(addr: String, msg: String, signature: String, completion: @escaping (SFJWTResult?, Error?) -> Void) {
//        NetworkManager.shared.request(.postJWT(address: addr, message: msg, signature: signature),
//                                      type: ResponseObj<SFJWTResult>.self) { result in
//            switch result {
//            case .success(let obj):
//                completion(obj.data, nil)
//            case .failure(let error):
//                completion(nil, error)
//            }
//        }
//    }
}

struct SFGetSignContentResult: Decodable {
    var sign: String
}

struct SFJWTResult: Decodable {
    var access_token: String
    var token_type: String
}
