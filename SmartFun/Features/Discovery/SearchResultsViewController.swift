//
//  SearchResultsViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit
import SkeletonView

class SearchResultsViewController: SFBaseViewController {
    
    private lazy var searchBar = CustomSearchBar()
    
    private var resultList = Array<TokenItem>()
    private var recList = Array<TokenItem>()
    
    private var searchTask: DispatchWorkItem?
    private var latestSearchToken: UUID?
    
    /// 区分使用哪个tableview
    private lazy var bSearchMode: Bool = false {
        didSet {
            self.resultTableView.isHidden = !bSearchMode
            self.recTableView.isHidden = bSearchMode
            
            self.recTableView.reloadData()
            self.resultTableView.reloadData()
        }
    }
    private var bLoading = false
    
    private var bShowRecent = false
    
    /// 搜索结果
    private lazy var resultTableView: UITableView = {
        let tv = UITableView()
        tv.showsVerticalScrollIndicator = false
        tv.delegate = self
        tv.dataSource = self
        tv.separatorStyle = .none
        tv.isSkeletonable = true
        tv.register(TokenCell.self, forCellReuseIdentifier: "result token cell")
        return tv
    }()
    
    /// 默认tableview：2个section，recent & top traded
    private lazy var recTableView: UITableView = {
        let tv = UITableView()
        tv.showsVerticalScrollIndicator = false
        tv.separatorStyle = .none
        tv.delegate = self
        tv.dataSource = self
        tv.isSkeletonable = true
        tv.register(UITableViewCell.self, forCellReuseIdentifier: "history cell")
        tv.register(UITableViewCell.self, forCellReuseIdentifier: "top traded cell")
        tv.register(TokenCell.self, forCellReuseIdentifier: "rec token cell")
        return tv
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        bLoading = true
        self.recTableView.showAnimatedGradientSkeleton()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            TokenManager.shared.fetchRecList(recType: .topTraded) { [weak self] result, error in
                guard let self = self else { return }
                self.recTableView.hideSkeleton()
                self.bLoading = false
                
                if let items = result?.items {
                    self.recList = items
                    self.recTableView.reloadData()
                }
            }
        }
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
        view.addSubview(resultTableView)
        resultTableView.snp.makeConstraints { make in
            make.top.equalTo(searchBar.snp.bottom)
            make.left.right.bottom.equalToSuperview()
        }
        
        view.addSubview(recTableView)
        recTableView.snp.makeConstraints { make in
            make.top.equalTo(searchBar.snp.bottom)
            make.left.right.bottom.equalToSuperview()
        }
        
        self.addDismissKeyboard()
        searchBar.textField.becomeFirstResponder()
        
        self.bSearchMode = false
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
        
        self.resultTableView.showAnimatedGradientSkeleton()
        
