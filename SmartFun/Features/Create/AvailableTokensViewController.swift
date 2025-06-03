//
//  AvailableTokensViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-06-03.
//

import UIKit

class AvailableTokensViewController: SFBaseViewController {
    
    /// 通用数字资产如ora, usdc etc
    var holdingAssets = Array<HoldingTokenModel>()
    
    private lazy var tableView: UITableView = {
        let v = UITableView()
        v.showsVerticalScrollIndicator = false
        v.separatorStyle = .none
        v.delegate = self
        v.dataSource = self
        v.register(TokenCell.self, forCellReuseIdentifier: "token cell")
        v.isSkeletonable = true
//        v.refreshControl = refreshControl
        return v
    }()
    
//    private lazy var refreshControl: UIRefreshControl = {
//        let rc = UIRefreshControl()
//        rc.addTarget(self, action: #selector(onPullToRefresh), for: .valueChanged)
//        return rc
//    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
    }
    
    override func setupViews() {
        super.setupViews()
        
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.bottom.equalTo(view.safeAreaLayoutGuide)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(20)
        }
    }
}

extension AvailableTokensViewController: UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return holdingAssets.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "token cell", for: indexPath) as! TokenCell
        if indexPath.row < self.holdingAssets.count {
            let token = self.holdingAssets[indexPath.row]
            cell.updateCellWithHoldingToken(token)
        }
        return cell
    }
}
