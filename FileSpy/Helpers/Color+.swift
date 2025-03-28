//
//  Color+.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/23.
//

import SwiftUI

extension Color {
    /// 生成一个随机的颜色
    static var random: Color {
        Color(hue: .random(in: 0...1), saturation: 0.7, brightness: 0.9)
    }
    
    /// 将 `Color` 转换为 0-255 的 RGB 值
    func toRGBComponents() -> (red: Int, green: Int, blue: Int, alpha: Int)? {
        #if os(macOS)
        typealias NativeColor = NSColor
        #else
        typealias NativeColor = UIColor
        #endif
        
        guard let components = NativeColor(self).cgColor.components else {
            return nil
        }
        
        let red = Int((components[0]) * 255)
        let green = Int((components.count > 1 ? components[1] : components[0]) * 255)
        let blue = Int((components.count > 2 ? components[2] : components[0]) * 255)
        let alpha = Int((components.count > 3 ? components[3] : 1) * 255)
        
        return (red, green, blue, alpha)
    }
    
    var keyValues: [String: Int]? {
        guard let (r, g, b, _) = toRGBComponents() else { return nil }
        return [ "r": r, "g": g, "b": b ]
    }
    
    init(keyValues: [String: Int]) {
        guard let r = keyValues["r"], let g = keyValues["g"], let b = keyValues["b"] else {
            self = Color(.labelColor)
            return
        }
        
        self.init(red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255)
    }
}
