//
//  CGPoint+.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/26.
//

import SwiftUI

extension CGPoint {
    /// 计算以point为圆心，当前点到圆心的角度
    func degree(to point: CGPoint) -> Double {
        var theta = atan2(y - point.y, x - point.x) * 180 / .pi
        
        if theta < 0 {
            theta += 360
        }
        
        return theta
    }
}
