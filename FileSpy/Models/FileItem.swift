//
//  FileItem.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/23.
//

import SwiftUI

class FileItem: Identifiable, Codable, ObservableObject, CustomStringConvertible {
    struct AngleInfo {
        let startDegree: Double
        let endDegree: Double
    }
    
    struct RadarInfo {
        let startDegree: Double
        let endDegree: Double
        let level: Int
    }
    
    let children: [FileItem]?
    let name: String
    let size: UInt64
    let count: Int?
    
    /// 文件所在的路径，只有遍历文件的时候才会有，对于读取json文件的时候不会有
    var url: URL?
    /// 显示的颜色
    var color = Color.random
    /// 角度信息，用于饼状图、雷达图使用
    var angle = AngleInfo(startDegree: 0, endDegree: 360)
    /// 雷达图显示时的层级
    var radarLevel: Int = 1
    
    weak var parent: FileItem?
    
    @Published var sortedChildren: [FileItem] = []
    
    var routePath: [FileItem] {
        var tmpHistories: [FileItem] = []
        
        var current = self
        
        tmpHistories.append(current)
        
        while let parent = current.parent {
            tmpHistories.insert(parent, at: 0)
            current = parent
        }
        
        return tmpHistories
    }
    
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
    
    func sortValue(for category: SorterCategory) -> any Comparable {
        switch category {
        case  .name: self.name
        case .count: self.count ?? 0
        case .size: self.size
        }
    }
    
    func buildTree() {
        self.sortedChildren = children ?? []
        
        for child in sortedChildren {
            child.parent = self
            child.buildTree()
        }
    }
    
    func buildForRadarChart() -> Int {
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
    
    func contains(degree: Double) -> Bool {
        if angle.startDegree <= angle.endDegree {
            return degree >= angle.startDegree && degree <= angle.endDegree
        } else {
            return degree >= angle.startDegree || degree <= angle.endDegree
        }
    }
    
    func isWithinDistance(_ sqDistance: Double, maxRadius: Double, maxLevel: Int) -> Bool {
        let minR = maxRadius * Double(radarLevel - 1) / Double(maxLevel)
        let maxR = maxRadius * Double(radarLevel) / Double(maxLevel)
        
        return (minR * minR)...(maxR * maxR) ~= sqDistance
    }
}
