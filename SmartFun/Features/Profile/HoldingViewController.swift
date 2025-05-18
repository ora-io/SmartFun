//
//  HoldingViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit
import SkeletonView

class HoldingViewController: SFBaseViewController {
    
    private var bLoading = false
    private var mySFHoldingList = Array<TokenItem>()    // section 1, smart.fun资产
    
    private lazy var tableView: UITableView = {
        let v = UITableView()
        v.showsVerticalScrollIndicator = false
        v.separatorStyle = .none
        v.delegate = self
        v.dataSource = self
        v.register(TokenCell.self, forCellReuseIdentifier: "token cell")
        v.isSkeletonable = true
        return v
    }()
    
    private var holdingAssets = Array<HoldingTokenModel>()    // section 0，通用数字资产如ora, usdc etc
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        if let walletAddr = PrivyManager.shared.embeddedWalletAddress() {
            Task {
                let assets = await TokenAssetService.shared.fetchAllTokenAssets(for: walletAddr)
                await MainActor.run {
                    self.holdingAssets = assets
                    self.tableView.reloadData()
                }
            }
        }
            
            // 先单独查主网ETH
//            TokenAssetService.shared.fetchRawTokenBalances(for: walletAddr, chain: .ethereum, bETH: true) { [weak self] result in
//                guard let self = self else { return }
//                switch result {
//                case .success(let arr):
//                    self.holdingAssets.append(contentsOf: arr)
//                case .failure(let error):
//                    print()
//                }
//                
//                
//                // 查主网其他
//                TokenAssetService.shared.fetchRawTokenBalances(for: walletAddr, chain: .ethereum, bETH: false) { [weak self] result in
//                    guard let self = self else { return }
//                    DispatchQueue.main.async {
//                        switch result {
//                        case .success(let arr):
//                            self.holdingAssets.append(contentsOf: arr)
//                            self.tableView.reloadData()
//                                
//                        case .failure(let error):
//                            self.view.makeToast(error.localizedDescription)
//                        }
//                    }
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
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
//        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
//            if let addr = PrivyManager.shared.embeddedWalletAddress() {
//                self.tableView.showAnimatedGradientSkeleton()
//                TokenManager.shared.fetchTokenList(pageSize: 100, creatorAddr: "0xD371D7ABDd7514cbF1C8fc06F26B73341bCCaa91") { [weak self] data, error in
//                    guard let self = self else { return }
//                    self.tableView.hideSkeleton()
//                    
//                    if error != nil {
//                        self.view.makeToast(error?.localizedDescription)
//                    } else {
//                        if let list = data?.items {
//                            
//                        }
//                    }
//                }
//            }
//        }
    }
    
    override func setupViews() {
        self.view.backgroundColor = .systemBackground
        
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.edges.equalTo(view.safeAreaLayoutGuide)
        }
    }
}

extension HoldingViewController: UITableViewDataSource, UITableViewDelegate {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 { return self.holdingAssets.count }
        return self.mySFHoldingList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "token cell", for: indexPath) as! TokenCell
        if indexPath.section == 0 {
            if indexPath.row < self.holdingAssets.count {
                let token = self.holdingAssets[indexPath.row]
                cell.updateCellWithHoldingToken(token)
            }
        }
        else {
            if indexPath.row < self.mySFHoldingList.count {
                let token = self.mySFHoldingList[indexPath.row]
                cell.updateCell(token)
            }
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return TokenCell.height
    }
}

extension HoldingViewController: SkeletonTableViewDataSource {
    
    func numSections(in collectionSkeletonView: UITableView) -> Int {
        return 1
    }
    
    func collectionSkeletonView(_ skeletonView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 10
    }
    
    func collectionSkeletonView(_ skeletonView: UITableView, cellIdentifierForRowAt indexPath: IndexPath) -> ReusableCellIdentifier {
        return "token cell"
    }
}
