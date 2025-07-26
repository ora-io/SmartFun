//
//  NewsCell.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-07-23.
//

import UIKit
import Kingfisher

class NewsCell: UITableViewCell {
    
    /// 图片比例4:3
    static let cellHeight = 20 + (UIScreen.main.bounds.width - 2 * UIConstants.marginLeft) * 0.75 + 20 + 40 + 10 + 60 + 30 + 50
    
    let newsIV: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        return iv
    }()
    
    let newsTitleLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.appFont(size: 16, weight: .bold)
        l.numberOfLines = 2
        l.textColor = .label
        return l
    }()
    
    let newsDescLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.appBody
        l.numberOfLines = 3
        l.textColor = .label
        return l
    }()
    
    let newsButton: UIButton = {
        let btn = UIButton(type: .custom)
        btn.titleLabel?.font = UIFont.appBody
        btn.setTitleColor(.label, for: .normal)
        return btn
    }()
    
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        commonInit()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }
    
    private func commonInit() {
        contentView.addSubview(newsIV)
        newsIV.backgroundColor = .red
        newsIV.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.top.equalToSuperview().offset(20)
            make.height.equalTo((UIScreen.main.bounds.width - 2 * UIConstants.marginLeft) * 0.75)
        }
        
        contentView.addSubview(newsTitleLabel)
        newsTitleLabel.backgroundColor = .yellow
        newsTitleLabel.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.top.equalTo(newsIV.snp.bottom).offset(20)
            make.height.equalTo(40)
        }
        
        contentView.addSubview(newsDescLabel)
        newsDescLabel.backgroundColor = .red
        newsDescLabel.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.top.equalTo(newsTitleLabel.snp.bottom).offset(10)
            make.height.equalTo(60)
        }
        
        contentView.addSubview(newsButton)
        newsButton.backgroundColor = .yellow
        newsButton.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.top.equalTo(newsDescLabel.snp.bottom).offset(30)
            make.height.equalTo(50)
            make.width.equalTo(180)
        }
    }
    
    func updateData(_ data: GlobalNewsModel) {
        if let tmp = data.image, let url = URL(string: tmp) {
            newsIV.kf.setImage(with: url)
        }
        newsTitleLabel.text = data.title
        newsDescLabel.text = data.description
        newsButton.setTitle("Launch Token".localized(), for: .normal)
    }
}
