//
//  MainTabViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit

class MainTabViewController: UITabBarController {
    override func viewDidLoad() {
        super.viewDidLoad()
        viewControllers = [
            createNavController(for: DiscoveryViewController(), title: "Discovery".localized(), imageName: "house"),
            createNavController(for: CreateViewController(), title: "Create".localized(), imageName: "magnifyingglass"),
            createNavController(for: ProfileViewController(), title: "Profile".localized(), imageName: "person")
        ]
        tabBar.tintColor = .systemBlue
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
    }

    private func createNavController(for rootVC: UIViewController, title: String, imageName: String) -> UINavigationController {
        let nav = UINavigationController(rootViewController: rootVC)
        nav.tabBarItem.title = title
        nav.tabBarItem.image = UIImage(systemName: imageName)
        nav.setNavigationBarHidden(true, animated: false)
        rootVC.title = title
        return nav
    }
}

extension MainTabViewController: UITabBarControllerDelegate {
    func tabBarController(_ tabBarController: UITabBarController, didSelect viewController: UIViewController) {
        if let nav = viewController as? UINavigationController,
           let top = nav.topViewController {
            print("切换到了 tab：\(type(of: top))")
        }
    }
}
