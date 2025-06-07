//
//  TokenInitCodeConfig.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-06-07.
//

import Web3
import Web3ContractABI

/// Token配置结构体
struct TokenInitCodeConfig: ABIEncodable {
    let name: String
    let symbol: String
    let ticker: String
    let systemPrompt: String
    let description: String
    let ID: String
    let creator: String
    
    func abiEncode(dynamic: Bool) -> String? {
        do {
            // 将 ID 转换为 uint256
            let idValue: BigUInt
            if ID.hasPrefix("0x") {
                let hexString = String(ID.dropFirst(2))
                idValue = BigUInt(hexString, radix: 16) ?? BigUInt(0)
            } else {
                idValue = BigUInt(ID, radix: 16) ?? BigUInt(0)
            }
            
            // 创建 SolidityTuple
            let tuple = SolidityTuple(
                .string(name),
                .string(symbol),
                .string(ticker),
                .string(systemPrompt),
                .string(description),
                .uint(idValue),
                .address(try EthereumAddress(hex: creator, eip55: false))
            )
            
            // 使用 tuple 的 abiEncode 方法
            let encoded = tuple.abiEncode(dynamic: true)
            return encoded
        } catch {
            print("ABI encoding error: \(error)")
            return nil
        }
    }
}
