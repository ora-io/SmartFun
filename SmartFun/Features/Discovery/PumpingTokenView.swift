//
//  PumpingTokenView.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-10.
//

import UIKit

class PumpingTokenView: UIView {
    
    static let width: CGFloat = 235
    static let height: CGFloat = 10 + 24 + 10
    
    var imageView: UIImageView = {
        let iv = UIImageView()
        iv.layer.masksToBounds = true
        iv.layer.cornerRadius = 24.0 / 2
        iv.backgroundColor = .red
        return iv
    }()
    
    var label1: UILabel = {
        let l = UILabel()
        l.textColor = .label
        l.font = UIFont.appFont(size: 17, weight: .semibold)
        return l
    }()
    
    var label2: UILabel = {
        let l = UILabel()
//        l.text = "▲ 100.00%"
        l.textColor = .label
        l.font = UIFont.appCaption
        l.textAlignment = .right
        return l
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func commonInit() {
        self.backgroundColor = .systemBackground
        self.layer.masksToBounds = true
        self.layer.borderColor = UIConstants.seperatorLineColor.cgColor
        self.layer.borderWidth = UIConstants.borderWidth
        self.layer.cornerRadius = 20.0
        
        addSubview(imageView)
        addSubview(label1)
        addSubview(label2)
        
        imageView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(10)
            make.left.equalToSuperview().offset(10)
            make.width.equalTo(24)
            make.height.equalTo(24)
        }
        
        label1.snp.makeConstraints { make in
            make.left.equalTo(imageView.snp.right).offset(10)
            make.centerY.equalToSuperview()
            make.height.equalTo(20)
            make.width.equalTo(90)
        }
        
        label2.snp.makeConstraints { make in
            make.left.equalTo(label1.snp.right).offset(10)
            make.centerY.equalToSuperview()
            make.height.equalTo(20)
            make.right.equalToSuperview().offset(-10)
        }
    }
    
    func setupTokenData(_ token: TokenItem) {
        label1.text = token.name
        var marketcap = ""
        if let value = token.market_cap_usd {
            marketcap = "$\(value)"
        }
        label2.text = marketcap
        
        if let url = token.buildAvatarUrl() {
            let request = URLRequest(url: url)
            imageView.kf.setImage(with: url) { result in
                switch result {
                case .failure(let err):
                    print("downlaod image failed: \(err.localizedDescription)")
                case .success(_):
                    print()
                }
            }
        }
    }
}
