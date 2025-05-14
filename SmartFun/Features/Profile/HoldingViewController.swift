//
//  HoldingViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit

class HoldingViewController: SFBaseViewController {
    
    private var bLoading = false
    
    private var tableView: UITableView = {
        let v = UITableView()
        v.showsVerticalScrollIndicator = false
        v.register(TokenCell.self, forCellReuseIdentifier: "holding token cell")
        return v
    }()
    
    private var holdingAssets = Array<HoldingTokenModel>()
    
    override func viewDidLoad() {
        super.viewDidLoad()
//        if let walletAddr = PrivyManager.shared.embeddedWalletAddress() {
//            TokenAssetService.shared.fetchRawTokenBalances(for: walletAddr, bETH: false) { [weak self] result in
//                guard let self = self else { return }
//                switch result {
//                case .success(let obj):
//                    print(obj)
//                    
//                case .failure(let error):
//                    self.view.makeToast(error.localizedDescription)
//                }
//            }
//        }
        
  
//        if let user = PrivyManager.shared.privyUser {
//            if let walletAddr = PrivyManager.shared.embeddedWalletAddress() {
//                
//                // 先单独查ETH
//                TokenAssetService.shared.fetchRawTokenBalances(for: walletAddr, bETH: true) { [weak self] result in
//                    guard let self = self else { return }
//                    switch result {
//                    case .success(let obj):
//                        self.holdingAssets.append(obj[0])
//                        
//                        // 再查其他合约
//                        TokenAssetService.shared.fetchRawTokenBalances(for: walletAddr, bETH: false) { [weak self] result in
//                            guard let self = self else { return }
//                            switch result {
//                            case .success(let obj):
//                                for tmp in obj {
//                                    self.holdingAssets.append(tmp)
//                                }
//                                print(self.holdingAssets)
//                                
//                            case .failure(let error):
//                                self.view.makeToast(error.localizedDescription)
//                            }
//                        }
//                        
//                    case .failure(let error):
//                        self.view.makeToast(error.localizedDescription)
//                    }
//                }
//            }
//        }
        
        
    }
    
    override func setupViews() {
        self.view.backgroundColor = .systemBackground
        
        tableView.delegate = self
        tableView.dataSource = self
        view.addSubview(tableView)
        
        tableView.snp.makeConstraints { make in
            make.edges.equalTo(view.safeAreaLayoutGuide)
        }
    }
}

extension HoldingViewController: UITableViewDataSource, UITableViewDelegate {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 20
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "holding token cell", for: indexPath) as! TokenCell
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return TokenCell.height
    }
}
