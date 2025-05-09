//
//  TopupViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit

class TopupViewController: SFBaseViewController {
    
//    private lazy var closeBtn: UIButton = {
//        let btn = UIButton(type: .custom)
//        btn.backgroundColor = .quaternaryLabel
//        btn.layer.masksToBounds = true
//        btn.layer.cornerRadius = 20
//        btn.addAction(UIAction { _ in
//            self.dismiss(animated: true)
//        }, for: .touchUpInside)
//        return btn
//    }()
//    
//    private lazy var titleLabel: UILabel = {
//        let label = UILabel()
//        label.textColor = .label
//        label.font = UIFont.appTitle
//        label.textAlignment = .center
//        return label
//    }()
    
    private lazy var navBar: AppNavigationBar = {
        let view = AppNavigationBar(type: .presentModal, title: "Top Up")
        return view
    }()
    
    private let selector = SelectorView(frame: .zero, type: .small)
    private var textField: UITextField = {
        let tf = UITextField()
        tf.isEnabled = false
        tf.placeholder = "$100"
        tf.textColor = .label
        tf.font = UIFont.appFont(size: 50, weight: .semibold)
        tf.textAlignment = .center
        return tf
    }()
    private let numPad = NumericKeyboardView()
    private var strValue = ""
    
    private lazy var slider: MTSlideToOpenView = {
        let view = MTSlideToOpenView()
        view.delegate = self
        view.sliderViewTopDistance = 0
        view.sliderCornerRadius = 28
        view.textColor = .systemBackground
        view.thumbnailColor = .systemBackground
        view.slidingColor = .label
        view.sliderBackgroundColor = .quaternaryLabel
        return view
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
    }
    
    override func setupViews() {
        super.setupViews()
        
        //
//        view.addSubview(closeBtn)
//        closeBtn.snp.makeConstraints { make in
//            make.width.equalTo(40)
//            make.height.equalTo(40)
//            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(20)
//            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
//        }
//        
//        //
//        view.addSubview(titleLabel)
//        titleLabel.snp.makeConstraints { make in
//            make.width.equalTo(120)
//            make.height.equalTo(40)
//            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(20)
//            make.centerX.equalToSuperview()
//        }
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
        
        //
        view.addSubview(selector)
        selector.snp.makeConstraints { make in
            make.width.equalTo(SelectorView.size(type: .small).width)
            make.height.equalTo(SelectorView.size(type: .small).height)
            make.top.equalTo(navBar.snp.bottom).offset(40)
            make.centerX.equalToSuperview()
        }
        
        //
        view.addSubview(textField)
        textField.snp.makeConstraints { make in
            make.width.equalTo(200)
            make.height.equalTo(50)
            make.top.equalTo(selector.snp.bottom).offset(40)
            make.centerX.equalToSuperview()
        }
        
        //
        view.addSubview(numPad)
        numPad.backgroundColor = .red
        numPad.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(30)
            make.right.equalToSuperview().offset(-30)
            make.top.equalTo(textField.snp.bottom).offset(20)
            make.height.equalTo(numPad.snp.width)
        }
        numPad.onNumberTapped = { str in
            self.strValue += str
            self.textField.text = "$\(self.strValue)"
        }
        numPad.onDeleteTapped = {
            if !self.strValue.isEmpty {
                self.strValue.removeLast()
                self.textField.text = "$\(self.strValue)"
                if self.strValue.isEmpty { self.textField.text = "" }
            } else {
                self.textField.text = ""
            }
        }
        
        //
        view.addSubview(slider)
        slider.snp.makeConstraints { make in
//            make.left.equalToSuperview().offset(30)
//            make.right.equalToSuperview().offset(-30)
            make.top.equalTo(numPad.snp.bottom).offset(20)
            make.width.equalTo(317)
            make.height.equalTo(56)
            make.centerX.equalToSuperview()
        }
    }
    
    override func updateLocalizedText() {
        super.updateLocalizedText()
        self.navBar.titleLabel.text = "Top Up".localized()
        slider.labelText = "Swipe to Top Up".localized()
    }
}

extension TopupViewController: MTSlideToOpenDelegate {
    func mtSlideToOpenDelegateDidFinish(_ sender: MTSlideToOpenView) {
        print("fjkdlsfjldjfldsjfkldjfksldfjdlskfjdlk")
    }
}
