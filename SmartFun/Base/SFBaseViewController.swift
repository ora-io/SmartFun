//
//  SFBaseViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit
import Localize_Swift
import SnapKit
import Toast
import SkeletonView

class SFBaseViewController: UIViewController, UIGestureRecognizerDelegate {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(languageChanged),
                                               name: NSNotification.Name(LCLLanguageChangeNotification),
                                               object: nil)
        
        setupViews()
        updateLocalizedText()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        // 启用系统右滑返回手势
        self.navigationController?.interactivePopGestureRecognizer?.delegate = self
        self.navigationController?.interactivePopGestureRecognizer?.isEnabled = true
    }

    // 只允许非根控制器右滑返回
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        return self.navigationController?.viewControllers.count ?? 0 > 1
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self,
                                                  name: NSNotification.Name(LCLLanguageChangeNotification),
                                                  object: nil)
    }
    
    @objc private func languageChanged() {
        updateLocalizedText()
    }
    
    func updateLocalizedText() {
        
    }
    
    func setupViews() {
        
    }
    
    func addDismissKeyboard() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false  // 保证不会影响子控件点击（例如按钮）
        view.addGestureRecognizer(tapGesture)
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    func showLoading() {
        
    }
    
    func hideLoading() {
        
    }
}
