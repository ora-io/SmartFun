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
    private var mySFHoldingList = Array<UserHoldingItem>()    // section 1, smart.fun资产
    var bSheetPresentation = false    // 是否是抽屉模式
    var onTokenSelected: ((HoldingTokenModel) -> Void)?
    
    private lazy var tableView: UITableView = {
        let v = UITableView()
        v.showsVerticalScrollIndicator = false
        v.separatorStyle = .none
        v.delegate = self
        v.dataSource = self
        v.register(TokenCell.self, forCellReuseIdentifier: "token cell")
        v.isSkeletonable = true
        v.refreshControl = refreshControl
        return v
    }()
    
    private lazy var refreshControl: UIRefreshControl = {
        let rc = UIRefreshControl()
        rc.addTarget(self, action: #selector(onPullToRefresh), for: .valueChanged)
        return rc
    }()
    
    private var holdingAssets = Array<HoldingTokenModel>()    // section 0，通用数字资产如ora, usdc etc
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            self.fetchNonSFAssets()
        }
    }
    
    override func setupViews() {
        self.view.backgroundColor = .systemBackground
        
        view.addSubview(tableView)
        if bSheetPresentation {
            tableView.snp.makeConstraints { make in
                make.left.right.equalToSuperview()
                make.bottom.equalTo(view.safeAreaLayoutGuide)
                make.top.equalTo(view.safeAreaLayoutGuide).offset(20)
            }
        } else {
            tableView.snp.makeConstraints { make in
                make.edges.equalTo(view.safeAreaLayoutGuide)
            }
        }
            
    }
    
    
    // MARK: - fetch data
    
    private func fetchNonSFAssets() {
        self.tableView.showAnimatedGradientSkeleton()
        Task {
            if let walletAddr = await PrivyManager.shared.embeddedWalletAddress() {
                
                let assets = await TokenAssetService.shared.fetchAllTokenAssets(for: walletAddr)
                self.holdingAssets.removeAll()
                self.holdingAssets = assets
                var baseAddressList = Array<String>()
//                var ethAddressList = Array<String>()
                
                for token in assets {
                    if token.chain == .base {
                        if let addr = token.tokenAttr?.address(for: .base) {
                            baseAddressList.append(addr)
                        }
                    }
//                    else {
//                        if let addr = token.tokenAttr?.address(for: .ethereum) {
//                            ethAddressList.append(addr)
//                        }
//                    }
                }
                
                let basePrices = await TokenAssetService.shared.fetchDexScreenerPrices(for: baseAddressList, chain: "base")
                let (baseMap) = (basePrices)
//                let ethPrices = await TokenAssetService.shared.fetchDexScreenerPrices(for: ethAddressList, chain: "ethereum")
//                print(ethPrices)
//                let (baseMap, ethMap) = (basePrices, ethPrices)
            
                // 更新资产价格
                for asset in self.holdingAssets {
                    let key = asset.tokenAttr?.address(for: asset.chain).lowercased()
                    if asset.chain == .base {
                        asset.price = key.flatMap { baseMap[$0] }
                    }
//                    else {
//                        asset.price = key.flatMap { ethMap[$0] }
//                    }
                }
                
                await MainActor.run {
                    TokenManager.shared.fetchUserHoldingList(address: walletAddr, chainId: TokenChain.base.rawValue) { items, error in
                        self.tableView.hideSkeleton()
                        self.refreshControl.endRefreshing()
                        if error != nil {
                            self.view.makeToast(error?.localizedDescription)
                        } else {
                            if let items = items {
                                self.mySFHoldingList.removeAll()
                                self.mySFHoldingList.append(contentsOf: items)
                            }
                        }
                        self.tableView.reloadData()
                        
                        // 计算非SF的总资产
                        var total: Double = 0
                        for token in self.holdingAssets {
                            if let amountStr = token.readableBalance,
                               let price = token.price{
                                total += (Double(amountStr) ?? 0) * price
                            }
                        }
                        // 计算SF资产
                        for token in self.mySFHoldingList {
                            if let tmp = token.current_value, let value = Double(tmp) {
                                total += value
                            }
                        }
                        AppNotificationCenter.shared.post(.totalAssetsUpdated, object: nil, userInfo: ["value": total])
                    }
                }
            }
        }
    }
    
    @objc private func onPullToRefresh() {
        self.fetchNonSFAssets()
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
                cell.updateCellWithUserHoldingItem(token)
            }
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return TokenCell.height
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        if bSheetPresentation {
            if indexPath.row < self.holdingAssets.count {
                self.onTokenSelected?(self.holdingAssets[indexPath.row])
            } else {
                self.view.makeToast("Out of index")
            }
        }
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
