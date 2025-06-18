//
//  TokenTradingService.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-06-18.
//

import Web3
import Web3ContractABI
import Foundation

class TokenTradingService {
    private init() {}
    static let shared = TokenTradingService()
    private let contractAttr = SFContractAttrModel(chain: .base)
    
    /// Estimate token amount
    func estimateTokenAmount(tokenIn: String, amount: BigUInt) async throws -> EstimateTokenAmountResponse? {
        guard let contractAddress = try? EthereumAddress(hex: contractAttr.aiMemeFactoryProxy, eip55: false) else {
            throw NSError(domain: "Invalid contract address", code: -1)
        }
        guard let abiData = SFABIConstants.estimateTokenAmount_JSON.data(using: .utf8) else {
            throw NSError(domain: "Invalid ABI JSON", code: -10)
        }
        
        let args = EstimateTokenAmountConfig(tokenAddr: "0x0000000000000000000000000000000000000000", tokenIn: tokenIn, amountCollateral: amount)
        let web3 = Web3(rpcURL: contractAttr.baseRpcUrl)
        do {
            let contract = try web3.eth.Contract(json: abiData, abiKey: nil, address: contractAddress)
            return try await withCheckedThrowingContinuation { continuation in
                contract["estimateTokenAmount"]!(args).call { (result, error) in
                    if let error = error {
                        continuation.resume(throwing: error)
                    } else if let result = result {
                        let obj = EstimateTokenAmountResponse(from: result)
                        continuation.resume(returning: obj)
                    } else {
                        continuation.resume(throwing: NSError(domain: "No dadta returned", code: -2))
                    }
                }
            }
        } catch {
            throw error
        }
    }
    
    /// Estimate collateral amount
    func estimateCollateralAmount(tokenAddr: String, amount: BigUInt) async throws -> EstimateCollateralAmountResponse? {
        guard let contractAddress = try? EthereumAddress(hex: contractAttr.aiMemeFactoryProxy, eip55: false) else {
            throw NSError(domain: "Invalid contract address", code: -1)
        }
        guard let abiData = SFABIConstants.estimateCollateralAmount_JSON.data(using: .utf8) else {
            throw NSError(domain: "Invalid ABI JSON", code: -10)
        }
        
        let args = EstimateCollateralConfig(tokenAddr: tokenAddr, tokenAmount: amount)
        let web3 = Web3(rpcURL: contractAttr.baseRpcUrl)
        do {
            let contract = try web3.eth.Contract(json: abiData, abiKey: nil, address: contractAddress)
            return try await withCheckedThrowingContinuation { continuation in
                contract["estimateCollateralAmount"]!(args).call { (result, error) in
                    if let error = error {
                        continuation.resume(throwing: error)
                    } else if let result = result {
                        let obj = EstimateCollateralAmountResponse(from: result)
                        continuation.resume(returning: obj)
                    } else {
                        continuation.resume(throwing: NSError(domain: "No dadta returned", code: -2))
                    }
                }
            }
        } catch {
            throw error
        }
    }
}

