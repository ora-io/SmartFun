//
//  GlobalNewsViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-07-23.
//

import UIKit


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
    
    private var newsList = Array<GlobalNewsModel>()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        
        TrendsService.shared.fetchGlobalNews(page: 1, pageSize: 5) { [weak self] items, error in
            guard let self = self else { return }
            if error != nil {
                self.view.makeToast(error!.localizedDescription, position: .center)
                return
            }
            if let newsList = items {
                self.newsList = newsList
                self.tableView.reloadData()
            }
        }
    }
    
    override func setupViews() {
        super.setupViews()
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.bottom.equalTo(view.safeAreaLayoutGuide)
            make.top.equalTo(view.safeAreaLayoutGuide)
        }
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
        if indexPath.row < self.newsList.count {
            cell.updateData(newsList[indexPath.row])
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return NewsCell.cellHeight
    }
}
