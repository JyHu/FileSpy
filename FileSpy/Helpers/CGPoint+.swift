//
//  CGPoint+.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/26.
//

import SwiftUI

extension CGPoint {
    func degree(to point: CGPoint) -> Double {
        var theta = atan2(y - point.y, x - point.x) * 180 / .pi
        
        if theta < 0 {
            theta += 360
        }
        
        return theta
    }
}
