//
//  ProfileViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit
import Tabman
import Pageboy

class ProfileViewController: SFBaseViewController {
    private let navBar = AppNavigationBar(type: .profile)
    
    private lazy var assetHeader: TotalAssetView = {
        let view = TotalAssetView(frame: .zero, bShowBottomLine: false)
        return view
    }()
    
    private lazy var buttonsView: ThreeButtonsView = {
        let v = ThreeButtonsView(frame: .zero, icons: [UIImage(named: "icon_barcode"), UIImage(named: "icon_send"), UIImage(named: "icon_dollar")])
        v.button1.addAction(UIAction { _ in
            let dst = ReceiveViewController()
            self.present(dst, animated: true)
        }, for: .touchUpInside)
        v.button2.addAction(UIAction { _ in
            let dst = TransferViewController()
            self.present(dst, animated: true)
        }, for: .touchUpInside)
        v.button3.addAction(UIAction { _ in
//            let dst = TopupViewController()
//            self.present(dst, animated: true)
            
            let dst = CommonWebViewController()
            self.navigationController?.pushViewController(dst, animated: true)
            
        }, for: .touchUpInside)
        return v
    }()
    
    private lazy var profileTabVC = ProfileTabViewController()
    
    private var assetsObserver: NSObjectProtocol?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        assetsObserver = AppNotificationCenter.shared.observe(.totalAssetsUpdated, using: { [weak self] noti in
            guard let self = self else { return }
            if let value = noti.userInfo?["value"] as? Double {
                self.assetHeader.label1.text = "Total Value".localized()
                self.assetHeader.label2.text = "$\(String(format: "%.2f", value))"
            }
        })
    }
    
    deinit {
        if let assetsObserver = assetsObserver {
            AppNotificationCenter.shared.remove(assetsObserver)
        }
    }
    
    override func setupViews() {
        super.setupViews()
        
        view.addSubview(navBar)
        navBar.backgroundColor = .systemBackground
        navBar.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top)
            make.left.equalToSuperview()
            make.right.equalToSuperview()
            make.height.equalTo(UIConstants.navBarHeight)
        }
        navBar.rightButton.addAction(UIAction { _ in
            let dst = SettingsViewController()
            self.navigationController?.pushViewController(dst, animated: true)
        }, for: .touchUpInside)
        
        //
        view.addSubview(assetHeader)
        assetHeader.snp.makeConstraints { make in
            make.top.equalTo(navBar.snp.bottom)
            make.left.equalToSuperview()
            make.right.equalToSuperview()
            make.height.equalTo(TotalAssetView.height)
        }
        
        //
        view.addSubview(buttonsView)
        buttonsView.snp.makeConstraints { make in
            make.top.equalTo(assetHeader.snp.bottom)
            make.left.equalToSuperview()
            make.right.equalToSuperview()
            make.height.equalTo(ThreeButtonsView.heightWithIcon)
        }
        buttonsView.addBottomLine()
        
        // tabs
        addChild(profileTabVC)
        view.addSubview(profileTabVC.view)
        profileTabVC.didMove(toParent: self)

        profileTabVC.view.snp.makeConstraints { make in
            make.top.equalTo(buttonsView.snp.bottom)
            make.left.right.bottom.equalToSuperview()
        }
    }
}

private class ThreeButtonsView: UIView {
    
    static let heightWithIcon: CGFloat = 60 + 20
    
    var button1 = UIButton(type: .custom)
    var button2 = UIButton(type: .custom)
    var button3 = UIButton(type: .custom)
    
    private var icons: [UIImage?]?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    init(frame: CGRect, icons: [UIImage?]) {
        super.init(frame: frame)
        self.icons = icons
        commonInit()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func commonInit() {
        if icons != nil {
            button1 = VerticalIconButton(icon: icons![0], title: "Receive".localized())
            button2 = VerticalIconButton(icon: icons![1], title: "Transfer".localized())
            button3 = VerticalIconButton(icon: icons![2], title: "Top Up".localized())
        }
        addSubview(button1)
        addSubview(button2)
        addSubview(button3)
        
        self.backgroundColor = .systemBackground
        
        let margin = (UIScreen.main.bounds.width - 300 - 2 * UIConstants.marginLeft) / 3
        
        let height = icons != nil ? 60 : 40
        button2.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(0)
            make.centerX.equalToSuperview()
            make.width.equalTo(100)
            make.height.equalTo(height)
        }
        button1.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(0)
            make.right.equalTo(button2.snp.left).offset(-margin)
            make.width.equalTo(100)
            make.height.equalTo(height)
        }
        button3.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(0)
            make.left.equalTo(button2.snp.right).offset(margin)
            make.width.equalTo(100)
            make.height.equalTo(height)
        }
    }
}

class VerticalIconButton: UIButton {
    
    private let iconView = UIImageView()
    private let titleLabelView = UILabel()
    private let stackView = UIStackView()

    init(icon: UIImage?, title: String) {
        super.init(frame: .zero)
        setup(icon: icon, title: title)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup(icon: nil, title: "")
    }

    private func setup(icon: UIImage?, title: String) {
        stackView.isUserInteractionEnabled = false
        // 图标设置
        let icon2 = icon?.resized(to: CGSize(width: 24, height: 24))
        iconView.backgroundColor = .label
        iconView.contentMode = .center
        iconView.layer.masksToBounds = true
        iconView.layer.cornerRadius = 18.0
        iconView.tintColor = .systemBackground
        iconView.image = icon2?.withRenderingMode(.alwaysTemplate)
        iconView.widthAnchor.constraint(equalToConstant: 36).isActive = true
        iconView.heightAnchor.constraint(equalToConstant: 36).isActive = true

        // 文本设置
        titleLabelView.text = title
        titleLabelView.font = UIFont.appFont(size: 14, weight: .semibold)
        titleLabelView.textColor = .label
        titleLabelView.textAlignment = .center

        // stack view 设置
        stackView.axis = .vertical
        stackView.alignment = .center
        stackView.spacing = 6
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.addArrangedSubview(iconView)
        stackView.addArrangedSubview(titleLabelView)

        addSubview(stackView)

        // 设置 stackView 居中并填满按钮
        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: self.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: self.centerYAnchor)
        ])
    }

    /// 可更新标题
    func updateTitle(_ title: String) {
        titleLabelView.text = title
    }

    /// 可更新图标
    func updateIcon(_ image: UIImage?) {
        iconView.image = image
    }
}
