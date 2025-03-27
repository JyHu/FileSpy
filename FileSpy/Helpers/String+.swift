//
//  String+.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/26.
//

import SwiftUI

extension String {
    /// 计算字符串在指定 `rect` 内适合的最大字号（支持换行）
    /// - Parameters:
    ///   - rect: 限定文本区域的 `CGRect`
    ///   - fontSize: 初始尝试的字体大小，默认 12
    /// - Returns: 计算出的适合字号，如果小于 6，则返回 `nil`
    func suitableFontSize(in rect: CGRect, initial fontSize: CGFloat = 12) -> (fontSize: CGFloat, textSize: CGSize)? {
        let minFontSize: CGFloat = 6  // 最小字号
        var currentSize = fontSize
        
        while currentSize >= minFontSize {
            let size = boundingSize(with: currentSize, in: CGSize(width: rect.width, height: .greatestFiniteMagnitude))
            
            if size.height <= rect.height {
                return (currentSize, size)  // 找到适合的字号
            }
            
            currentSize -= 1  // 缩小字号
        }
        
        return nil  // 找不到合适的字号
    }
    
    func boundingSize(with fontSize: Double, in size: CGSize) -> CGSize {
        let font = NSFont.systemFont(ofSize: fontSize)
        let attributes: [NSAttributedString.Key: Any] = [.font: font]
        return (self as NSString).boundingRect(
            with: CGSize(width: size.width, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: attributes
        ).size
    }
}
