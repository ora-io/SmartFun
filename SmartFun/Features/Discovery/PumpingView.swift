//
//  PumpingView.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit

class PumpingView: UIView {
    
    static let height: CGFloat = 150
    
    var label: UILabel = {
        let l = UILabel()
        l.textColor = .label
        l.text = "Pumping"
        l.font = UIFont.appTitle
        return l
    }()
    
    var scrollView: UIScrollView = {
        let sc = UIScrollView()
        sc.showsVerticalScrollIndicator = false
        sc.showsHorizontalScrollIndicator = false
        return sc
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .systemBackground
        self.addBottomLine()
        
        self.addSubview(label)
        self.addSubview(scrollView)
        
        label.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.top.equalToSuperview().offset(20)
            make.width.equalTo(200)
            make.height.equalTo(30)
        }
        
        scrollView.snp.makeConstraints { make in
            make.top.equalTo(label.snp.bottom)
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.right.equalToSuperview().offset(0)
            make.bottom.equalToSuperview()
            make.height.equalTo(PumpingView.height - 20 - 30)
        }
        
        setupData()
    }
    
    func setupData() {
        var offx = 0.0
        let offy = (PumpingView.height - 20 - 30 - PumpingTokenView.height) / 2
        for i in 0...10 {
            let v = PumpingTokenView(frame: CGRect(x: offx, y: offy, width: PumpingTokenView.width, height: PumpingTokenView.height))
            scrollView.addSubview(v)
            offx += PumpingTokenView.width + 10.0
        }
        print("offx = \(offx)")
        scrollView.contentSize = CGSize(width: offx, height: scrollView.frame.size.height)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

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
        l.text = "MOODENG"
        l.textColor = .label
        l.font = UIFont.appFont(size: 17, weight: .semibold)
        return l
    }()
    
    var label2: UILabel = {
        let l = UILabel()
        l.text = "▲ 100.00%"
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
}
