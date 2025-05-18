//
//  TokenConstants.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-13.
//

enum TokenChain: Int {
    case base = 8453
    case ethereum = 1
    
    var name: String {
        switch self {
        case .base: return "Base"
        case .ethereum: return "Ethereum"
        }
    }
    
    var alchemyRPC: String {
        switch self {
        case .ethereum: return "https://eth-mainnet.g.alchemy.com/v2/Es8xxYV4E6G3III3hVkfgVA7f2zFoo3G"
        case .base: return "https://base-mainnet.g.alchemy.com/v2/Es8xxYV4E6G3III3hVkfgVA7f2zFoo3G"
        }
    }
}

enum TokenAttr {
    case eth
    case ora
    case usdc

    func address(for chain: TokenChain) -> String {
        switch (self, chain) {
        case (.ora, .ethereum): return  "0x33333333FEde34409Fb7f67c6585047E1F653333"
        case (.ora, .base): return "0x333333C465a19C85f85c6CfbED7B16b0B26E3333"
            
        case (.usdc, .ethereum): return "0xA0b86991c6218b36c1d19d4a2e9eb0ce3606eb48"
        case (.usdc, .base): return "0x833589fcd6edb6e08f4c7c32d4f71b54bda02913"
            
        default:
            return "0xeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee"    // CoinGecko中ETH的假地址
        }
    }
    
    /// (name, symbol)
    func nameAndSymbol() -> (String, String) {
        switch (self) {
        case .ora: return  ("ORA", "ORA")
        case .usdc: return ("USDC", "USDC")
        case .eth: return ("Etherum", "ETH")
        }
    }
}
