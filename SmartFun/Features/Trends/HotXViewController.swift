//
//  HotXViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-07-26.
//

import WebKit
import SkeletonView


class HotXViewController: SFBaseViewController
{
    private var currentPage: Int = 1
    private var pageSize: Int = 2
    
    private var tweetList = Array<GlobalNewsModel>()
    private var bLoading = false
    
    private lazy var tableView: UITableView = {
        let tv = UITableView()
        tv.delegate = self
        tv.dataSource = self
        tv.register(TweetCell.self, forCellReuseIdentifier: "tweet cell")
        tv.isSkeletonable = true
        tv.showsVerticalScrollIndicator = false
//        tv.separatorStyle = .none
        tv.estimatedRowHeight = 100
        tv.rowHeight = UITableView.automaticDimension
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
        
        view.addSubview(tableView)
        tableView.refreshControl = refreshControl
        tableView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.bottom.equalTo(view.safeAreaLayoutGuide)
            make.top.equalTo(view.safeAreaLayoutGuide)
        }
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
                if reset {
                    self.tweetList.removeAll()
                }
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
        return self.tweetList.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
//        return self.tweetList.count
        return 1
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "tweet cell") as! TweetCell
        cell.selectionStyle = .none
        cell.isSkeletonable = true
        if indexPath.row < self.tweetList.count {
            let obj = tweetList[indexPath.section]
            cell.updateData(with: obj)
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: false)
        if indexPath.row < self.tweetList.count {
            let obj = self.tweetList[indexPath.section]
            if let tmp = obj.href, let url = URL(string: tmp) {
                UIApplication.shared.open(url)
            }
        }
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        let contentHeight = scrollView.contentSize.height
        let frameHeight = scrollView.frame.size.height

        if offsetY > contentHeight - frameHeight - 100 {
            if !bLoading {
                fetchData(reset: false)
            }
        }
    }
}

extension HotXViewController: SkeletonTableViewDataSource {
    func numSections(in collectionSkeletonView: UITableView) -> Int {
        return 1
    }

    func collectionSkeletonView(_ skeletonView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 5
    }

    func collectionSkeletonView(_ skeletonView: UITableView, cellIdentifierForRowAt indexPath: IndexPath) -> ReusableCellIdentifier {
        return "tweet cell"
    }
}
