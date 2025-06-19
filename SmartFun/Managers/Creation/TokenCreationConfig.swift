//
//  TokenCreationConfig.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-06-08.
//

import Web3
import Web3ContractABI
import Foundation
import BigInt

struct ApproveConfig: ABIEncodable {
    let spender: String
    let amount: BigUInt
    
    func abiEncode(dynamic: Bool) -> String? {
        do {
            let spenderAddress = try EthereumAddress(hex: spender, eip55: false)
            let args = SolidityTuple(
                    .address(spenderAddress),
                    .uint(amount)
                    )
                
                return args.abiEncode(dynamic: dynamic)
            } catch {
                print("Approve ABI encoding error: \(error)")
                return nil
        }
    }
}

struct TokenCreationConfigWithPermit: ABIEncodable {
    let name: String
    let symbol: String
    let ticker: String
    let systemPrompt: String
    let description: String
    let ID: String
    let creator: String
    
    let permitDeadline: BigUInt
    let v: UInt8
    let r: Data
    let s: Data
    let salt: String
    
    let tokenIn: String
    let tokenInAmount: BigUInt
    
    func abiEncode(dynamic: Bool) -> String? {
        do {
            let hexString = String(ID.dropFirst(2))
            let idValue = BigUInt(hexString, radix: 16) ?? BigUInt(0)
            let creatorAddr = try EthereumAddress(hex: creator, eip55: false)
            let tokenInAddr = try EthereumAddress(hex: tokenIn, eip55: false)
            
            let tokenConfigWrapped: SolidityWrappedValue = .tuple(
                .string(name),
                .string(symbol),
                .string(ticker),
                .string(systemPrompt),
                .string(description),
                .uint(idValue),
                .address(creatorAddr)
            )
            let saltBytes = try salt.hexToBytes32()

            let fullArgs = SolidityTuple(
                tokenConfigWrapped,
                .address(tokenInAddr),
                .uint(tokenInAmount),
                .uint(permitDeadline),
                .uint(v),
                .fixedBytes(r),
                .fixedBytes(s),
                .fixedBytes(saltBytes)
            )
            
            let encoded = fullArgs.abiEncode(dynamic: true)
            return encoded
            
        } catch {
            print("Creation ABI encoding error: \(error)")
            return nil
        }
    }
}

/// Approve
struct TokenCreationConfig: ABIEncodable {
    let name: String
    let symbol: String
    let ticker: String
    let systemPrompt: String
    let description: String
    let ID: String
    let creator: String
    
    let tokenIn: String
    let tokenInAmount: BigUInt
    let salt: String

    func abiEncode(dynamic: Bool) -> String? {
        do {
            let hexString = String(ID.dropFirst(2))
            let idValue = BigUInt(hexString, radix: 16) ?? BigUInt(0)
            let creatorAddr = try EthereumAddress(hex: creator, eip55: false)
            let tokenInAddr = try EthereumAddress(hex: tokenIn, eip55: false)
            
            let tokenConfigWrapped: SolidityWrappedValue = .tuple(
                .string(name),
                .string(symbol),
                .string(ticker),
                .string(systemPrompt),
                .string(description),
                .uint(idValue),
                .address(creatorAddr)
            )
            let saltBytes = try salt.hexToBytes32()

            let fullArgs = SolidityTuple(
                tokenConfigWrapped,
                .address(tokenInAddr),
                .uint(tokenInAmount),
                .fixedBytes(saltBytes)
            )
            let encoded = fullArgs.abiEncode(dynamic: true)
            return encoded
            
        } catch {
            print("Creation ABI encoding error: \(error)")
            return nil
        }
    }
}

/*
 * 从合约estimateTokenAmount中获得tokenAmountMin
 * collateralAmount
 */
struct TokenCreationAndBuyConfig: ABIEncodable {
    let name: String
    let symbol: String
    let ticker: String
    let systemPrompt: String
    let description: String
    let ID: String
    let creator: String
    let tokenAmountMin: BigUInt
    let collateralAmount: BigUInt
    let tokenIn: String
    let tokenInAmount: BigUInt
    let salt: String

    func abiEncode(dynamic: Bool) -> String? {
        do {
            let hexString = String(ID.dropFirst(2))
            let idValue = BigUInt(hexString, radix: 16) ?? BigUInt(0)
            let creatorAddr = try EthereumAddress(hex: creator, eip55: false)
            let tokenInAddr = try EthereumAddress(hex: tokenIn, eip55: false)
            
            let tokenConfigWrapped: SolidityWrappedValue = .tuple(
                .string(name),
                .string(symbol),
                .string(ticker),
                .string(systemPrompt),
                .string(description),
                .uint(idValue),
                .address(creatorAddr)
            )
            let saltBytes = try salt.hexToBytes32()

            let fullArgs = SolidityTuple(
                tokenConfigWrapped,
                .uint(tokenAmountMin),
                .uint(collateralAmount),
                .address(tokenInAddr),
                .uint(tokenInAmount),
                .fixedBytes(saltBytes)
            )
            let encoded = fullArgs.abiEncode(dynamic: true)
            return encoded
            
        } catch {
            print("Creation ABI encoding error: \(error)")
            return nil
        }
    }
}


extension String {
    func hexToBytes32() throws -> Data {
        let hexOnly = self.components(separatedBy: "=>").first!.stripHexPrefix().trimmingCharacters(in: .whitespaces)
        
        let data = Data(hex: hexOnly)

        var padded = Data(repeating: 0, count: 32)
        padded.replaceSubrange((32 - data.count)..<32, with: data)
        return padded
    }
}
