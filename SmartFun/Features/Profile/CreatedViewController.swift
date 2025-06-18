//
//  CreatedViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit
import SkeletonView

class CreatedViewController: SFBaseViewController {
    
    private var myList = Array<TokenItem>()
    private var bLoading = false
    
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
    
    private lazy var refreshControl: UIRefreshControl = {
        let rc = UIRefreshControl()
        rc.addTarget(self, action: #selector(onPullToRefresh), for: .valueChanged)
        return rc
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
    }
    
    override func setupViews() {
        self.view.backgroundColor = .systemBackground
        self.view.isSkeletonable = true
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.edges.equalTo(view.safeAreaLayoutGuide)
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            self.fetchData()
        }
    }
    
    // MARK: -
    @objc private func onPullToRefresh() {
        self.fetchData()
    }
    
    private func fetchData() {
        if bLoading { return }
        bLoading = true
        Task {
            self.tableView.showAnimatedGradientSkeleton()
            TokenManager.shared.fetchUserCreatedList(chainId: TokenChain.base.rawValue) { [weak self] data, error in
                guard let self = self else { return }
                self.bLoading = false
                self.tableView.hideSkeleton()
                self.refreshControl.endRefreshing()
                if error != nil {
                    self.view.makeToast(error?.localizedDescription, position: .center)
                } else {
                    if let list = data?.items {
                        self.myList = list
                    }
                    self.tableView.refreshControl = refreshControl
                    self.tableView.reloadData()
                }
            }
        }
    }
}


extension CreatedViewController: UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.myList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "token cell", for: indexPath) as! TokenCell
        if indexPath.row < self.myList.count {
            let token = self.myList[indexPath.row]
            cell.updateCellWithSFToken(token)
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return TokenCell.height
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: false)
        if indexPath.row < self.myList.count {
            let dst = TokenDetailViewController()
            dst.currentToken = self.myList[indexPath.row]
            self.navigationController?.pushViewController(dst, animated: true)
        }
    }
}

extension CreatedViewController: SkeletonTableViewDataSource {
    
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
