//
//  AppNavigationBar.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit

class AppNavigationBar: UIView, UISearchBarDelegate {
    
    enum BarType {
        case search
        case back
        case profile
        case presentModal    // 弹出菜单式
    }
    
    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = .label
        label.font = UIFont.appTitle
        label.textAlignment = .center
        label.isSkeletonable = true
        return label
    }()
    
    var leftButton: UIButton = {
        let btn = UIButton(type: .custom)
        btn.tintColor = .label
        btn.isSkeletonable = true
        return btn
    }()
    var rightButton: UIButton = {
        let btn = UIButton(type: .custom)
        btn.tintColor = .label
        btn.isSkeletonable = true
        return btn
    }()
    let searchBar = UISearchBar()
    var onSearchBarTapped: (() -> Void)?

    init(type: BarType, title: String? = "") {
        super.init(frame: .zero)
        backgroundColor = .systemBackground
        
        if type == .search {
            addSubview(leftButton)
            addSubview(rightButton)
            
            // 先隐藏了左右两边的按钮
            leftButton.snp.makeConstraints { make in
                make.left.equalToSuperview().offset(UIConstants.marginLeft)
                make.centerY.equalToSuperview()
//                make.width.equalTo(24)
//                make.height.equalTo(24)
                make.width.equalTo(0)
                make.height.equalTo(0)
            }
            rightButton.snp.makeConstraints { make in
                make.right.equalToSuperview().offset(-UIConstants.marginLeft)
                make.centerY.equalToSuperview()
//                make.width.equalTo(24)
//                make.height.equalTo(24)
                make.width.equalTo(0)
                make.height.equalTo(0)
            }
            
            
            leftButton.setImage(UIImage(named: "icon_history")?.withRenderingMode(.alwaysTemplate), for: .normal)
            rightButton.setImage(UIImage(named: "icon_more")?.withRenderingMode(.alwaysTemplate), for: .normal)
            
            addSubview(searchBar)
            searchBar.backgroundImage = UIImage() // ✅ 去除上下边框线
            if let textField = searchBar.value(forKey: "searchField") as? UITextField {
                textField.borderStyle = .none
                textField.backgroundColor = .secondarySystemBackground
                textField.layer.cornerRadius = 16
                textField.clipsToBounds = true
                textField.leftView?.tintColor = .secondaryLabel
                
                // 可选：调整文本上下内边距
//                let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 8, height: 44))
//                textField.leftView = paddingView
            }
            searchBar.placeholder = "Search".localized()
            searchBar.layer.borderWidth = 0
            searchBar.delegate = self
            searchBar.snp.makeConstraints { make in
                make.top.bottom.equalToSuperview()
                make.left.equalTo(leftButton.snp.right).offset(10)
                make.right.equalTo(rightButton.snp.left).offset(-10)
            }
        }
        else if type == .profile {
            addSubview(leftButton)
            addSubview(rightButton)

            leftButton.setImage(UIImage(named: "ora_logo"), for: .normal)
            rightButton.setImage(UIImage(named: "icon_more")?.withRenderingMode(.alwaysTemplate), for: .normal)
            
            rightButton.snp.makeConstraints { make in
                make.right.equalToSuperview().offset(-UIConstants.marginLeft)
                make.centerY.equalTo(self)
                make.width.equalTo(24)
                make.height.equalTo(24)
            }
            
            leftButton.snp.makeConstraints { make in
                make.right.equalTo(rightButton.snp.left).offset(-10)
                make.centerY.equalTo(self)
                make.width.equalTo(24)
                make.height.equalTo(24)
            }
        }
        else if type == .presentModal {
            addSubview(titleLabel)
            addSubview(rightButton)
            
            titleLabel.snp.makeConstraints { make in
                make.width.equalTo(200)
                make.height.equalTo(40)
                make.centerY.equalToSuperview()
                make.centerX.equalToSuperview()
            }
                        
            rightButton.backgroundColor = .secondarySystemBackground
            rightButton.layer.masksToBounds = true
            rightButton.layer.cornerRadius = 20
            rightButton.setImage(UIImage(named: "icon_cross")?.withRenderingMode(.alwaysTemplate), for: .normal)
            rightButton.imageEdgeInsets = UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10)
            rightButton.snp.makeConstraints { make in
                make.width.equalTo(40)
                make.height.equalTo(40)
                make.centerY.equalToSuperview()
                make.right.equalToSuperview().offset(-UIConstants.marginLeft)
            }
        }
        else if type == .back {
            addSubview(leftButton)
            leftButton.setImage(UIImage(named: "icon_back"), for: .normal)
            leftButton.snp.makeConstraints { make in
                make.left.equalToSuperview().offset(UIConstants.marginLeft)
                make.centerY.equalTo(self)
                make.width.equalTo(24)
                make.height.equalTo(24)
            }
            
            addSubview(titleLabel)
            
            titleLabel.text = title
            titleLabel.font = UIFont.boldSystemFont(ofSize: 18)
            titleLabel.textAlignment = .center
            titleLabel.snp.makeConstraints { make in
                make.centerX.equalToSuperview()
                make.width.equalTo(200)
                make.top.bottom.equalToSuperview()
            }
        }
        else {
            addSubview(titleLabel)
            
            titleLabel.text = title
            titleLabel.font = UIFont.boldSystemFont(ofSize: 18)
            titleLabel.textAlignment = .center
            
            titleLabel.snp.makeConstraints { make in
                make.centerX.equalToSuperview()
                make.bottom.equalToSuperview().inset(10)
            }
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    //
    func searchBarShouldBeginEditing(_ searchBar: UISearchBar) -> Bool {
        onSearchBarTapped?()
        return false
    }
}
