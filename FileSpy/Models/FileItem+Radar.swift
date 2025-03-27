//
//  FileItem+Radar.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/26.
//

import SwiftUI

extension FileItem {
    /// 计算雷达图的角度信息
    func buildForRadarChart() -> Int {
        /// 递归计算
        func compile(for previousNode: FileItem, from startDegree: Double, to endDegree: Double, level: Int) -> Int {
            previousNode.radarInfo = RadarInfo(startDegree: startDegree, endDegree: endDegree, level: level)
            
            var maxLevel = level
            
            if !previousNode.sortedChildren.isEmpty {
                let total = previousNode.sortedChildren.reduce(0) { $0 + $1.size }
                var currentStart = startDegree
                
                for child in previousNode.sortedChildren {
                    let proportion = Double(child.size) / Double(total)
                    let currentEnd = currentStart + proportion * (endDegree - startDegree)
                    
                    maxLevel = max(maxLevel, compile(for: child, from: currentStart, to: currentEnd, level: level + 1))
                    
                    currentStart = currentEnd
                }
            }
            
            return maxLevel
        }
        
        return compile(for: self, from: 0, to: 360, level: 1)
    }
    
    /// 查找当前hover点所在的节点
    /// - Parameters:
    ///   - point: 当前鼠标hover的点
    ///   - center: 雷达图的圆心坐标
    ///   - radius: 雷达图最大的半径
    ///   - maxLevel: 雷达图总共有多少层
    /// - Returns: hover的节点
    func findHoveringRadarItem(at point: CGPoint, center: CGPoint, radius: Double, maxLevel: Int) -> FileItem? {
        let dx = point.x - center.x
        let dy = point.y - center.y
        let sqDistance = dx * dx + dy * dy
        
        if abs(dx) > radius || abs(dy) > radius || sqDistance > radius * radius {
            return nil
        }
        
        let degree = point.degree(to: center)
        
        if let child = sortedChildren.first(where: { $0.contains(degree: degree) }) {
            return child.findBestMatch(degree: degree, sqDistance: sqDistance, maxRadius: radius, maxLevel: maxLevel)
        }
        
        return nil
    }
}


/// 雷达视图查找hover的节点
private extension FileItem {
    
    /// 寻找当前节点下的hover的节点
    /// - Parameters:
    ///   - degree: hover点的角度
    ///   - sqDistance: hover点距离圆心半径的平方
    ///   - maxRadius: 圆形最大的半径
    ///   - maxLevel: 雷达图有多少层
    /// - Returns: 当前鼠标hover的节点
    func findBestMatch(degree: Double, sqDistance: Double, maxRadius: Double, maxLevel: Int) -> FileItem? {
        if isWithinDistance(sqDistance, maxRadius: maxRadius, maxLevel: maxLevel) {
            return self
        }
        
        for child in sortedChildren {
            if child.contains(degree: degree) {
                return child.findBestMatch(degree: degree, sqDistance: sqDistance, maxRadius: maxRadius, maxLevel: maxLevel)
            }
        }
        
        return nil
    }
    
    /// 判断当前扇形角度范围内是否包含给定的角度
    /// - Parameter degree: 需要判断的角度
    /// - Returns: Bool
    func contains(degree: Double) -> Bool {
        if radarInfo.startDegree <= radarInfo.endDegree {
            return degree >= radarInfo.startDegree && degree <= radarInfo.endDegree
        } else {
            return degree >= radarInfo.startDegree || degree <= radarInfo.endDegree
        }
    }
    
    /// 判断给定的点是否在当前扇形范围内
    /// - Parameters:
    ///   - sqDistance: 判断的点距离圆心半径的平方
    ///   - maxRadius: 图形最大的半径，即整个雷达图最外为圆圈的半径
    ///   - maxLevel: 雷达图有多少层
    /// - Returns: Bool
    func isWithinDistance(_ sqDistance: Double, maxRadius: Double, maxLevel: Int) -> Bool {
        let minR = maxRadius * Double(radarInfo.level - 1) / Double(maxLevel)
        let maxR = maxRadius * Double(radarInfo.level) / Double(maxLevel)
        
        return (minR * minR)...(maxR * maxR) ~= sqDistance
    }
}
