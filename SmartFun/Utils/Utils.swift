//
//  Utils.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-20.
//

import Foundation
import UIKit

class Utils {
    static func startProcessingAnimation(on button: UIButton) -> Timer {
        var dotCount = 0
        let timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
            dotCount = (dotCount + 1) % 4
            let dots = String(repeating: ".", count: dotCount)
            button.setTitle("Processing\(dots)", for: .normal)
        }
        return timer
    }
}
