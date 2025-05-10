//
//  SearchResultsViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit

class SearchResultsViewController: SFBaseViewController {
    
    private lazy var searchBar = CustomSearchBar()
    
    private lazy var tableView: UITableView = {
        let tv = UITableView()
        tv.showsVerticalScrollIndicator = false
        tv.delegate = self
        tv.dataSource = self
        tv.separatorStyle = .none
        tv.register(TokenCell.self, forCellReuseIdentifier: "result token cell")
        return tv
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func setupViews() {
        super.setupViews()
        
        view.addSubview(searchBar)
        searchBar.backBtn.addAction(UIAction { _ in
            self.navigationController?.popViewController(animated: true)
        }, for: .touchUpInside)
        searchBar.textField.delegate = self
        searchBar.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide)
            make.left.right.equalToSuperview()
            make.height.equalTo(44)
        }
        
        //
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.top.equalTo(searchBar.snp.bottom)
            make.left.right.equalToSuperview()
            make.bottom.equalToSuperview()
        }
        
        self.addDismissKeyboard()
        searchBar.textField.becomeFirstResponder()
    }
    
    override func updateLocalizedText() {
        super.updateLocalizedText()
        searchBar.textField.placeholder = "Search token name or address".localized()
    }
}

extension SearchResultsViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        // 用户点击键盘上的 return/search 时触发
        textField.resignFirstResponder()
            
        // 执行搜索逻辑
        let query = textField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if !query.isEmpty {
            performSearch(query)
        }
        return true
    }
        
    func textFieldDidBeginEditing(_ textField: UITextField) {
        // 如果需要显示历史记录或建议，可以在这里做
    }

    func textFieldShouldClear(_ textField: UITextField) -> Bool {
        // 用户点击清除按钮时触发
        return true
    }
        
    private func performSearch(_ keyword: String) {
        print("搜索关键词：\(keyword)")
        // TODO: 你可以在这里更新数据源并刷新 tableView
    }
}

extension SearchResultsViewController: UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return section == 0 ? 1 : 10
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 { return LabelScrollView.height }
        else { return TokenCell.height }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            var cell = tableView.dequeueReusableCell(withIdentifier: "history cell")
            if cell == nil {
                cell = UITableViewCell.init(style: .default, reuseIdentifier: "history cell")
                let view = LabelScrollView(frame: CGRect(x: 0, y: 0, width: view.bounds.width, height: LabelScrollView.height))
                view.label.text = "Recents"
                cell!.contentView.addSubview(view)
            }
            
            return cell!
        }
        else {
            let cell = tableView.dequeueReusableCell(withIdentifier: "result token cell", for: indexPath)
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: false)
        
        let dst = TokenDetailViewController()
        self.navigationController?.pushViewController(dst, animated: true)
    }
    
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        view.endEditing(true)
    }
}