        TokenManager.shared.searchByName(keyword) { [weak self] results, error in
            guard let self = self else { return }
            DispatchQueue.main.async {
                self.resultTableView.hideSkeleton()
                
                if token == self.latestSearchToken {
                    if error != nil {
                        self.view.makeToast(error?.localizedDescription)
                    }
                    else {
                        if let items = results?.items {
                            self.resultList = items
                        }
                        self.resultTableView.reloadData()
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
        guard let stringRange = Range(range, in: currentText) else { return false }
        let updatedText = currentText.replacingCharacters(in: stringRange, with: string)
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            if !updatedText.isEmpty {
                self.bSearchMode = true
                self.debounceSearch(keyword: updatedText)
            } else {
                self.bSearchMode = false
                self.resultList = []
                self.resultTableView.reloadData()
            }
        }
        return true
    }
}

extension SearchResultsViewController: UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        if tableView == self.recTableView {
            return bShowRecent ? 3 : 2
        }
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if tableView == self.recTableView {
            if bShowRecent { return section == 2 ? recList.count : 1 }
            return section == 0 ? 1 : recList.count
        }
        return resultList.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if tableView == self.recTableView {
            if bShowRecent {
                if indexPath.section == 0 { return LabelScrollView.height }
                else if indexPath.section == 1 { return 50 }
                else { return TokenCell.height }
            }
            else {
                return indexPath.section == 0 ? 50 : TokenCell.height
            }
        }
        return TokenCell.height
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if tableView == self.recTableView {
            
            if bShowRecent {
                if indexPath.section == 0 {
                    let cell = tableView.dequeueReusableCell(withIdentifier: "history cell")!
                    let view = LabelScrollView(frame: CGRect(x: 0, y: 0, width: view.bounds.width, height: LabelScrollView.height))
                    view.label.text = "Recents".localized()
                    cell.contentView.addSubview(view)
                    return cell
                }
                else if indexPath.section == 1 {
                    let cell = tableView.dequeueReusableCell(withIdentifier: "top traded cell")!
                    let label = UILabel(frame: CGRect(x: UIConstants.marginLeft, y: 20, width: 200, height: 30))
                    if !bLoading {
                        label.text = "Top Traded".localized()
                    }
                    label.isSkeletonable = true
                    label.textColor = .label
                    label.numberOfLines = 1
                    label.font = UIFont.appTitle
                    cell.contentView.addSubview(label)
                    return cell
                }
                else {
                    let cell = tableView.dequeueReusableCell(withIdentifier: "rec token cell", for: indexPath) as! TokenCell
                    if indexPath.row < self.recList.count {
                        cell.updateCellWithSFToken(self.recList[indexPath.row])
                    }
                    return cell
                }
            }
            
            else {
                if indexPath.section == 0 {
                    let cell = tableView.dequeueReusableCell(withIdentifier: "top traded cell")!
                    let label = UILabel(frame: CGRect(x: UIConstants.marginLeft, y: 20, width: 200, height: 30))
                    if !bLoading {
                        label.text = "Top Traded".localized()
                    }
                    label.isSkeletonable = true
                    label.textColor = .label
                    label.numberOfLines = 1
                    label.font = UIFont.appTitle
                    cell.contentView.addSubview(label)
                    return cell
                }
                else {
                    let cell = tableView.dequeueReusableCell(withIdentifier: "rec token cell", for: indexPath) as! TokenCell
                    if indexPath.row < self.recList.count {
                        cell.updateCellWithSFToken(self.recList[indexPath.row])
                    }
                    return cell
                }
            }
            
        }
        else {
            let cell = tableView.dequeueReusableCell(withIdentifier: "result token cell", for: indexPath) as! TokenCell
            if indexPath.row < self.resultList.count {
                cell.updateCellWithSFToken(self.resultList[indexPath.row])
            }
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: false)
        
        let dst = TokenDetailViewController()
        if tableView == self.recTableView {
            if indexPath.row < self.recList.count {
                dst.currentToken = self.recList[indexPath.row]
            } else {
                self.view.makeToast("Out of idx")
                return
            }
        } else {
            if indexPath.row < self.resultList.count {
                dst.currentToken = self.resultList[indexPath.row]
            } else {
                self.view.makeToast("Out of idx")
                return
            }
        }
        
        self.navigationController?.pushViewController(dst, animated: true)
    }
    
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        view.endEditing(true)
    }
}

extension SearchResultsViewController: SkeletonTableViewDataSource {
    func numSections(in collectionSkeletonView: UITableView) -> Int {
//        return self.bSearchMode ? 1 : 3
        if collectionSkeletonView == recTableView {
                return bShowRecent ? 3 : 2
            }
            return 1
    }
    
    func collectionSkeletonView(_ skeletonView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if self.bSearchMode { return 10 }
        return section == 2 ? 10 : 1
    }
    
    func collectionSkeletonView(_ skeletonView: UITableView, skeletonCellForRowAt indexPath: IndexPath) -> UITableViewCell? {
        if bSearchMode {
            let cell = resultTableView.dequeueReusableCell(withIdentifier: "result token cell", for: indexPath)
            return cell
        }
        else {
            if indexPath.section == 0 {
                let cell = UITableViewCell.init(style: .default, reuseIdentifier: "history cell")
                cell.isSkeletonable = true
                let view = LabelScrollView(frame: CGRect(x: 0, y: 0, width: 200, height: 50), bShowBottomLine: false)
                cell.contentView.addSubview(view)
                return cell
            }
            else if indexPath.section == 1 {
                let cell = UITableViewCell.init(style: .default, reuseIdentifier: "top traded cell")
                cell.isSkeletonable = true
                let label = UILabel(frame: CGRect(x: UIConstants.marginLeft, y: 20, width: 200, height: 30))
                label.isSkeletonable = true
                cell.contentView.addSubview(label)
                return cell
            }
            else {
                let cell = recTableView.dequeueReusableCell(withIdentifier: "rec token cell", for: indexPath)
                return cell
            }
        }
    }

    func collectionSkeletonView(_ skeletonView: UITableView, cellIdentifierForRowAt indexPath: IndexPath) -> ReusableCellIdentifier {
        return bSearchMode ? "result token cell" : "rec token cell"
    }
}
