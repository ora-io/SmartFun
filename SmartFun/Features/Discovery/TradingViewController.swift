//
//  TradingViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-06-28.
//

import UIKit

class TradingViewController: SFBaseViewController {
    
    enum TradingType {
        case topup
        case buy
        case sell
    }
    
    private lazy var navBar: AppNavigationBar = {
        let view = AppNavigationBar(type: .presentModal, title: "")
        return view
    }()
    private lazy var confirmBtn: UIButton = {
        let btn = UIButton(type: .custom)
        btn.backgroundColor = .label
        btn.setTitleColor(.systemBackground, for: .normal)
        btn.layer.masksToBounds = true
        btn.layer.cornerRadius = 10.0
        btn.isSkeletonable = true
        btn.addAction(UIAction { _ in

        }, for: .touchUpInside)
        return btn
    }()
    private var textField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "0"
        tf.textColor = .label
        tf.font = UIFont.appFont(size: 50, weight: .semibold)
        tf.textAlignment = .center
        tf.keyboardType = .decimalPad
        tf.isSkeletonable = true
        return tf
    }()
    private var srcButton: UIButton = {
        let btn = UIButton(type: .custom)
        btn.backgroundColor = .clear
        btn.setTitleColor(.label, for: .normal)
        btn.setTitle("ORA", for: .normal)
        btn.isSkeletonable = true
        btn.addAction(UIAction { _ in

        }, for: .touchUpInside)
        return btn
    }()
    
    private var balanceLabel: UILabel = {
        let label = UILabel()
        label.textColor = .secondaryLabel
        label.font = UIFont.appFont(size: 15)
        label.textAlignment = .right
        label.isSkeletonable = true
        return label
    }()
    
    private var rateView: UIView = {
        let view = UIView()
        view.layer.masksToBounds = true
        view.layer.cornerRadius = 8.0
        view.layer.borderWidth = 1.0
        view.layer.borderColor = UIColor.quaternaryLabel.cgColor
        view.isSkeletonable = true
        return view
    }()
    private var exchangeRateView = IconTitleSubtitleView(type: .horizontal, bShowImage: false)
    private var slippageView = IconTitleSubtitleView(type: .horizontal, bShowImage: false)
    private var amountView = IconTitleSubtitleView(type: .horizontal, bShowImage: false)
    
    var opType: TradingType = .buy
    var targetToken: TokenItem!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.textField.becomeFirstResponder()
    }
    
    override func setupViews() {
        super.setupViews()
        
        //
        view.addSubview(navBar)
        navBar.rightButton.addAction(UIAction { _ in
            self.dismiss(animated: true)
        }, for: .touchUpInside)
        navBar.snp.makeConstraints { make in
            make.width.equalToSuperview()
            make.height.equalTo(44)
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(20)
        }
        
        
        // -----------------------------------------------------------------------------------
        view.addSubview(srcButton)
        srcButton.titleLabel?.font = UIFont.appFont(size: 40, weight: .semibold)
        srcButton.snp.makeConstraints { make in
            make.height.equalTo(50)
            make.top.equalTo(navBar.snp.bottom).offset(40)
            make.width.equalTo(100)
            make.right.equalToSuperview().offset(-UIConstants.marginLeft * 2)
        }
        
        //
        view.addSubview(textField)
        textField.snp.makeConstraints { make in
            make.height.equalTo(50)
            make.top.equalTo(navBar.snp.bottom).offset(40)
            make.left.equalToSuperview().offset(UIConstants.marginLeft * 2)
            make.right.equalTo(srcButton.snp.left).offset(-5)
        }
        
        // -----------------------------------------------------------------------------------
        view.addSubview(balanceLabel)
        balanceLabel.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft * 2)
            make.top.equalTo(textField.snp.bottom).offset(0)
            make.height.equalTo(20)
        }
        
        // -----------------------------------------------------------------------------------
        let feeViewHeight: CGFloat = 40.0
        view.addSubview(rateView)
        rateView.isSkeletonable = true
        rateView.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft * 2)
            make.top.equalTo(balanceLabel.snp.bottom).offset(20)
            make.height.equalTo(feeViewHeight * 3)
        }
        
        rateView.addSubview(exchangeRateView)
        exchangeRateView.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.top.equalToSuperview()
            make.height.equalTo(feeViewHeight)
        }
        
        rateView.addSubview(slippageView)
        slippageView.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.top.equalTo(exchangeRateView.snp.bottom)
            make.height.equalTo(feeViewHeight)
        }
        
        rateView.addSubview(amountView)
        amountView.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.top.equalTo(slippageView.snp.bottom)
            make.height.equalTo(feeViewHeight)
        }
        
        // setup color
        setupFeeFont([exchangeRateView.titleLabel, exchangeRateView.subtitleLabel])
        setupFeeFont([slippageView.titleLabel, slippageView.subtitleLabel])
        setupFeeFont([amountView.titleLabel, amountView.subtitleLabel])
        

        // ------------------------------------------------------------------------------------
        // Confirm button
        view.addSubview(confirmBtn)
        confirmBtn.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft * 2)
            make.height.equalTo(50)
            make.top.equalTo(rateView.snp.bottom).offset(40)
        }
    }
    
    override func updateLocalizedText() {
        super.updateLocalizedText()
        if self.opType == .buy {
            self.confirmBtn.setTitle("Buy".localized(), for: .normal)
        } else {
            self.confirmBtn.setTitle("Sell".localized(), for: .normal)
        }
        
        self.navBar.titleLabel.text = self.targetToken.name
        
        exchangeRateView.titleLabel.text = "Exchange Rate".localized()
        slippageView.titleLabel.text = "Slippage".localized()
        amountView.titleLabel.text = "You Will Get".localized()
        balanceLabel.text = "Balance:".localized()
    }
    
    private func setupFeeFont(_ label: [UILabel]) {
        for obj in label {
            obj.textColor = .secondaryLabel
        }
    }
}
