//
//  SFBaseViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit
import Localize_Swift
import SnapKit

class SFBaseViewController: UIViewController {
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
}
