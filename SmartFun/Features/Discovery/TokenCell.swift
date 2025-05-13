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
//        iv.backgroundColor = .red
        iv.isSkeletonable = true
        return iv
    }()
    
    var nameLabel: UILabel = {
        let label = UILabel()
        label.textColor = .label
//        label.text = "Fartcoin"
        label.font = UIFont.appFont(size: 16, weight: .semibold)
        label.isSkeletonable = true
        label.numberOfLines = 1
        return label
    }()
    
    var captionLabel: UILabel = {
        let label = UILabel()
        label.textColor = .label
//        label.text = "$1.2B MKT CAP"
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
//        label.text = "▲ $1.20"
        label.textAlignment = .right
        label.numberOfLines = 1
        label.isSkeletonable = true
        return label
    }()
    
    var rightLabel2: UILabel = {
        let label = UILabel()
        label.textColor = .label
        label.font = UIFont.appFont(size: 13)
//        label.text = "15.73%"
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
        
        nameLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(20)
            make.left.equalTo(avatarIV.snp.right).offset(10)
            make.width.equalTo(150)
            make.height.equalTo(24)
        }
        
        captionLabel.snp.makeConstraints { make in
            make.left.equalTo(avatarIV.snp.right).offset(10)
            make.width.equalTo(150)
            make.height.equalTo(20)
            make.bottom.equalToSuperview().offset(-20)
        }
        
        rightLabel1.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(20)
            make.right.equalToSuperview().offset(-10)
            make.width.equalTo(150)
            make.height.equalTo(24)
        }
        
        rightLabel2.snp.makeConstraints { make in
            make.bottom.equalToSuperview().offset(-20)
            make.right.equalToSuperview().offset(-10)
            make.width.equalTo(150)
            make.height.equalTo(20)
        }
        layoutIfNeeded()
        self.contentView.layoutIfNeeded()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        self.contentView.layoutIfNeeded()
        print("Skeleton height: \(self.frame.height), contentView: \(contentView.frame.height)")
    }
    
    func updateCell(_ token: TokenItem) {
        nameLabel.text = token.name
        if let cap = token.market_cap_usd {
            captionLabel.text = "$\(cap) MKT CAP"
        }
        if let price = token.coin_price_usd {
            rightLabel1.text = "$\(price)"
        }
        if let tmp = token.avatar {
            if let url = URL(string: "https://smart.mypinata.cloud/ipfs/\(tmp)?pinataGatewayToken=-3UjgcRscBvtJHj1QIgF5I9WVm9BUEkzkf8iEYhszpQuTDWVNt3Ov-bwkyWbQMpj") {
                var request = URLRequest(url: url)
                avatarIV.kf.setImage(with: url) { result in
                    switch result {
                    case .failure(let err):
                        print("downlaod image failed: \(err.localizedDescription)")
                    case .success(let img):
                        print()
                    }
               
                }
            }
            else {
                avatarIV.image = nil
            }
        }
        else {
            avatarIV.image = nil
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
