//
//  UIImage+Extensions.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit

extension UIImage {
    convenience init?(color: UIColor, size: CGSize = CGSize(width: 1, height: 1)) {
        let rect = CGRect(origin: .zero, size: size)
        UIGraphicsBeginImageContextWithOptions(size, false, 0)
        color.setFill()
        UIRectFill(rect)
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        guard let cgImage = image?.cgImage else { return nil }
        self.init(cgImage: cgImage)
    }
    
    func resized(to targetSize: CGSize, maintainAspectRatio: Bool = true) -> UIImage? {
        let newSize: CGSize
        if maintainAspectRatio {
            let widthRatio  = targetSize.width  / self.size.width
            let heightRatio = targetSize.height / self.size.height
            let scaleFactor = min(widthRatio, heightRatio)
            newSize = CGSize(width: self.size.width * scaleFactor, height: self.size.height * scaleFactor)
        } else {
            newSize = targetSize
        }
        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in
            self.draw(in: CGRect(origin: .zero, size: newSize))
        }
    }
}
