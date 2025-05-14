//
//  SearchResultsViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit

class SearchResultsViewController: SFBaseViewController {
    
    private lazy var searchBar = CustomSearchBar()
    private var results = Array<TokenItem>()
    private var bLoading = false
    
    private var searchTask: DispatchWorkItem?
    private var latestSearchToken: UUID?
    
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
    
    // MARK: -
    private func debounceSearch(keyword: String) {
        // 取消前一个任务
        searchTask?.cancel()

        let token = UUID()
        latestSearchToken = token

        // 延迟执行新任务
        let task = DispatchWorkItem { [weak self] in
            self?.performSearch(keyword, token: token)
        }

        searchTask = task
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4, execute: task)
    }
    
    private func performSearch(_ keyword: String, token: UUID) {
        print("开始搜索：\(keyword)")
        // 模拟异步网络搜索
        TokenManager.shared.searchByName(keyword) { [weak self] results, error in
            guard let self = self else { return }
            DispatchQueue.main.async {
                if token == self.latestSearchToken {
                    if error != nil {
                        self.view.makeToast(error?.localizedDescription)
                    }
                    else {
                        if let items = results?.items {
                            self.results = items
                        }
                        self.tableView.reloadData()
                    }
                } else {
                    print("忽略过时的结果：\(keyword)")
                }
            }
        }
    }
}

extension SearchResultsViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        // 用户点击键盘上的 return/search 时触发
        textField.resignFirstResponder()
            
        // 执行搜索逻辑
        let query = textField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if !query.isEmpty {
            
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
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currentText = textField.text ?? ""
        if let stringRange = Range(range, in: currentText) {
            let updatedText = currentText.replacingCharacters(in: stringRange, with: string)
            print("当前输入内容：\(updatedText)")
            if !updatedText.isEmpty {
                self.debounceSearch(keyword: updatedText)
            } else {
                self.results = Array<TokenItem>()
                self.tableView.reloadData()
            }
        }
        return true
    }
}

extension SearchResultsViewController: UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return section == 0 ? 1 : results.count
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
            let cell = tableView.dequeueReusableCell(withIdentifier: "result token cell", for: indexPath) as! TokenCell
            if indexPath.row < self.results.count {
                cell.updateCell(self.results[indexPath.row])
            }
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
