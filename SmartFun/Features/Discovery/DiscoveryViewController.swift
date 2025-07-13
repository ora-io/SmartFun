//
//  DiscoveryViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit
import SkeletonView

class DiscoveryViewController: SFBaseViewController {
    
    private let navBar = AppNavigationBar(type: .search)
    
    private var assetHeader: TotalAssetView!
    private var bShowAssetHeader = false
    
    private var tokenList = Array<TokenItem>()
    /// 顶部的推荐列表
    private var recTokenList = Array<TokenItem>()
    
    private var currentPage = 1
    private var pageSize = 10
    private var isLoading = false
    private var hasMoreData = true
    
    private lazy var refreshControl: UIRefreshControl = {
        let rc = UIRefreshControl()
        rc.addTarget(self, action: #selector(onPullToRefresh), for: .valueChanged)
        return rc
    }()
    
    private var assetsObserver: NSObjectProtocol?
    
    
    
    private lazy var tableView: UITableView = {
        let v = UITableView()
        v.separatorStyle = .none
        v.backgroundColor = .systemBackground
        v.showsHorizontalScrollIndicator = false
        v.showsVerticalScrollIndicator = false
        v.register(UITableViewCell.self, forCellReuseIdentifier: "pumping cell")
        v.register(UITableViewCell.self, forCellReuseIdentifier: "popular cell")
        v.register(TokenCell.self, forCellReuseIdentifier: "token cell")
        v.delegate = self
        v.dataSource = self
        v.isHidden = true
        v.isSkeletonable = true
        return v
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            self.tableView.showAnimatedGradientSkeleton()
            self.tableView.isHidden = false
            
            // 请求列表
            TokenManager.shared.fetchTokenList(page: self.currentPage, pageSize: self.pageSize)  { [weak self] data, error in
                guard let self = self else { return }
                
                if error != nil {
                    self.view.makeToast(error?.localizedDescription)
                }
                else {
                    guard let list = data?.items else { return }
                    self.tokenList = list
                    tableView.refreshControl = refreshControl
                     
                    // 继续请求顶部的推荐列表
                    TokenManager.shared.fetchRecList(pageSize: 5, recType: .marketcap) { data, error in
                        // remove loading effect
                        self.isLoading = false
                        self.tableView.hideSkeleton()
                        
                        if error != nil {
                            self.view.makeToast(error?.localizedDescription)
                        }
                        else {
                            guard let list = data?.items else { return }
                            self.recTokenList = list
                        }
                        self.tableView.reloadData()
                    }
                }
                Task {
                    if self.bShowAssetHeader {
                        await self.getAllAssets()
                    }
                }
            }
        }
        
        if self.bShowAssetHeader {
            assetsObserver = AppNotificationCenter.shared.observe(.totalAssetsUpdated, using: { [weak self] noti in
                guard let self = self else { return }
                if let value = noti.userInfo?["value"] as? Double {
                    self.assetHeader.label1.text = "Total Value".localized()
                    self.assetHeader.label2.text = "$\(String(format: "%.2f", value))"
                }
            })
        }
    }
    
