//
//  GlobalNewsViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-07-23.
//

import UIKit
import SkeletonView

class GlobalNewsViewController: SFBaseViewController
{
    private lazy var tableView: UITableView = {
        let tv = UITableView()
        tv.delegate = self
        tv.dataSource = self
        tv.register(NewsCell.self, forCellReuseIdentifier: "news cell")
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
    
    private var newsList = Array<GlobalNewsModel>()
    private var currentPage: Int = 1
    private var pageSize: Int = 20
    private var bLoading = false
    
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
        TrendsService.shared.fetchGlobalNews(page: currentPage, pageSize: pageSize) { [weak self] items, error in
            guard let self = self else { return }
            self.bLoading = false
            self.refreshControl.endRefreshing()
            self.tableView.hideSkeleton()
            
            if error != nil {
                self.view.makeToast(error!.localizedDescription, position: .center)
                // 请求失败后，回退currentPage
                if self.currentPage > 1 && !reset {
                    self.currentPage -= 1
                }
                return
            }
            if let tmpList = items {
                if reset {
                    self.newsList.removeAll()
                }
                self.newsList.append(contentsOf: tmpList)
                self.tableView.reloadData()
            }
        }
    }
    
    // MARK: - smart.fun interface
    @objc private func onPullToRefresh() {
        fetchData(reset: true)
    }
}

extension GlobalNewsViewController: UITableViewDataSource, UITableViewDelegate {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.newsList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "news cell") as! NewsCell
        cell.selectionStyle = .none
        cell.isSkeletonable = true
        if indexPath.row < self.newsList.count {
            let obj = newsList[indexPath.row]
            cell.updateData(obj)
            cell.newsButton.addAction(UIAction { [weak self] action in
                guard let self = self else { return }
                self.fetchCreateCoinInfo(obj, from: action.sender as? UIButton)
            }, for: .touchUpInside)
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return NewsCell.cellHeight
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: false)
        if indexPath.row < newsList.count {
            let data = newsList[indexPath.row]
            if let tmp = data.href, let url = URL(string: tmp) {
                let dst = CommonWebViewController()
                dst.dstUrl = url
                self.navigationController?.pushViewController(dst, animated: true)
            } else {
                self.view.makeToast("Invalid URL: \(data.href ?? "null")")
            }
        } else {
            self.view.makeToast("Out of index")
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
    
    func fetchCreateCoinInfo(_ data: GlobalNewsModel, from button: UIButton?) {
        if let urlStr = data.href {
            button?.showLoadingWithTitle()
            TrendsService.shared.fetchCreateCoinInfo(with: urlStr) { [weak self] items, error in
                button?.hideLoadingWithTitle()
                guard let self = self else { return }
                if error != nil {
                    self.view.makeToast(error!.localizedDescription, position: .center)
                } else {
                    if let dataList = items {
                        if dataList.count > 0 {
                            let dst = NewsCreationViewController()
                            dst.dataList = dataList
                            self.navigationController?.pushViewController(dst, animated: true)
                            return
                        }
                    }
                    self.view.makeToast("Failed to get creation options.", position: .center)
                }
            }
            
        } else {
            self.view.makeToast("Failed to get URL.", position: .center)
        }
    }
}

extension GlobalNewsViewController: SkeletonTableViewDataSource {
    func numSections(in collectionSkeletonView: UITableView) -> Int {
        return 1
    }

    func collectionSkeletonView(_ skeletonView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 5
    }

    func collectionSkeletonView(_ skeletonView: UITableView, cellIdentifierForRowAt indexPath: IndexPath) -> ReusableCellIdentifier {
        return "news cell"
    }
}
