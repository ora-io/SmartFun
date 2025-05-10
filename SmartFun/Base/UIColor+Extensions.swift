//
//  UIColor+Extensions.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-09.
//

import UIKit

extension UIColor {
    /// Create a UIColor from a hex string like "#FF3B30" or "FF3B30"
    /// - Parameters:
    ///   - hex: Hex color string, with or without leading #
    ///   - alpha: Optional alpha (default is 1.0)
    convenience init?(hex: String, alpha: CGFloat = 1.0) {
        var cleaned = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if cleaned.hasPrefix("#") {
            cleaned.removeFirst()
        }

        guard cleaned.count == 6 else {
            return nil
        }

        var rgbValue: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&rgbValue)

        let red = CGFloat((rgbValue & 0xFF0000) >> 16) / 255.0
        let green = CGFloat((rgbValue & 0x00FF00) >> 8) / 255.0
        let blue = CGFloat(rgbValue & 0x0000FF) / 255.0

        self.init(red: red, green: green, blue: blue, alpha: alpha)
    }
}
