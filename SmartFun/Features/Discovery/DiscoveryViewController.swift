//
//  DiscoveryViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit

class DiscoveryViewController: SFBaseViewController {
    
    private let navBar = AppNavigationBar(type: .search)
    private var assetHeader: TotalAssetView!
    private var tokenList = Array<TokenItem>()
    
    private var currentPage = 1
    private var pageSize = 10
    private var isLoading = false
    private var hasMoreData = true
    
    private lazy var refreshControl: UIRefreshControl = {
        let rc = UIRefreshControl()
        rc.addTarget(self, action: #selector(onPullToRefresh), for: .valueChanged)
        return rc
    }()
    
    private lazy var tableView: UITableView = {
        let v = UITableView()
        v.separatorStyle = .none
        v.backgroundColor = .systemBackground
        v.showsHorizontalScrollIndicator = false
        v.showsVerticalScrollIndicator = false
        v.register(TokenCell.self, forCellReuseIdentifier: "token cell")
        return v
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        LoadingManager.show(in: self.view)
        TokenManager.shared.fetchTokenList(page: currentPage, pageSize: pageSize)  { [weak self] data, error in
            guard let self = self else { return }
            LoadingManager.hide(from: self.view)
            if error != nil {
                self.view.makeToast(error?.localizedDescription)
            }
            else {
                guard let list = data?.items else { return }
                self.tokenList = list
                tableView.refreshControl = refreshControl
                self.tableView.delegate = self
                self.tableView.dataSource = self
                self.tableView.reloadData()
            }
        }
    }
    
    override func setupViews() {
        super.setupViews()
        
        view.addSubview(navBar)
        navBar.backgroundColor = .systemBackground
        navBar.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top)
            make.left.equalToSuperview()
            make.right.equalToSuperview()
            make.height.equalTo(UIConstants.navBarHeight)
        }
        navBar.onSearchBarTapped = {
            let dst = SearchResultsViewController()
            self.navigationController?.pushViewController(dst, animated: true)
        }
        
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
        if tableView.tableHeaderView == nil {
            assetHeader = TotalAssetView(frame: CGRect(x: 0, y: 0, width: view.frame.size.width, height: TotalAssetView.height))
            tableView.tableHeaderView = assetHeader
        }
    }
    
    override func updateLocalizedText() {
        self.tableView.reloadData()
    }
    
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
//            if self.hasMoreData {
//                self.currentPage += 1
//            }

            self.tableView.reloadData()
        }
    }
}

extension DiscoveryViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            var cell = tableView.dequeueReusableCell(withIdentifier: "pumping cell")
            if cell == nil {
                cell = UITableViewCell.init(style: .default, reuseIdentifier: "pumping cell")
                let view = LabelScrollView(frame: CGRect(x: 0, y: 0, width: view.bounds.width, height: LabelScrollView.height))
                cell!.contentView.addSubview(view)
            }
            
            return cell!
        }
        else if indexPath.section == 1 {
            var cell = tableView.dequeueReusableCell(withIdentifier: "pumping cell")
            if cell == nil {
                cell = UITableViewCell.init(style: .default, reuseIdentifier: "pumping cell")
                let label = UILabel(frame: CGRect(x: UIConstants.marginLeft, y: 20, width: 200, height: 30))
                label.text = "Popular".localized()
                label.textColor = .label
                label.font = UIFont.appTitle
                cell!.contentView.addSubview(label)
            }
            return cell!
        }
        else {
            let cell = tableView.dequeueReusableCell(withIdentifier: "token cell", for: indexPath) as! TokenCell
            if indexPath.row < self.tokenList.count {
                let token = self.tokenList[indexPath.row]
                cell.updateCell(token)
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
