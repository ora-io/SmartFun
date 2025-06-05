//
//  CreationDetailViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-06-01.
//

import UIKit

class CreateDetailViewController: SFBaseViewController {
    
    private var navBar = AppNavigationBar(type: .back)
    private var balanceView = TokenBalanceView()
    
    private var feeView = UIView()
    private var creationFeeView = IconTitleSubtitleView(type: .horizontal, bShowImage: false)
    private var initialBuyFeeView = IconTitleSubtitleView(type: .horizontal, bShowImage: false)
    private var gasFeeView = IconTitleSubtitleView(type: .horizontal, bShowImage: false)
    private var totalFeeView = IconTitleSubtitleView(type: .horizontal, bShowImage: false)
    
    private var bLoading = true
    private var ethBalance: Double?
    private var oraBalance: Double?
    private var creationFee: Double?
    private var gasPrice: Double?
    
    private var confirmBtn: UIButton = {
        let btn = UIButton(type: .custom)
        btn.backgroundColor = .label
        btn.setTitleColor(.systemBackground, for: .normal)
        btn.layer.masksToBounds = true
        btn.layer.cornerRadius = 10.0
        btn.isSkeletonable = true
        return btn
    }()
    
    private lazy var feeLabel: UILabel = {
        let l = UILabel()
        l.isSkeletonable = true
        l.textColor = .label
        l.font = UIFont.appFont(size: 16, weight: .semibold)
        return l
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.balanceView.amountTf.becomeFirstResponder()
        
        
        // 首先查询ETH余额
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            self.showLoading()
            Task {
//                self.ethBalance = await TokenCreationService.shared.checkOraOrEthBalance(bETH: true)
                self.oraBalance = await TokenCreationService.shared.checkOraOrEthBalance()
                self.creationFee = try? await TokenCreationService.shared.fetchAIMemeFactoryData()
                let gas = try? await TokenCreationService.shared.estimateGas()
                self.gasPrice = await try? TokenCreationService.shared.calculateTotalGasFee(gasLimit: gas!)
                
                self.bLoading = false
                self.hideLoading()
                self.updateLocalizedText()
                self.updateTokenInfo()
                
            }
        }
    }
    
    override func setupViews() {
        super.setupViews()
        
        //
        view.addSubview(navBar)
        navBar.leftButton.addAction(UIAction { _ in
            self.dismiss(animated: true)
        }, for: .touchUpInside)
        navBar.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide)
            make.left.right.equalToSuperview()
            make.height.equalTo(UIConstants.navBarHeight)
        }
        
        //
        view.addSubview(balanceView)
        balanceView.isSkeletonable = true
        balanceView.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.top.equalTo(navBar.snp.bottom).offset(20)
            make.height.equalTo(TokenBalanceView.height)
        }
        balanceView.onNameTapped = {
            self.showTokenList()
        }
        
        // Trading fee
        view.addSubview(feeLabel)
        feeLabel.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.top.equalTo(balanceView.snp.bottom).offset(30)
            make.height.equalTo(20)
        }
        
        //
        let feeViewHeight: CGFloat = 40.0
        view.addSubview(feeView)
        feeView.isSkeletonable = true
        feeView.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.top.equalTo(feeLabel.snp.bottom).offset(20)
            make.height.equalTo(feeViewHeight * 4)
        }
        
        // Creation fee
        feeView.addSubview(creationFeeView)
        creationFeeView.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.top.equalToSuperview()
            make.height.equalTo(feeViewHeight)
        }
        
        // Initial Buy
        feeView.addSubview(initialBuyFeeView)
        initialBuyFeeView.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.top.equalTo(creationFeeView.snp.bottom)
            make.height.equalTo(feeViewHeight)
        }
        
        // Gas fee
        feeView.addSubview(gasFeeView)
        gasFeeView.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.top.equalTo(initialBuyFeeView.snp.bottom)
            make.height.equalTo(feeViewHeight)
        }
        
        feeView.addSubview(totalFeeView)
        totalFeeView.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.top.equalTo(gasFeeView.snp.bottom)
            make.height.equalTo(feeViewHeight)
        }
        
        // setup color
        setupFeeFont([creationFeeView.titleLabel, creationFeeView.subtitleLabel])
        setupFeeFont([initialBuyFeeView.titleLabel, initialBuyFeeView.subtitleLabel])
        setupFeeFont([gasFeeView.titleLabel, gasFeeView.subtitleLabel])
        
        // Confirm button
        view.addSubview(confirmBtn)
        confirmBtn.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.height.equalTo(50)
            make.top.equalTo(feeView.snp.bottom).offset(40)
        }
    }
    
    override func updateLocalizedText() {
        if bLoading { return }
        
        self.feeLabel.text = "Trading fee".localized()
        self.confirmBtn.setTitle("Confirm".localized(), for: .normal)
        creationFeeView.titleLabel.text = "Creation Fee".localized()
        initialBuyFeeView.titleLabel.text = "Initial Buy".localized()
        gasFeeView.titleLabel.text = "Gas Fee".localized()
        totalFeeView.titleLabel.text = "Total".localized()
        
//        creationFeeView.subtitleLabel.text = "1 ORA"
//        initialBuyFeeView.subtitleLabel.text = "0 ORA"
//        gasFeeView.subtitleLabel.text = "406.04966 ORA"
//        totalFeeView.subtitleLabel.text = "407.04966 ORA"
    }
    
    private func setupFeeFont(_ label: [UILabel]) {
        for obj in label {
            obj.textColor = .secondaryLabel
        }
    }
    
    override func showLoading() {
        self.feeLabel.showAnimatedGradientSkeleton()
        self.balanceView.showAnimatedGradientSkeleton()
        self.feeView.showAnimatedGradientSkeleton()
        self.confirmBtn.showAnimatedGradientSkeleton()
    }
    
    override func hideLoading() {
        //
        feeView.layer.masksToBounds = true
        feeView.layer.cornerRadius = 8.0
        feeView.layer.borderWidth = 1.0
        feeView.layer.borderColor = UIColor.quaternaryLabel.cgColor
        
        balanceView.layer.masksToBounds = true
        balanceView.layer.cornerRadius = 8.0
        balanceView.layer.borderWidth = 1.0
        balanceView.layer.borderColor = UIColor.quaternaryLabel.cgColor
        
        balanceView.amountTf.placeholder = "0.00"
        balanceView.balanceLabel.text = ""//"Balance: 1,444,444.48574839 ORA"
        
        self.feeLabel.hideSkeleton()
        self.balanceView.hideSkeleton()
        self.feeView.hideSkeleton()
        self.confirmBtn.hideSkeleton()
    }
    
    // MARK: -
    private func updateTokenInfo() {
        self.balanceView.iconIV.image = UIImage(named: "ora")
        self.balanceView.nameLabel.text = "ORA"
        if let balance = self.oraBalance?.formattedWithCommasAndTwoDecimals() {
#if DEBUG
            self.balanceView.balanceLabel.text = "\(balance) ORA -> Base sepolia"
#else
            self.balanceView.balanceLabel.text = "\(balance) ORA"
#endif
        }
        if let fee = self.creationFee {
            self.creationFeeView.subtitleLabel.text = "\(fee) ORA"
        }
    }

    private func showTokenList() {
        let vc = AvailableTokensViewController()
        vc.modalPresentationStyle = .pageSheet
        if let sheet = vc.sheetPresentationController {
            sheet.detents = [.medium()]
            sheet.preferredCornerRadius = 0  // 去掉圆角
            sheet.prefersGrabberVisible = true
        }
        self.present(vc, animated: true)
    }
}

