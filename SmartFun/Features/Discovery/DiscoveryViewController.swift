//
//  DiscoveryViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit

class DiscoveryViewController: SFBaseViewController {
    private var searchController: UISearchController!
    private let navBar = AppNavigationBar(type: .search)
    private var assetHeader: TotalAssetView!
    
    private lazy var tableView: UITableView = {
        let v = UITableView()
        v.separatorStyle = .none
        v.backgroundColor = .systemBackground
        v.delegate = self
        v.dataSource = self
        return v
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func setupViews() {
        super.setupViews()
        
        view.addSubview(navBar)
        navBar.backgroundColor = .systemBackground
        navBar.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top)
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
            make.height.equalTo(UIConstants.navBarHeight)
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
}

extension DiscoveryViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .default, reuseIdentifier: "sss")
        return cell
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 10
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 44
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return TotalAssetView.height
    }
}

class TotalAssetView: UIView {
    
    static let height: CGFloat = 111
    
    lazy var label1: UILabel = {
        let label = UILabel()
        label.textColor = .label
        label.text = "Total Value".localized()
        return label
    }()
    
    lazy var label2: UILabel = {
        let label = UILabel()
        label.textColor = .label
        label.font = UIFont.appFont(size: 30, weight: .semibold)
        label.text = "$123,000,245"
        return label
    }()
    
    private lazy var line: UIView = {
        let v = UIView()
        v.backgroundColor = UIConstants.seperatorLineColor
        return v
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .systemBackground
        self.addSubview(label1)
        self.addSubview(label2)
        self.addSubview(line)
        
        label1.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(25)
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
            make.height.equalTo(24)
        }
        
        label2.snp.makeConstraints { make in
            make.top.equalTo(label1.snp.bottom).offset(0)
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
            make.height.equalTo(36)
        }
        
        line.snp.makeConstraints { make in
            make.top.equalTo(label2.snp.bottom).offset(25)
            make.left.equalToSuperview()
            make.height.equalTo(1)
            make.right.equalToSuperview()
            make.bottom.equalToSuperview()
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
