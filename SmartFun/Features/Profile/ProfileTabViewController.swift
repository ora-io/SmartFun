//
//  ProfileTabViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit
import Tabman
import Pageboy

class ProfileTabViewController: TabmanViewController {

    private let viewControllers: [UIViewController] = [
        HoldingViewController(),
        CreatedViewController()
    ]

    override func viewDidLoad() {
        super.viewDidLoad()
        self.dataSource = self

        let bar = TMBar.ButtonBar()
        bar.layout.transitionStyle = .snap
        bar.indicator.weight = .custom(value: 2)
        bar.indicator.tintColor = .systemBlue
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

extension ProfileTabViewController: PageboyViewControllerDataSource, TMBarDataSource {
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
        let titles = ["Holding", "Created"]
        return TMBarItem(title: titles[index])
    }
}
