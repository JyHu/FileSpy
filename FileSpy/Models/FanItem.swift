//
//  FanItem.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/23.
//

import SwiftUI

class FanItem: Identifiable, CustomStringConvertible {
    let startDegree: Double
    let endDegree: Double
    
    let level: Int
    let fileItem: FileItem
    
    weak var parent: FanItem?
    
    init(parent: FanItem?, startDegree: Double, endDegree: Double, level: Int, fileItem: FileItem) {
        self.startDegree = startDegree
        self.endDegree = endDegree
        self.level = level
        self.fileItem = fileItem
        self.parent = parent
    }
    
    static func instance(of fileHandler: FileItem) -> (items: [FanItem], maxLevel: Int) {
        var fans: [FanItem] = []
        var maxLevel = 1
        
        func makeFan(of fileItem: FileItem, parent: FanItem?, from startDegree: Double, to endDegree: Double, level: Int) {
            maxLevel = max(level, maxLevel)
            
            let fanItem = FanItem(parent: parent, startDegree: startDegree, endDegree: endDegree, level: level, fileItem: fileItem)
            
            // 计算子项的角度比例
            if let children = fileItem.children, !children.isEmpty {
                var currentStart = startDegree
                for child in children {
                    let proportion = Double(child.size) / Double(fileItem.size)
                    let currentEnd = currentStart + proportion * (endDegree - startDegree)
                    
                    // 递归计算子项
                    makeFan(of: child, parent: fanItem, from: currentStart, to: currentEnd, level: level + 1)
                    
                    // 更新 `currentStart`
                    currentStart = currentEnd
                }
            }
            
            // 添加当前项
            fans.append(fanItem)
        }
        
        makeFan(of: fileHandler, parent: nil, from: 0, to: 360, level: 1)
        
        return (fans, maxLevel)
    }
    
    func isContains(point: CGPoint, center: CGPoint, radius: Double, maxLevel: Int) -> Bool {
        let dx = point.x - center.x
        let dy = point.y - center.y
        let distanceSquared = dx * dx + dy * dy
        
        // 计算当前层级的内外半径 r1 和 r2
        let r1 = radius * Double(level - 1) / Double(maxLevel)
        let r2 = radius * Double(level) / Double(maxLevel)
        
        // 1. 检查点是否在半径范围内
        if distanceSquared < r1 * r1 || distanceSquared > r2 * r2 {
            return false
        }
        
        // 2. 计算点的角度 θ（atan2 返回 [-180, 180]，需转换到 [0, 360]）
        var theta = atan2(dy, dx) * 180 / .pi
        if theta < 0 {
            theta += 360
        }
        
        // 3. 检查角度是否在 [startDegree, endDegree] 范围内
        if startDegree <= endDegree {
            return theta >= startDegree && theta <= endDegree
        } else {
            return theta >= startDegree || theta <= endDegree  // 角度区间跨越 0° 的情况
        }
    }
    
    var description: String {
        return "Fan - \(level) :  \(fileItem.name) \(startDegree) \(endDegree)"
    }
}

