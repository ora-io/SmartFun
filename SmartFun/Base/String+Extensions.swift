//
//  String+Extensions.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-13.
//

import Foundation
import BigInt

extension String {
    func stripHexPrefix() -> String {
        hasPrefix("0x") ? String(dropFirst(2)) : self
    }
    
    func convertTokenHexToDecimal(decimals: Int = 18, precision: Int = 6) -> String? {
        let hexStr = self.stripHexPrefix()
        guard let bigInt = BigUInt(hexStr, radix: 16) else { return nil }

        let base = pow(10.0, decimals)
        let balanceDecimal = Decimal(string: bigInt.description) ?? 0
        let result = balanceDecimal / base
        
        // 自动移除尾部多余 0 的格式器
        let formatter = NumberFormatter()
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = precision
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = false

        return formatter.string(for: result)
    }
    
    func formatTokenAmount(_ amount: BigUInt, decimals: Int = 18, maxFractionDigits: Int = 4) -> String {
        let divisor = pow(10.0, Double(decimals))
        guard let doubleValue = Double(amount.description) else { return "0" }

        let value = doubleValue / divisor

        let formatter = NumberFormatter()
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = maxFractionDigits
//        formatter.numberStyle = .decimal

        return formatter.string(for: value) ?? "0"
    }
    
    var isValidEmail: Bool {
        guard !self.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return false
        }
        let pattern = #"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#
        let regex = try! NSRegularExpression(pattern: pattern, options: [])
        let range = NSRange(location: 0, length: self.utf16.count)
        return regex.firstMatch(in: self, range: range) != nil
    }

    func leftPadded(to length: Int) -> String {
        let padding = String(repeating: "0", count: max(0, length - self.count))
        return padding + self
    }
    
    /// 截取指定位数的浮点数
    ///  - Parameters
    ///    - maxDecimalPlaces: 小数点后保留的位数
    func truncateDecimal(maxDecimalPlaces: Int = 4) -> String {
        guard let dotIndex = self.firstIndex(of: ".") else {
            return self // 没有小数点，直接返回
        }

        let integerPart = self[..<dotIndex]
        let decimalStart = self.index(after: dotIndex)
        let decimalPart = self[decimalStart...]

        let truncatedDecimal = decimalPart.prefix(maxDecimalPlaces)

        return "\(integerPart).\(truncatedDecimal)"
    }
}

extension String {
    /// 格式化为价格：保留最多四位小数，极小值特殊处理
    func formattedPrice() -> String {
        guard let value = Decimal(string: self), value > 0 else { return "0" }

            // 正常保留 4 位小数
        if value >= Decimal(0.0001) {
//            return value.formatted(maxDecimal: 4)
            return value.rounded(scale: 4)
        } else {
            // 处理非常小的数值：0.00000009 -> 0.0₇9
            let str = self.replacingOccurrences(of: "0.", with: "")
            if let firstNonZero = str.firstIndex(where: { $0 != "0" }) {
                let zeroCount = str.distance(from: str.startIndex, to: firstNonZero)

                // 生成下标数字（₀ - ₉）
                let subscriptDigits = ["₀","₁","₂","₃","₄","₅","₆","₇","₈","₉"]
                let subscriptText = String(zeroCount)
                    .compactMap { subscriptDigits[Int(String($0)) ?? 0] }
                    .joined()

                // 取最多4位有效数字
                let remaining = String(str[firstNonZero...])
                let trimmed = String(remaining.prefix(4))

                return "0.0\(subscriptText)\(trimmed)"
            } else {
                return "0"
            }
        }
    }

    /// 市值格式化：k, m, b, t 单位，一位小数
    func formattedMarketCap() -> String {
        guard let value = Decimal(string: self) else { return "0" }

        let thresholds: [(Decimal, String)] = [
            (1_000_000_000_000, "t"),
            (1_000_000_000, "b"),
            (1_000_000, "m"),
            (1_000, "k")
        ]

        for (threshold, suffix) in thresholds {
            if value >= threshold {
                let scaled = (value / threshold).rounded(scale: 1)
                return "\(scaled)\(suffix)"
            }
        }

        return value.formatted(maxDecimal: 0)
    }
}

// MARK: - Decimal 辅助方法
extension Decimal {
    func formatted(maxDecimal: Int) -> String {
        let formatter = NumberFormatter()
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = maxDecimal
        formatter.minimumIntegerDigits = 1
        formatter.numberStyle = .decimal
        return formatter.string(for: self) ?? "\(self)"
    }

    func rounded(scale: Int, mode: NSDecimalNumber.RoundingMode = .down) -> String {
        var value = self
        var result = Decimal()
        NSDecimalRound(&result, &value, scale, mode)
        return result.formatted(maxDecimal: scale)
    }
}
