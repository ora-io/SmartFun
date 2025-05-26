//
//  Utils.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-20.
//

import Foundation
import UIKit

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
}
