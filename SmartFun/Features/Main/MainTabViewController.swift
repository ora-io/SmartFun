//
//  MainTabViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit
import metamask_ios_sdk

class MainTabViewController: UITabBarController {
    override func viewDidLoad() {
        super.viewDidLoad()
        viewControllers = [
            createNavController(for: TrendsTabViewController(), title: "News".localized(), imageName: "newspaper"),
            createNavController(for: DiscoveryViewController(), title: "Discovery".localized(), imageName: "house"),
            createNavController(for: CreateViewController(), title: "Create".localized(), imageName: "square.and.pencil"),
            createNavController(for: ProfileViewController(), title: "Profile".localized(), imageName: "person")
        ]
        tabBar.tintColor = .label
        tabBar.backgroundColor = .systemBackground
        tabBar.delegate = self
        
        // 强制关闭系统默认样式
        tabBar.standardAppearance = {
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = .systemBackground
                
            // 添加顶部分割线颜色
            appearance.shadowColor = UIConstants.seperatorLineColor
            return appearance
        }()
        // 支持 iOS 15+ 滚动状态下
        tabBar.scrollEdgeAppearance = tabBar.standardAppearance
        
        //
//        setupMetamask()
    }

    private func createNavController(for rootVC: UIViewController, title: String, imageName: String) -> UINavigationController {
        let nav = UINavigationController(rootViewController: rootVC)
        nav.tabBarItem.title = title
        nav.tabBarItem.image = UIImage(systemName: imageName)
        nav.setNavigationBarHidden(true, animated: false)
        rootVC.title = title
        return nav
    }
    
//    private func setupMetamask() {
//        
//        //https://base-mainnet.infura.io/v3/975b331305494b0e83ff9182050ea873
//        let appMetadata = AppMetadata(name: "SmartFun", url: "https://smart.fun")
//        var metamaskSDK = MetaMaskSDK.shared(
//            appMetadata,
//            transport: .socket,
//            sdkOptions: SDKOptions(infuraAPIKey: "975b331305494b0e83ff9182050ea873") // for read-only RPC calls
//            )
//        Task {
//            let result = await metamaskSDK.connect()
//            let chain = await metamaskSDK.getChainId()
//            print(chain)
//        }
//    }
}

extension MainTabViewController: UITabBarControllerDelegate {
    func tabBarController(_ tabBarController: UITabBarController, didSelect viewController: UIViewController) {
        if let nav = viewController as? UINavigationController,
           let top = nav.topViewController {
            print("切换到了 tab：\(type(of: top))")
        }
    }
}
