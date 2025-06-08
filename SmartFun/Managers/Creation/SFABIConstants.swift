//
//  SFABIConstants.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-06-07.
//


enum SFABIConstants {
    
    static let eip712_JSON = """
            [
              {
                "inputs": [],
                "name": "eip712Domain",
                "outputs": [
                  {
                    "internalType": "bytes1",
                    "name": "fields",
                    "type": "bytes1"
                  },
                  {
                    "internalType": "string",
                    "name": "name",
                    "type": "string"
                  },
                  {
                    "internalType": "string",
                    "name": "version",
                    "type": "string"
                  },
                  {
                    "internalType": "uint256",
                    "name": "chainId",
                    "type": "uint256"
                  },
                  {
                    "internalType": "address",
                    "name": "verifyingContract",
                    "type": "address"
                  },
                  {
                    "internalType": "bytes32",
                    "name": "salt",
                    "type": "bytes32"
                  },
                  {
                    "internalType": "uint256[]",
                    "name": "extensions",
                    "type": "uint256[]"
                  }
                ],
                "stateMutability": "view",
                "type": "function"
              },
              {
                "inputs": [
                  {
                    "internalType": "address",
                    "name": "owner",
                    "type": "address"
                  }
                ],
                "name": "nonces",
                "outputs": [
                  {
                    "internalType": "uint256",
                    "name": "",
                    "type": "uint256"
                  }
                ],
                "stateMutability": "view",
                "type": "function"
              }
            ]
            """
    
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
