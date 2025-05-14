//
//  PumpingView.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit

class LabelScrollView: UIView {
    
    static let height: CGFloat = 150
    
    var onSubviewTapped: ((Int) -> Void)?
    
    var label: UILabel = {
        let l = UILabel()
        l.textColor = .label
        l.font = UIFont.appTitle
        l.numberOfLines = 1
        l.isSkeletonable = true
        return l
    }()
    
    var scrollView: UIScrollView = {
        let sc = UIScrollView()
        sc.showsVerticalScrollIndicator = false
        sc.showsHorizontalScrollIndicator = false
        sc.isSkeletonable = true
        return sc
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        self.commonInit(bShowLine: true)
    }
    
    init(frame: CGRect, bShowBottomLine: Bool) {
        super.init(frame: frame)
        self.commonInit(bShowLine: bShowBottomLine)
    }
    
    private func commonInit(bShowLine: Bool) {
        backgroundColor = .systemBackground
        self.isSkeletonable = true
        
        if bShowLine { self.addBottomLine() }
        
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
            make.height.equalTo(LabelScrollView.height - 20 - 30)
        }
    }
    
    func setupData(_ list: [TokenItem]) {
        var offx = 0.0
        let offy = (LabelScrollView.height - 20 - 30 - PumpingTokenView.height) / 2
        for (idx, token) in list.enumerated() {
            let v = PumpingTokenView(frame: CGRect(x: offx, y: offy, width: PumpingTokenView.width, height: PumpingTokenView.height))
            v.setupTokenData(token)
            scrollView.addSubview(v)
            offx += PumpingTokenView.width + 10.0
            
            let tap = MyTapGestureRecognizer(target: self, action: #selector(viewTapped(gesture: )))
            tap.idx = idx
            v.isUserInteractionEnabled = true
            v.addGestureRecognizer(tap)
        }
        print("offx = \(offx)")
        scrollView.contentSize = CGSize(width: offx, height: scrollView.frame.size.height)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    @objc private func viewTapped(gesture: MyTapGestureRecognizer) {
        onSubviewTapped?(gesture.idx)
    }
}


class MyTapGestureRecognizer: UITapGestureRecognizer {
    var idx: Int!
}