    override func setupViews() {
        super.setupViews()
        
        view.addSubview(navBar)
        navBar.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide)
            make.left.right.equalToSuperview()
            make.height.equalTo(UIConstants.navBarHeight)
        }
        navBar.onSearchBarTapped = {
            let dst = SearchResultsViewController()
            self.navigationController?.pushViewController(dst, animated: true)
        }
        navBar.rightButton.addAction(UIAction { _ in
            let dst = SettingsViewController()
            self.navigationController?.pushViewController(dst, animated: true)
        }, for: .touchUpInside)
        
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.top.equalTo(navBar.snp.bottom)
            make.left.equalToSuperview()
            make.right.equalToSuperview()
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom)
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if self.bShowAssetHeader {
            if tableView.tableHeaderView == nil {
                assetHeader = TotalAssetView(frame: CGRect(x: 0, y: 0, width: view.frame.size.width, height: TotalAssetView.height))
                tableView.tableHeaderView = assetHeader
            }
        }
    }
    
    deinit {
        if let assetsObserver = assetsObserver {
            AppNotificationCenter.shared.remove(assetsObserver)
        }
    }
    
    override func updateLocalizedText() {
        self.tableView.reloadData()
    }
    
    
    // MARK: - smart.fun interface
    @objc private func onPullToRefresh() {
        fetchTokenList(reset: true)
    }
    
    private func fetchTokenList(reset: Bool = false) {
        if isLoading { return }
        isLoading = true

        if reset {
            currentPage = 1
            hasMoreData = true
        } else {
            currentPage += 1
        }

        TokenManager.shared.fetchTokenList(page: currentPage, pageSize: pageSize) { [weak self] data, error in
            guard let self = self else { return }
            self.isLoading = false
            self.tableView.refreshControl?.endRefreshing()
   
            if let error = error {
                self.view.makeToast(error.localizedDescription)
                return
            }

            guard let list = data?.items else { return }

            if reset {
                self.tokenList = list
            } else {
                self.tokenList += list
            }

            // 检查是否还有更多
            self.hasMoreData = list.count >= pageSize  // 根据 pageSize 判断是否还有下一页
            self.tableView.reloadData()
        }
    }
    
    // 总资产，包括钱包中的token + 持有的sf的token
    private func getAllAssets() async {
        if let walletAddr = await PrivyManager.shared.embeddedWalletAddress() {
                
            let assets = await TokenAssetService.shared.fetchAllTokenAssets(for: walletAddr)
            var baseAddressList = Array<String>()
//            var ethAddressList = Array<String>()
                
            for token in assets {
                if token.chain == .base {
                    if let addr = token.tokenAttr?.address(for: .base) {
                        baseAddressList.append(addr)
                    }
                }
//                else {
//                    if let addr = token.tokenAttr?.address(for: .ethereum) {
//                        ethAddressList.append(addr)
//                    }
//                }
            }
            
            // 查询钱包中的token价格
            let basePrices = await TokenAssetService.shared.fetchDexScreenerPrices(for: baseAddressList, chain: "base")
//            let ethPrices = await TokenAssetService.shared.fetchDexScreenerPrices(for: ethAddressList, chain: "ethereum")
            print(basePrices)
//            print(ethPrices)
//            let (baseMap, ethMap) = (basePrices, ethPrices)
            let (baseMap) = (basePrices)
                
            // 更新资产价格
            for asset in assets {
                let key = asset.tokenAttr?.address(for: asset.chain).lowercased()
                if asset.chain == .base {
                    asset.price = key.flatMap { baseMap[$0] }
                }
//                else {
//                    asset.price = key.flatMap { ethMap[$0] }
//                }
            }
                
            await MainActor.run {
                TokenManager.shared.fetchUserHoldingList(address: walletAddr, chainId: TokenChain.base.rawValue) { items, error in
                    // 计算非SF的总资产
                    var total: Double = 0
                    for token in assets {
                        if let amountStr = token.readableBalance,
                            let price = token.price{
                            total += (Double(amountStr) ?? 0) * price
                        }
                    }
                        
                    // 关键：重新设置 header view 来触发高度更新
                    if self.tableView.tableHeaderView == nil {
                        self.assetHeader = TotalAssetView(frame: CGRect(x: 0, y: 0, width: self.view.frame.size.width, height: TotalAssetView.height))
                        self.tableView.tableHeaderView = self.assetHeader
                    }
                    self.assetHeader.setNeedsLayout()
                    self.assetHeader.layoutIfNeeded()
                    self.assetHeader.label2.text = "$\(String(format: "%.2f", total))"
                    self.assetHeader.label1.text = "Total Value".localized()
                }
            }
        }
    }
}

