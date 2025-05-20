//
//  StateAwareButton.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-20.
//

import UIKit

class StateAwareButton: UIButton {
    override var isEnabled: Bool {
        didSet {
            self.backgroundColor = isEnabled ? .label : .secondaryLabel
        }
    }
}
