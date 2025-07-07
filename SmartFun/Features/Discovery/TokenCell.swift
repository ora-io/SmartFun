//
//  TokenCell.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit
import Kingfisher

class TokenCell: UITableViewCell {
    
    static let height: CGFloat = 20 + 44 + 20
    
    var avatarIV: UIImageView = {
        let iv = UIImageView()
        iv.layer.masksToBounds = true
        iv.layer.cornerRadius = 44 / 2
        iv.isSkeletonable = true
        return iv
    }()
    
    var subIV: UIImageView = {    // 用于显示网络
        let iv = UIImageView()
//        iv.layer.masksToBounds = true
//        iv.layer.cornerRadius = 20 / 2
//        iv.isSkeletonable = true
        iv.isHidden = true
        return iv
    }()
    
    var nameLabel: UILabel = {
        let label = UILabel()
        label.textColor = .label
        label.adjustsFontSizeToFitWidth = true
        label.font = UIFont.appFont(size: 16, weight: .semibold)
        label.isSkeletonable = true
        label.numberOfLines = 1
        return label
    }()
    
    var captionLabel: UILabel = {
        let label = UILabel()
        label.textColor = .label
        label.adjustsFontSizeToFitWidth = true
        label.font = UIFont.appCaption
        label.textColor = .secondaryLabel
        label.numberOfLines = 1
        label.isSkeletonable = true
        return label
    }()
    
    var rightLabel1: UILabel = {
        let label = UILabel()
        label.textColor = .label
        label.font = UIFont.appFont(size: 16, weight: .semibold)
        label.adjustsFontSizeToFitWidth = true
        label.textAlignment = .right
        label.numberOfLines = 1
        label.isSkeletonable = true
        return label
    }()
    
    var rightLabel2: UILabel = {
        let label = UILabel()
        label.textColor = .label
        label.font = UIFont.appFont(size: 13)
        label.adjustsFontSizeToFitWidth = true
        label.textAlignment = .right
        label.numberOfLines = 1
        label.isSkeletonable = true
        return label
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        self.backgroundColor = .systemBackground
        self.isSkeletonable = true
        contentView.isSkeletonable = true
        contentView.addSubview(avatarIV)
        contentView.addSubview(subIV)
        contentView.addSubview(nameLabel)
        contentView.addSubview(captionLabel)
        contentView.addSubview(rightLabel1)
        contentView.addSubview(rightLabel2)
        
        avatarIV.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(20)
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.width.equalTo(44)
            make.height.equalTo(44)
        }
        
        subIV.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(20 - 8)
            make.right.equalTo(avatarIV.snp.right).offset(4)
            make.width.equalTo(16)
            make.height.equalTo(16)
        }
        
        //
        
        nameLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(20)
            make.left.equalTo(avatarIV.snp.right).offset(15)
            make.width.equalTo(200)
            make.height.equalTo(24)
        }
        
        captionLabel.snp.makeConstraints { make in
            make.left.equalTo(avatarIV.snp.right).offset(15)
            make.width.equalTo(200)
            make.height.equalTo(20)
            make.bottom.equalToSuperview().offset(-20)
        }
        
        rightLabel1.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(20)
            make.right.equalToSuperview().offset(-10)
            make.width.equalTo(100)
            make.height.equalTo(24)
        }
        
        rightLabel2.snp.makeConstraints { make in
            make.bottom.equalToSuperview().offset(-20)
            make.right.equalToSuperview().offset(-10)
            make.width.equalTo(100)
            make.height.equalTo(20)
        }
        layoutIfNeeded()
        self.contentView.layoutIfNeeded()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        self.contentView.layoutIfNeeded()
    }
    
    /// smart.fun 资产
    func updateCellWithSFToken(_ token: TokenItem) {
        nameLabel.text = token.name
        if let cap = token.market_cap_usd {
            captionLabel.text = "$\(cap.formattedMarketCap()) MKT CAP"
        }
        if let price = token.coin_price_usd {
            rightLabel1.text = "$\(price.formattedPrice())"
        }

        if let url = token.buildAvatarUrl() {
            avatarIV.kf.setImage(with: url, placeholder: UIImage(named: "logo"))
        }
        else {
            avatarIV.image = UIImage(named: "logo")
        }
    }
    
    func updateCellWithUserHoldingItem(_ item: UserHoldingItem) {
        if let tokenItem = item.token_info {
            if let amount = item.holding_amount?.truncateDecimal() {
                nameLabel.text = "\(amount) \(tokenItem.symbol)"
            } else {
                nameLabel.text = "\(tokenItem.symbol)"
            }
            
            if let url = tokenItem.buildAvatarUrl() {
                avatarIV.kf.setImage(with: url, placeholder: UIImage(named: "logo"))
            }
            else {
                avatarIV.image = UIImage(named: "logo")
            }
            
            if let price = tokenItem.coin_price_usd {
                captionLabel.text = "$\(price.formattedPrice())"
            }
        }
        if let total = item.current_value {
            rightLabel1.text = "$\(total.truncateDecimal(maxDecimalPlaces: 2))"
        }
    }
    
    /// 通用资产
    func updateCellWithHoldingToken(_ asset: HoldingTokenModel) {
        nameLabel.text = "\(asset.readableBalance?.truncateDecimal() ?? "") \(asset.tokenAttr?.nameAndSymbol().0 ?? "")"
        if let symbol = asset.tokenAttr?.nameAndSymbol().1.lowercased() {
            avatarIV.image = UIImage(named: "\(symbol)")
            
            if asset.chain == .base {
                subIV.isHidden = false
                subIV.image = UIImage(named: "base")
            } else {
                subIV.isHidden = true
            }
            /////////////////////////////////////////
            subIV.isHidden = true
            
        } else {
            avatarIV.image = nil
        }
        
        if let price = asset.price {
            rightLabel1.text = "$\(price)"
            if let amount = Double(asset.readableBalance ?? "0") {
                captionLabel.text = String(format: "$%.2f", price * amount)
            } else {
                captionLabel.text = ""
            }
        } else {
            rightLabel1.text = ""
            captionLabel.text = ""
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
