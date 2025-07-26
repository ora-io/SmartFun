//
//  TrendsTabViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-07-23.
//

import Tabman
import UIKit
import Pageboy

class TrendsTabViewController: TabmanViewController {
    
    private let viewControllers: [UIViewController] = [
        GlobalNewsViewController(),
        HotXViewController()
    ]

    override func viewDidLoad() {
        super.viewDidLoad()
        self.dataSource = self

        let bar = TMBar.ButtonBar()
        bar.layout.transitionStyle = .snap
        bar.indicator.weight = .custom(value: 2)
        bar.indicator.tintColor = .label
        bar.layout.contentMode = .fit
        bar.backgroundView.style = .flat(color: .clear)
        bar.buttons.customize { btn in
            btn.font = UIFont.appFont(size: 14, weight: .medium)
            btn.selectedTintColor = .label
            btn.tintColor = .secondaryLabel
        }

        addBar(bar, dataSource: self, at: .top)
    }
    
}

extension TrendsTabViewController: PageboyViewControllerDataSource, TMBarDataSource {
    func defaultPage(for pageboyViewController: Pageboy.PageboyViewController) -> Pageboy.PageboyViewController.Page? {
        return nil
    }
    
    func numberOfViewControllers(in pageboyViewController: PageboyViewController) -> Int {
        return viewControllers.count
    }

    func viewController(for pageboyViewController: PageboyViewController, at index: Int) -> UIViewController? {
        return viewControllers[index]
    }

    func barItem(for bar: TMBar, at index: Int) -> TMBarItemable {
        let titles = ["Global News".localized(), "Hot X".localized()]
        return TMBarItem(title: titles[index])
    }
}
