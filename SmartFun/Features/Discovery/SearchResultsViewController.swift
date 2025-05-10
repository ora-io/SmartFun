//
//  SearchResultsViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit

class SearchResultsViewController: SFBaseViewController {
    
    private lazy var searchBar = CustomSearchBar()
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func setupViews() {
        super.setupViews()
        
        view.addSubview(searchBar)
        searchBar.backBtn.addAction(UIAction { _ in
            self.navigationController?.popViewController(animated: true)
        }, for: .touchUpInside)
        searchBar.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide)
            make.left.right.equalToSuperview()
            make.height.equalTo(44)
        }
        
        
        self.addDismissKeyboard()
        searchBar.textField.becomeFirstResponder()
    }
    
    override func updateLocalizedText() {
        super.updateLocalizedText()
        searchBar.textField.placeholder = "Search token name or address".localized()
    }
}

class CustomSearchBar: UIView {
    
    private lazy var contentView: UIView = {
        let view = UIView()
        view.backgroundColor = .secondarySystemBackground
        view.layer.masksToBounds = true
        view.layer.cornerRadius = 22.0
        view.layer.borderWidth = 1.0
        view.layer.borderColor = UIColor.secondaryLabel.cgColor
        return view
    }()
    
    lazy var backBtn: UIButton = {
        let btn = UIButton(type: .custom)
        btn.tintColor = .label
        btn.setImage(UIImage(named: "icon_back"), for: .normal)
        return btn
    }()
    
    lazy var textField: UITextField = {
        let tf = UITextField()
        return tf
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        self.backgroundColor = .systemBackground
        
        addSubview(contentView)
        
        contentView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview()
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
        }
        
        contentView.addSubview(backBtn)
        backBtn.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.width.height.equalTo(24)
        }
        
        contentView.addSubview(textField)
        textField.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview()
            make.left.equalTo(backBtn.snp.right).offset(10)
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
