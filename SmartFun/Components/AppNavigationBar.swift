//
//  AppNavigationBar.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit

class AppNavigationBar: UIView {
    
    enum BarType {
        case search
        case justBack
    }
    
    let titleLabel = UILabel()
    let leftButton = UIButton(type: .custom)
    let rightButton = UIButton(type: .custom)
    let searchBar = UISearchBar()

    init(type: BarType, title: String? = "") {
        super.init(frame: .zero)

        backgroundColor = .systemBackground
        
        addSubview(leftButton)
        addSubview(rightButton)
        leftButton.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(0)
            make.centerY.equalTo(self)
            make.width.equalTo(24)
            make.height.equalTo(24)
        }
        rightButton.snp.makeConstraints { make in
            make.right.equalToSuperview().inset(0)
            make.centerY.equalTo(self)
            make.width.equalTo(24)
            make.height.equalTo(24)
        }
        
        if type == .search {
            leftButton.setImage(UIImage(named: "icon_history"), for: .normal)
            rightButton.setImage(UIImage(named: "icon_more"), for: .normal)
            addSubview(searchBar)
            searchBar.placeholder = "Search".localized()
//            searchBar.searchTextField.borderStyle = .none
            searchBar.layer.borderWidth = 0
            
            searchBar.snp.makeConstraints { make in
                make.height.equalTo(UIConstants.navBarHeight)
                make.left.equalTo(leftButton.snp.right).offset(10)
                make.right.equalTo(rightButton.snp.left).offset(-10)
                make.centerY.equalToSuperview()
            }
        } else {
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
}
