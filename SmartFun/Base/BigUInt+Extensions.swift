//
//  BigUInt+Extensions.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-19.
//

import BigInt
import Foundation

extension BigUInt {
    func toHexString() -> String {
        String(self, radix: 16)
    }

    init?(_ string: String, decimals: Int) {
        guard let decimal = Decimal(string: string) else { return nil }

        let scaling = NSDecimalNumber(decimal: pow(10 as Decimal, decimals))
        let scaledDecimal = NSDecimalNumber(decimal: decimal).multiplying(by: scaling)
        let rounded = scaledDecimal.rounding(accordingToBehavior: nil)

//        self.init(rounded.stringValue) // 默认为十进制
        guard let value = try? BigUInt(rounded.stringValue) else { return nil }
        self = value
    }
}
