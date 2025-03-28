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
    
    struct PieInfo {
        let startDegree: Double
        let endDegree: Double
    }
    
    struct RadarInfo {
        let startDegree: Double
        let endDegree: Double
        let level: Int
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
    /// 是否时文件夹
    let isDirectory: Bool
    /// 文件所在的路径，只有遍历文件的时候才会有，对于读取json文件的时候不会有
    var url: URL?
    /// 父节点
    weak var parent: FileItem?
    
    /// * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
    ///  * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
    ///  用于辅助计算的显示信息
    
    /// 显示的颜色
    var color = RandomViewModel.shared.randomColor()
    /// 饼状图显示信息
    var pieInfo = PieInfo(startDegree: 0, endDegree: 360)
    /// 雷达图显示时的信息
    var radarInfo = RadarInfo(startDegree: 0, endDegree: 360, level: 1)
    /// treemap模式下每个节点的位置信息
    var blockRect: CGRect = CGRect.zero
    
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
    
    var displayInfo: String {
        let sizeVal = Double(size).formatFileSize()
        return String(format: "\(name)\n%.2f \(sizeVal.unit.unit)", sizeVal.size)
    }
    
    enum CodingKeys: String, CodingKey {
        case children
        case name
        case size
        case count
        case isDirectory
    }
    
    init(children: [FileItem]?, name: String, size: UInt64, isDirectory: Bool = false, count: Int?, url: URL? = nil) {
        self.children = children
        self.name = name
        self.size = size
        self.count = count
        self.url = url
        self.isDirectory = isDirectory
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
