//
//  TokenConstants.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-13.
//

enum TokenChain: Int {
    #if DEBUG
    case base = 84532
    #else
    case base = 8453
    #endif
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
#if DEBUG
        case .base: return "https://base-sepolia.g.alchemy.com/v2/Es8xxYV4E6G3III3hVkfgVA7f2zFoo3G"
#else
        case .base: return "https://base-mainnet.g.alchemy.com/v2/Es8xxYV4E6G3III3hVkfgVA7f2zFoo3G"
#endif            
        }
    }
}

enum TokenAttr {
    case eth
    case ora
    case usdc

    func address(for chain: TokenChain) -> String {
        switch (self, chain) {
            
#if DEBUG
        case (.ora, .ethereum): return  "0x33333333FEde34409Fb7f67c6585047E1F653333"
        case (.ora, .base): return "0xfCdb7D436faE3D330c408d1187eef1E9a5419a5A"
#else
        case (.ora, .ethereum): return  "0x33333333FEde34409Fb7f67c6585047E1F653333"
        case (.ora, .base): return "0x333333C465a19C85f85c6CfbED7B16b0B26E3333"
#endif
            
#if DEBUG
        case (.usdc, .ethereum): return "0xA0b86991c6218b36c1d19d4a2e9eb0ce3606eb48"
        case (.usdc, .base): return "0x0bEEF1022FEaFDDAb8BE4b2dC0f54033Aa1dE61B"
#else
        case (.usdc, .ethereum): return "0xA0b86991c6218b36c1d19d4a2e9eb0ce3606eb48"
        case (.usdc, .base): return "0x833589fcd6edb6e08f4c7c32d4f71b54bda02913"
#endif
            
        case (.eth, .ethereum): return "0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2"    // WETH
        case (.eth, .base): return "0x4200000000000000000000000000000000000006"    //WETH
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
