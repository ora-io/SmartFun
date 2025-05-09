//
//  CreateViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit

class CreateViewController: SFBaseViewController {
    private lazy var tokenIV: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(named: "icon_gallery")
        iv.layer.masksToBounds = true
        iv.layer.cornerRadius = 50.0
        return iv
    }()
    
    private lazy var chainSelector = SelectorView(frame: .zero, type: .large)
    private lazy var nameInputView = VerticalInputView()
    private lazy var tickerInputView = VerticalInputView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func setupViews() {
        super.setupViews()
        
        view.addSubview(tokenIV)
        tokenIV.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(20)
            make.centerX.equalToSuperview()
            make.width.equalTo(100)
            make.height.equalTo(100)
        }
        
        //
        view.addSubview(nameInputView)
        view.addSubview(tickerInputView)
        
        nameInputView.snp.makeConstraints { make in
            make.top.equalTo(tokenIV.snp.bottom).offset(20)
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.right.equalTo(tickerInputView.snp.left).offset(-20)
            make.height.equalTo(VerticalInputView.height)
        }
        tickerInputView.snp.makeConstraints { make in
            make.top.equalTo(tokenIV.snp.bottom).offset(20)
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
            make.left.equalTo(nameInputView.snp.left).offset(20)
            make.height.equalTo(VerticalInputView.height)
        }
    }
}