extension DiscoveryViewController: SkeletonTableViewDataSource {
    func numSections(in collectionSkeletonView: UITableView) -> Int {
        return 3
    }
    
    func collectionSkeletonView(_ skeletonView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return section == 2 ? 10 : 1
    }
    
    func collectionSkeletonView(_ skeletonView: UITableView, skeletonCellForRowAt indexPath: IndexPath) -> UITableViewCell? {
        if indexPath.section == 0 {
            let cell = UITableViewCell.init(style: .default, reuseIdentifier: "pumping cell")
            cell.isSkeletonable = true
            let view = LabelScrollView(frame: CGRect(x: 0, y: 0, width: 200, height: LabelScrollView.height), bShowBottomLine: false)
            cell.contentView.addSubview(view)
            return cell
        } else if indexPath.section == 1 {
            let cell = UITableViewCell.init(style: .default, reuseIdentifier: "popular cell")
            cell.isSkeletonable = true
            let label = UILabel(frame: CGRect(x: UIConstants.marginLeft, y: 20, width: 200, height: 30))
            label.isSkeletonable = true
            cell.contentView.addSubview(label)
            return cell
        } else {
            let cell = tableView.dequeueReusableCell(withIdentifier: "token cell", for: indexPath)
            return cell
        }
    }
    
    func collectionSkeletonView(_ skeletonView: UITableView, cellIdentifierForRowAt indexPath: IndexPath) -> ReusableCellIdentifier {
        if indexPath.section == 0 { return "pumping cell"}
        else if indexPath.section == 1 { return "popular cell" }
        return "token cell"
    }
}

extension DiscoveryViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {    // 推荐列表
            let cell = tableView.dequeueReusableCell(withIdentifier: "pumping cell")!
            let view = LabelScrollView(frame: CGRect(x: 0, y: 0, width: view.bounds.width, height: LabelScrollView.height))
            if !isLoading {
                view.label.text = "Top Market Caps".localized()
                view.setupData(self.recTokenList)
                
                view.onSubviewTapped = { idx in
                    if idx < self.recTokenList.count {
                        let dst = TokenDetailViewController()
                        dst.currentToken = self.recTokenList[idx]
                        self.navigationController?.pushViewController(dst, animated: true)
                    }
                }
            }
            cell.contentView.addSubview(view)
            return cell
        }
        else if indexPath.section == 1 {    // 显示 Title 的 Label
            let cell = tableView.dequeueReusableCell(withIdentifier: "popular cell")!
            let label = UILabel(frame: CGRect(x: UIConstants.marginLeft, y: 20, width: 200, height: 30))
            if !isLoading {
                label.text = "Popular".localized()
            }
            label.isSkeletonable = true
            label.textColor = .label
            label.numberOfLines = 1
            label.font = UIFont.appTitle
            cell.contentView.addSubview(label)
            return cell
        }
        else {
            let cell = tableView.dequeueReusableCell(withIdentifier: "token cell", for: indexPath) as! TokenCell
            if indexPath.row < self.tokenList.count {
                let token = self.tokenList[indexPath.row]
                cell.updateCellWithSFToken(token)
            }
            return cell
        }
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 3
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return section == 2 ? self.tokenList.count : 1
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 { return LabelScrollView.height }
        else if indexPath.section == 1 { return 50 }
        else { return TokenCell.height }
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return TotalAssetView.height
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: false)
        
        if indexPath.row < self.tokenList.count {
            let dst = TokenDetailViewController()
            dst.currentToken = self.tokenList[indexPath.row]
            self.navigationController?.pushViewController(dst, animated: true)
        }
    }
    
    //
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        let contentHeight = scrollView.contentSize.height
        let frameHeight = scrollView.frame.size.height

        if offsetY > contentHeight - frameHeight - 100 {
            if hasMoreData && !isLoading {
                fetchTokenList(reset: false)
            }
        }
    }
}
