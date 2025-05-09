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
        case profile
    }
    
    let titleLabel = UILabel()
    var leftButton: UIButton = {
        let btn = UIButton(type: .custom)
        btn.tintColor = .label
        return btn
    }()
    var rightButton: UIButton = {
        let btn = UIButton(type: .custom)
        btn.tintColor = .label
        return btn
    }()
    let searchBar = UISearchBar()

    init(type: BarType, title: String? = "") {
        super.init(frame: .zero)
        backgroundColor = .systemBackground
        
        if type == .search {
            addSubview(leftButton)
            addSubview(rightButton)
            leftButton.snp.makeConstraints { make in
                make.left.equalToSuperview().offset(UIConstants.marginLeft)
                make.centerY.equalTo(self)
                make.width.equalTo(24)
                make.height.equalTo(24)
            }
            rightButton.snp.makeConstraints { make in
                make.right.equalToSuperview().offset(-UIConstants.marginLeft)
                make.centerY.equalTo(self)
                make.width.equalTo(24)
                make.height.equalTo(24)
            }
            
            
            leftButton.setImage(UIImage(named: "icon_history")?.withRenderingMode(.alwaysTemplate), for: .normal)
            rightButton.setImage(UIImage(named: "icon_more")?.withRenderingMode(.alwaysTemplate), for: .normal)
            
            addSubview(searchBar)
            searchBar.placeholder = "Search".localized()
            searchBar.layer.borderWidth = 0
            searchBar.snp.makeConstraints { make in
                make.height.equalTo(UIConstants.navBarHeight)
                make.left.equalTo(leftButton.snp.right).offset(10)
                make.right.equalTo(rightButton.snp.left).offset(-10)
                make.centerY.equalToSuperview()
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
}
