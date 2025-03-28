//
//  FSViewModel.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/23.
//

import SwiftUI

class FSViewModel: ObservableObject {
    /// 单例对象
    static let shared = FSViewModel()
    
    /// 当前文件的根结点
    @Published private(set) var fileHandler: FileItem? {
        didSet {
            /// 对整颗树排序
            fileHandler?.sorted(by: sortCategory, strategy: sortStrategy)
            fileHandler?.buildTree()
            fileHandler?.calculatePieAngles()
        }
    }
    
    /// 当前的显示风格
    @Published var style: VisualStyle = .treeMap {
        didSet {
            recheckTreeNodes()
        }
    }
    
    /// 点击的文件路径
    @Published var histories: [FileItem] = []
    
    /// 用于排序的数据类别
    @Published var sortCategory: SorterCategory = .size
    /// 排序的方式
    @Published var sortStrategy: SorterStrategy = .none
    
    /// 雷达图最大的层级
    @Published var maxRadarLevel: Int = 0
    
    /// 当前hover的节点
    @Published var hoveringItem: FileItem?
    
    /// 当前展示的节点
    func currentActiveNode() -> FileItem? {
        return histories.last ?? fileHandler
    }
    
    /// 加载一个url
    func load(_ url: URL) {
        /// 解析json数据
        if url.pathExtension == "json" {
            do {
                let data = try Data(contentsOf: url)
                let decoder = JSONDecoder()
                let fileItem = try decoder.decode(FileItem.self, from: data)
                
                self.fileHandler = fileItem
                self.histories = []
                recheckTreeNodes()
            } catch {
                print(error)
            }
        }
        /// 解析目录
        else {
            if let fileItem = parse(url) {
                self.fileHandler = fileItem
                self.histories = []
                recheckTreeNodes()
            }
        }
    }
    
    /// 将当前文件的遍历结果保存为文件到本地
    func save(to url: URL) {
        guard let fileHandler else { return }
        
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = .prettyPrinted
            let data = try encoder.encode(fileHandler)
            try data.write(to: url)
        } catch {
            print(error)
        }
    }
    
    /// 返回根结点
    func popToRoot() {
        histories = []
        recheckTreeNodes()
    }
    
    /// 选择某个节点
    func chooice(_ item: FileItem) {
        /// 如果跟最后一个节点相同，那么跳过，不需要管
        if item.id == histories.last?.id {
            return
        }
        
        /// 如果选中的节点为某个父级节点，那么直接截取
        if let index = histories.firstIndex(where: { $0.id == item.id }) {
            histories = Array(histories.prefix(index + 1))
        } else {
            histories.append(item)
        }
        
        recheckTreeNodes()
    }
    
    /// 触发点击事件，只有在当前hoveritem有效的情况下，点击才有用
    func performClickAction() {
        if let current = hoveringItem {
            if current.sortedChildren.isEmpty {
                return
            }
            
            self.hoveringItem = nil
            self.histories = current.routePath
            recheckTreeNodes()
        }
    }
    
    /// 选择了排序操作
    func resort(_ category: SorterCategory) {
        if category == sortCategory {
            sortStrategy = sortStrategy.next
        } else {
            sortCategory = category
            sortStrategy = .descending
        }
        
        /// 对整颗树排序
        fileHandler?.sorted(by: sortCategory, strategy: sortStrategy)
        
        if style == .pie {
            fileHandler?.calculatePieAngles()
        }
        
        recheckTreeNodes()
    }
    
    /// 检查所有节点，根据不同的图形类型，做不同的逻辑处理
    /// 一般是在页面数据发生一定改变的时候调用，如数据源变更、排序方式变更等
    func recheckTreeNodes() {
        if style == .radar {
            if let maxRadarLevel = currentActiveNode()?.buildForRadarChart() {
                self.maxRadarLevel = maxRadarLevel
            }
        }
    }
    
    /// 查找雷达图中当前hover的item
    func findHoveringRadarItem(at point: CGPoint, center: CGPoint, radius: Double) {
        self.hoveringItem = currentActiveNode()?
            .findHoveringRadarItem(
                at: point,
                center: center,
                radius: radius,
                maxLevel: maxRadarLevel
            )
    }
    
    func findHoveringTreeMapItem(at point: CGPoint) {
        self.hoveringItem = currentActiveNode()?.children?.first {
            $0.blockRect.contains(point)
        }
    }
    
    func findHoveringPieItem(at point: CGPoint, center: CGPoint, radius: Double) {
        let dx = point.x - center.x
        let dy = point.y - center.y
        let sqDistance = dx * dx + dy * dy
        
        /// 线判断半径的有效性
        if abs(dx) > radius || abs(dy) > radius || sqDistance > radius * radius {
            return
        }
        
        let degree = point.degree(to: center)
        
        self.hoveringItem = currentActiveNode()?.sortedChildren.first {
            $0.pieInfo.startDegree < degree && degree < $0.pieInfo.endDegree
        }
    }
}

private extension FSViewModel {
    /// 解析本地文件
    func parse(_ fileURL: URL) -> FileItem? {
        let path = fileURL.path
        var isDir: ObjCBool = false
        
        if FileManager.default.fileExists(atPath: path, isDirectory: &isDir) {
            if isDir.boolValue {
                return enumerateFilesize(directory: fileURL)
            }
        }
        
        return nil
    }
    
    /// 递归遍历所有本地文件
    private func enumerateFilesize(directory: URL) -> FileItem {
        let fileManager = FileManager.default
        var totalSize: UInt64 = 0
        var fileCount: Int = 0
        var children: [FileItem] = []
        
        do {
            let resourceKeys: [URLResourceKey] = [.fileSizeKey, .isDirectoryKey, .isAliasFileKey, .isSymbolicLinkKey]
            let fileURLs = try fileManager.contentsOfDirectory(at: directory, includingPropertiesForKeys: resourceKeys)
            
            for fileURL in fileURLs {
                let resourceValues = try fileURL.resourceValues(forKeys: Set(resourceKeys))
                
                // 跳过快捷方式（Alias）和符号链接（Symlink）
                if resourceValues.isAliasFile == true || resourceValues.isSymbolicLink == true {
                    continue
                }
                
                if resourceValues.isDirectory == true {
                    let subDirectory = enumerateFilesize(directory: fileURL)
                    children.append(subDirectory)
                    totalSize += subDirectory.size
                    fileCount += subDirectory.count ?? 0
                } else if let fileSize = resourceValues.fileSize {
                    let fileItem = FileItem(
                        children: nil,
                        name: fileURL.lastPathComponent,
                        size: UInt64(fileSize),
                        count: nil,
                        url: fileURL
                    )
                    children.append(fileItem)
                    totalSize += UInt64(fileSize)
                    fileCount += 1
                }
            }
        } catch {
            print("Failed to read directory: \(directory.path), error: \(error)")
        }
        
        return FileItem(
            children: children,
            name: directory.lastPathComponent,
            size: totalSize,
            isDirectory: true,
            count: fileCount,
            url: directory
        )
    }
}
