//
//  PumpingView.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit

class PumpingView: UIView {
    
    static let height: CGFloat = 140
    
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
        sc.backgroundColor = .blue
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
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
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
            offx += PumpingTokenView.width + 10
        }
        print("offx = \(offx)")
        scrollView.contentSize = CGSize(width: offx, height: scrollView.frame.size.height)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

class PumpingTokenView: UIView {
    
    static let width: CGFloat = 180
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
        l.font = UIFont.appFont(size: 18, weight: .semibold)
        l.backgroundColor = UIColor.orange
        return l
    }()
    
    var label2: UILabel = {
        let l = UILabel()
        l.text = "▲ 100.00%"
        l.textColor = .label
        l.font = UIFont.appCaption
        l.backgroundColor = UIColor.orange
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
        
        addSubview(imageView)
        addSubview(label1)
        addSubview(label2)
        
        imageView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(10)
            make.left.equalToSuperview().offset(5)
            make.width.equalTo(24)
            make.height.equalTo(24)
        }
    }
}
