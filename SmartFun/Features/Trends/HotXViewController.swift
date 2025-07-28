//
//  HotXViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-07-26.
//

import WebKit


class HotXViewController: SFBaseViewController
{
    private var currentPage: Int = 1
    private var pageSize: Int = 5
    
    private var tweetList = Array<GlobalNewsModel>()
    private var bLoading = false
    
    private lazy var tableView: UITableView = {
        let tv = UITableView()
        tv.delegate = self
        tv.dataSource = self
        tv.register(TweetCell.self, forCellReuseIdentifier: "tweet cell")
        tv.isSkeletonable = true
        tv.showsVerticalScrollIndicator = false
        tv.separatorStyle = .none
        return tv
    }()
    
    private lazy var refreshControl: UIRefreshControl = {
        let rc = UIRefreshControl()
        rc.addTarget(self, action: #selector(onPullToRefresh), for: .valueChanged)
        return rc
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            self.tableView.showAnimatedGradientSkeleton()
            self.fetchData(reset: true)
        }
       
    }
    
    override func setupViews() {
        super.setupViews()
        
    }
    
    
    private func fetchData(reset: Bool) {
        if self.bLoading { return }
        if reset {
            currentPage = 1
        } else {
            currentPage += 1
        }
        bLoading = true
        
        TrendsService.shared.fetchTwitterList(page: currentPage, pageSize: pageSize) { [weak self] items, error in
            guard let self = self else { return }
            self.bLoading = false
            self.refreshControl.endRefreshing()
            self.tableView.hideSkeleton()
            
            if error != nil {
                self.view.makeToast(error!.localizedDescription, position: .center)
                
                if self.currentPage > 1 && !reset {
                    self.currentPage -= 1
                }
                return
            }
            if let tmpList = items {
                self.tweetList.append(contentsOf: tmpList)
                self.tableView.reloadData()
            }
        }
    }
    
    // MARK: - smart.fun interface
    @objc private func onPullToRefresh() {
        fetchData(reset: true)
    }
}

extension HotXViewController: UITableViewDataSource, UITableViewDelegate {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.tweetList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "news cell") as! TweetCell
        cell.isSkeletonable = true
        if indexPath.row < self.tweetList.count {
            let obj = tweetList[indexPath.row]
//            cell.updateData(obj)
//            cell.newsButton.addAction(UIAction { [weak self] action in
//                guard let self = self else { return }
//                self.fetchCreateCoinInfo(obj, from: action.sender as? UIButton)
//            }, for: .touchUpInside)
        }
        return cell
    }
}