class TokenBalanceView: UIView {
    
    static let height: CGFloat = 10 + 30 + 4 + 20 + 10
    
    var onNameTapped: (() -> Void)?
    
    lazy var amountTf: UITextField = {
        let tf = UITextField()
        tf.textColor = .label
        tf.font = UIFont.appFont(size: 18, weight: .semibold)
        tf.keyboardType = .decimalPad
        tf.isSkeletonable = true
        return tf
    }()
    
    lazy var balanceLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.appCaption
        l.textColor = .secondaryLabel
        l.isSkeletonable = true
        return l
    }()
    
    lazy var iconIV: UIImageView = {
        let iv = UIImageView()
        iv.isSkeletonable = true
        return iv
    }()
    
    lazy var nameLabel: UILabel = {
        let l = UILabel()
        l.textAlignment = .left
        l.textColor = .label
        l.font = UIFont.appFont(size: 16, weight: .semibold)
        l.isSkeletonable = true
        return l
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }
    
    private func commonInit() {
        self.isSkeletonable = true
        // name label
        addSubview(nameLabel)
        nameLabel.setContentHuggingPriority(.required, for: .horizontal)
        nameLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        nameLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
            make.height.equalTo(20)
//            make.width.equalTo(100)
            make.width.lessThanOrEqualTo(80)
        }
        
        //
        addSubview(iconIV)
        iconIV.snp.makeConstraints { make in
            make.width.height.equalTo(24)
            make.centerY.equalToSuperview()
            make.right.equalTo(nameLabel.snp.left).offset(-5)
        }
        
        // balance label
        addSubview(balanceLabel)
        balanceLabel.snp.makeConstraints { make in
//            make.top.equalTo(amountTf.snp.bottom)
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.height.equalTo(20)
//            make.width.equalTo(200)
            make.bottom.equalToSuperview().offset(-10)
            make.right.equalTo(iconIV.snp.left).offset(-30)
        }
        
        // textfield
        addSubview(amountTf)
        amountTf.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(10)
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.height.equalTo(30)
            make.right.equalTo(iconIV.snp.left).offset(-30)
            
        }
        
        //
        let gesture1 = UITapGestureRecognizer(target: self, action: #selector(nameOrIvTapped))
        nameLabel.isUserInteractionEnabled = true
        nameLabel.addGestureRecognizer(gesture1)
        let gesture2 = UITapGestureRecognizer(target: self, action: #selector(nameOrIvTapped))
        iconIV.isUserInteractionEnabled = true
        iconIV.addGestureRecognizer(gesture2)
        
    }
    
    @objc private func nameOrIvTapped() {
        self.onNameTapped?()
    }
}
