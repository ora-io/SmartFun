//
//  SFABIConstants.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-06-07.
//


enum SFABIConstants {
    
    static let creationFee_JSON = """
        [
          {
            "constant": true,
            "inputs": [],
            "name": "creationFee",
            "outputs": [
              {
                "name": "",
                "type": "uint256"
              }
            ],
            "payable": false,
            "stateMutability": "view",
            "type": "function"
          }
        ]
        """
    
    static let getInitCode_JSON = """
        [
          {
            "name": "getInitCode",
            "type": "function",
            "inputs": [
              {
                "name": "_tokenConfig",
                "type": "tuple",
                "components": [
                  { "name": "name", "type": "string" },
                  { "name": "symbol", "type": "string" },
                  { "name": "ticker", "type": "string" },
                  { "name": "systemPrompt", "type": "string" },
                  { "name": "description", "type": "string" },
                  { "name": "ID", "type": "uint256" },
                  { "name": "creator", "type": "address" }
                ]
              }
            ],
            "outputs": [
              { "name": "", "type": "bytes" }
            ],
            "stateMutability": "view"
          }
        ]
        """
}
