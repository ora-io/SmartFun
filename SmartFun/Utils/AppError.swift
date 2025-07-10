//
//  AppError.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-07-10.
//

enum AppError: Error {
    case networkError(code: Int)
    case transactionFailed(reason: String)
    
    case invalidABIJson(code: Int = 10000)
    
    /// 解析privy返回的tx时出错，privy返回JSON格式的字符串，需要手动解析
    case parsingPrivyTxFailed(coid: Int = 10100)
    
    case parsingResultFailed
    
    case unknown
    
    var localizedDescription: String {
        switch self {
        case .invalidABIJson:
            return "Invalid ABI JSON"
        case .networkError(let code):
            return "网络错误（代码：\(code)）"
        case .transactionFailed(let reason):
            return "交易失败：\(reason)"
        case .parsingResultFailed:
            return "数据解析失败"
        case .parsingPrivyTxFailed:
            return "Failed to parse tx"
        case .unknown:
            return "未知错误"
        }
    }
}
