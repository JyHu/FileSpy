//
//  FileItem.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/23.
//

import SwiftUI

/// 文件对象，为了存储目录下所有文件的信息
class FileItem: Identifiable, Codable, ObservableObject, CustomStringConvertible {
    /// 角度信息
    struct AngleInfo {
        let startDegree: Double
        let endDegree: Double
    }
    
    /// * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
    ///  * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
    ///  文件的原始信息
    
    /// 当前目录下的文件列表
    let children: [FileItem]?
    /// 当前文件的名称
    let name: String
    /// 当前文件的大小，单位为Byte
    let size: UInt64
    /// 当前如果为文件夹的话，其下总共有多少子文件项，递归所有子目录
    let count: Int?
    /// 文件所在的路径，只有遍历文件的时候才会有，对于读取json文件的时候不会有
    var url: URL?
    /// 父节点
    weak var parent: FileItem?
    
    /// * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
    ///  * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
    ///  用于辅助计算的显示信息
    
    /// 显示的颜色
    var color = Color.random
    /// 角度信息，用于饼状图、雷达图使用
    var angle = AngleInfo(startDegree: 0, endDegree: 360)
    /// 雷达图显示时的层级
    var radarLevel: Int = 1
    
    /// 排序后的子文件列表
    @Published var sortedChildren: [FileItem] = []
    
    /// 当前文件所在的相对根目录的路径，此处所说的跟路径为用户选择的文件夹，非系统根目录
    lazy var routePath: [FileItem] = {
        var tmpHistories: [FileItem] = []
        
        var current = self
        
        tmpHistories.append(current)
        
        while let parent = current.parent {
            tmpHistories.insert(parent, at: 0)
            current = parent
        }
        
        return tmpHistories
    } ()
    
    enum CodingKeys: String, CodingKey {
        case children
        case name
        case size
        case count
    }
    
    init(children: [FileItem]?, name: String, size: UInt64, count: Int?, url: URL? = nil) {
        self.children = children
        self.name = name
        self.size = size
        self.count = count
        self.url = url
    }
    
    /// 当前节点用于排序的数据
    func sortValue(for category: SorterCategory) -> any Comparable {
        switch category {
        case  .name: self.name
        case .count: self.count ?? 0
        case .size: self.size
        }
    }
    
    /// 生成树，反向设置父节点
    func buildTree() {
        self.sortedChildren = children ?? []
        
        for child in sortedChildren {
            child.parent = self
            child.buildTree()
        }
    }
    
    /// 计算雷达图的角度信息
    func buildForRadarChart() -> Int {
        /// 递归计算
        func compile(for previousNode: FileItem, from startDegree: Double, to endDegree: Double, level: Int) -> Int {
            previousNode.angle = AngleInfo(startDegree: startDegree, endDegree: endDegree)
            previousNode.radarLevel = level
            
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
    
    /// 根据排序条件，对当前节点下的所有子节点进行递归排序
    func sorted(by category: SorterCategory, strategy: SorterStrategy) {
        if let children = children {
            children.forEach { $0.sorted(by: category, strategy: strategy) }
            
            if strategy == .none {
                sortedChildren = children
            } else {
                sortedChildren = children.sorted { (lhs, rhs) -> Bool in
                    switch category {
                    case .name: return strategy == .ascending ? lhs.name < rhs.name : lhs.name > rhs.name
                    case .size: return strategy == .ascending ? lhs.size < rhs.size : lhs.size > rhs.size
                    case .count: return strategy == .ascending ? (lhs.count ?? 0) < (rhs.count ?? 0) : (lhs.count ?? 0) > (rhs.count ?? 0)
                    }
                }
            }
        } else {
            sortedChildren = []
        }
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
    
    var description: String {
        return desc(at: 0)
    }
}

private extension FileItem {
    /// 描述信息
    func desc(at level: Int) -> String {
        var values: [String] = []
        values.append(space(at: level) + "\(name) - \(size) (parent: \(parent?.name ?? "--"))")
        
        if let children {
            values.append(contentsOf: children.map { $0.desc(at: level + 1)})
        }
        
        return values.joined(separator: "\n")
    }
    
    func space(at level: Int) -> String {
        switch level {
        case 0: ""
        case 1: "\t"
        case 2: "\t\t"
        case 3: "\t\t\t"
        case 4: "\t\t\t\t"
        case 5: "\t\t\t\t\t"
        case 6: "\t\t\t\t\t\t"
        case 7: "\t\t\t\t\t\t\t"
        case 8: "\t\t\t\t\t\t\t"
        case 9: "\t\t\t\t\t\t\t"
        default: Array(repeating: "\t", count: level + 1).joined()
        }
    }
}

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
        if angle.startDegree <= angle.endDegree {
            return degree >= angle.startDegree && degree <= angle.endDegree
        } else {
            return degree >= angle.startDegree || degree <= angle.endDegree
        }
    }
    
    /// 判断给定的点是否在当前扇形范围内
    /// - Parameters:
    ///   - sqDistance: 判断的点距离圆心半径的平方
    ///   - maxRadius: 图形最大的半径，即整个雷达图最外为圆圈的半径
    ///   - maxLevel: 雷达图有多少层
    /// - Returns: Bool
    func isWithinDistance(_ sqDistance: Double, maxRadius: Double, maxLevel: Int) -> Bool {
        let minR = maxRadius * Double(radarLevel - 1) / Double(maxLevel)
        let maxR = maxRadius * Double(radarLevel) / Double(maxLevel)
        
        return (minR * minR)...(maxR * maxR) ~= sqDistance
    }
}
