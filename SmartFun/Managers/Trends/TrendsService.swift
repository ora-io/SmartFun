//
//  TrendsService.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-07-23.
//

class TrendsService {
    
    private init() {}
    static let shared = TrendsService()
    
    func fetchGlobalNews(page: Int, pageSize: Int, completion: @escaping ([GlobalNewsModel]?, Error?) -> Void) {
        NetworkManager.shared.request(.getNews(page: page, pageSize: pageSize), type: ResponseObj<GlobalNewsResponseObject>.self) { result in
            switch result {
            case .success(let response):
                completion(response.data.items, nil)
            case .failure(let error):
                completion(nil, error)
            }
        }
    }
    
    func fetchTwitterList(page: Int, pageSize: Int, completion: @escaping ([GlobalNewsModel]?, Error?) -> Void) {
        NetworkManager.shared.request(.getXList(page: page, pageSize: pageSize), type: ResponseObj<GlobalNewsResponseObject>.self) { result in
            switch result {
            case .success(let response):
                completion(response.data.items, nil)
            case .failure(let error):
                completion(nil, error)
            }
        }
    }
}

struct GlobalNewsResponseObject: Decodable {
    let items: [GlobalNewsModel]?
}


struct GlobalNewsModel: Decodable {
    let trend_id: String?
    let title: String?
    let href: String?
    let image: String?
    let description: String?
    let content: String?
}
