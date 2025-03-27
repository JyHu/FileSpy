//
//  CGRect+.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/26.
//

import SwiftUI

extension CGRect {
    
    /// 计算 `self` 在 `rect` 内居中的 `CGRect`
    /// - Parameter rect: 容器 `CGRect`
    /// - Returns: 计算后的 `CGRect`
    func centered(in rect: CGRect) -> CGRect {
        let dx = max(0, (rect.width - self.width) / 2)
        let dy = max(0, (rect.height - self.height) / 2)
        
        return CGRect(
            x: rect.origin.x + dx,
            y: rect.origin.y + dy,
            width: self.width,
            height: self.height
        )
    }
}

extension CGSize {
    func centered(in rect: CGRect) -> CGRect {
        let dx = (rect.width - self.width) / 2
        let dy = (rect.height - self.height) / 2
        
        return CGRect(
            x: rect.origin.x + dx,
            y: rect.origin.y + dy,
            width: self.width,
            height: self.height
        )
    }
}
