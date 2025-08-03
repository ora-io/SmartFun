//
//  Utils.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-20.
//

import Foundation
import UIKit
import BigInt

func DLog(_ message: @autoclosure () -> Any, file: String = #file, line: Int = #line) {
    #if DEBUG
    print("[\(file.components(separatedBy: "/").last ?? ""):\(line)] \(message())")
    #endif
}

class Utils {
    static func startProcessingAnimation(on button: UIButton) -> Timer {
        var dotCount = 0
        let timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
            dotCount = (dotCount + 1) % 4
            let dots = String(repeating: ".", count: dotCount)
            button.setTitle("Processing\(dots)", for: .normal)
        }
        return timer
    }
    
    static func formatTimestamp(_ timestamp: Double, format: String = "yyyy-MM-dd") -> String {
        let date = Date(timeIntervalSince1970: timestamp)
        let formatter = DateFormatter()
        formatter.dateFormat = format
//        formatter.timeZone = TimeZone.current  // 或 TimeZone(abbreviation: "UTC") 视需要而定
        return formatter.string(from: date)
    }
    
    static func amountToWei(_ amount: Double, decimals: Int = 18) -> BigUInt? {
        guard amount >= 0 else { return nil }
        
        // 使用字符串格式化来避免浮点精度问题
        let formatter = NumberFormatter()
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = decimals
        formatter.usesGroupingSeparator = false
        
        guard let amountString = formatter.string(from: NSNumber(value: amount)) else {
            return nil
        }
        
        // 处理小数点
        let components = amountString.components(separatedBy: ".")
        let integerPart = components[0]
        let decimalPart = components.count > 1 ? components[1] : ""
        
        // 补齐小数位数
        let paddedDecimalPart = decimalPart.padding(toLength: decimals, withPad: "0", startingAt: 0)
        
        // 组合整数和小数部分
        let weiString = integerPart + paddedDecimalPart
        
        // 移除前导零，但保留至少一个零
        let trimmedWeiString = weiString.replacingOccurrences(of: "^0+", with: "", options: .regularExpression)
        let finalWeiString = trimmedWeiString.isEmpty ? "0" : trimmedWeiString
        
        return BigUInt(finalWeiString)
    }
    
}
