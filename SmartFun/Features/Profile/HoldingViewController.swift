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
        
//        if let walletAddr = PrivyManager.shared.embeddedWalletAddress() {
            Task {
                
                if let walletAddr = await PrivyManager.shared.embeddedWalletAddress() {
                    
                    
                    let assets = await TokenAssetService.shared.fetchAllTokenAssets(for: walletAddr)
                    self.holdingAssets = assets
                    var baseAddressList = Array<String>()
                    var ethAddressList = Array<String>()
                    //                var hasETH = false
                    
                    for token in assets {
                        //                    if token.tokenAttr == .eth {
                        //                        hasETH = true  // 标记需要额外查 ETH 价格
                        //                        continue
                        //                    }
                        if token.chain == .base {
                            if let addr = token.tokenAttr?.address(for: .base) {
                                baseAddressList.append(addr)
                            }
                        } else {
                            if let addr = token.tokenAttr?.address(for: .ethereum) {
                                ethAddressList.append(addr)
                            }
                        }
                    }
                    
                    let basePrices = await TokenAssetService.shared.fetchDexScreenerPrices(for: baseAddressList, chain: "base")
                    let ethPrices = await TokenAssetService.shared.fetchDexScreenerPrices(for: ethAddressList, chain: "ethereum")
                    //                let basePrices = await TokenAssetService.shared.fetchPrices(for: baseAddressList, chain: .base)
                    //                let ethPrices = await TokenAssetService.shared.fetchPrices(for: ethAddressList, chain: .ethereum)
                    //                let ethPrice = hasETH ? await TokenAssetService.shared.fetchNativeETHPrice() : nil
                    
                    print(basePrices)
                    print(ethPrices)
                    //                print(ethPrice)
                    
                    
                    let (baseMap, ethMap) = (basePrices, ethPrices)
                    
                    // 更新资产价格
                    for asset in self.holdingAssets {
                        let key = asset.tokenAttr?.address(for: asset.chain).lowercased()
                        if asset.chain == .base {
                            asset.price = key.flatMap { baseMap[$0] }
                        } else {
                            asset.price = key.flatMap { ethMap[$0] }
                        }
                    }
                    
                    await MainActor.run {
                        TokenManager.shared.fetchUserHoldingList(address: walletAddr)
                        self.tableView.reloadData()
                    }
                }
            }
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
