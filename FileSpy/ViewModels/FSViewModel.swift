//
//  FSViewModel.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/23.
//

import SwiftUI

class FSViewModel: ObservableObject {
    
    static let shared = FSViewModel()
    
    /// 当前文件的根结点
    @Published private(set) var fileHandler: FileItem?
    
    /// 当前的显示风格
    @Published var style: VisualStyle = .treeMap {
        didSet {
            resortAllItems()
        }
    }
    
    /// 点击的文件路径
    @Published var histories: [FileItem] = []
    /// 用于排序的数据类别
    @Published var sortCategory: SorterCategory = .size
    /// 排序的方式
    @Published var sortStrategy: SorterStrategy = .none
    
    /// 用于显示的当前节点下的数据
    @Published var sortedItems: [FileItem] = []
    
    @Published var fanItems: [FanItem] = []
    @Published var maxLevel: Int = 0
    @Published var hoveringItem: FanItem?
    
    func load(_ url: URL) {
        if url.pathExtension == "json" {
            do {
                let data = try Data(contentsOf: url)
                let decoder = JSONDecoder()
                let fileItem = try decoder.decode(FileItem.self, from: data)
                
                self.fileHandler = fileItem
                self.histories = []
                resortAllItems()
            } catch {
                print(error)
            }
        } else {
            if let fileItem = FileEnumerator.parse(url) {
                self.fileHandler = fileItem
                self.histories = []
                resortAllItems()
            }
        }
    }
    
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
    
    func popToRoot() {
        histories = []
        resortAllItems()
    }
    
    func chooice(_ item: FileItem) {
        if item.id == histories.last?.id {
            return
        }
        
        if let index = histories.firstIndex(where: { $0.id == item.id }) {
            histories = Array(histories.prefix(index + 1))
        } else {
            histories.append(item)
        }
        
        resortAllItems()
    }
    
    func performClickAction() {
        var current:FanItem? = hoveringItem
        var tmpHistories: [FileItem] = []
        
        if let current {
            tmpHistories.append(current.fileItem)
        }
        
        while let parent = current?.parent {
            tmpHistories.insert(parent.fileItem, at: 0)
            current = parent
        }
        
        self.histories = tmpHistories
        
        resortAllItems()
    }
    
    func resort(_ category: SorterCategory) {
        if category == sortCategory {
            sortStrategy = sortStrategy.next
        } else {
            sortCategory = category
            sortStrategy = .descending
        }
        
        resortAllItems()
    }
    
    func resortAllItems() {
        if style == .treeMap {
            guard let currentItem = histories.last else {
                if let fileHandler = fileHandler {
                    sortedItems = [fileHandler]
                }

                return
            }

            if let children = currentItem.children {
                if sortStrategy == .none {
                    sortedItems = children
                } else {
                    sortedItems = children.sorted { (lhs, rhs) -> Bool in
                        switch sortCategory {
                        case .name: sortStrategy == .ascending ? lhs.name < rhs.name : lhs.name > rhs.name
                        case .size: sortStrategy == .ascending ? lhs.size < rhs.size : lhs.size > rhs.size
                        case .count: sortStrategy == .ascending ? (lhs.count ?? 0) < (rhs.count ?? 0) : (lhs.count ?? 0) > (rhs.count ?? 0)
                        }
                    }
                }
            } else {
                sortedItems = []
            }
        } else {
            guard let activeItem = histories.last ?? fileHandler else { return }
            
            (self.fanItems, self.maxLevel) = FanItem.instance(of: activeItem)
        }
    }
    
    func findHoveringItem(at point: CGPoint, center: CGPoint, radius: Double) {
        self.hoveringItem = fanItems.first { $0.isContains(point: point, center: center, radius: radius, maxLevel: maxLevel) }
    }
}

class FileEnumerator {
    static func parse(_ fileURL: URL) -> FileItem? {
        let path = fileURL.path
        var isDir: ObjCBool = false
        
        if FileManager.default.fileExists(atPath: path, isDirectory: &isDir) {
            if isDir.boolValue {
                return enumerateFilesize(directory: fileURL)
            }
        }
        
        return nil
    }
    
    private static func enumerateFilesize(directory: URL) -> FileItem {
        let fileManager = FileManager.default
        var totalSize: UInt64 = 0
        var fileCount: Int = 0
        var children: [FileItem] = []
        
        do {
            let fileURLs = try fileManager.contentsOfDirectory(at: directory, includingPropertiesForKeys: [.fileSizeKey, .isDirectoryKey])
            
            for fileURL in fileURLs {
                let resourceValues = try fileURL.resourceValues(forKeys: [.isDirectoryKey, .fileSizeKey])
                
                if resourceValues.isDirectory == true {
                    let subDirectory = enumerateFilesize(directory: fileURL)
                    children.append(subDirectory)
                    totalSize += subDirectory.size
                    fileCount += subDirectory.count ?? 0
                } else if let fileSize = resourceValues.fileSize {
                    let fileItem = FileItem(children: nil, name: fileURL.lastPathComponent, size: UInt64(fileSize), count: nil, url: fileURL)
                    children.append(fileItem)
                    totalSize += UInt64(fileSize)
                    fileCount += 1
                }
            }
        } catch {
            print("Failed to read directory: \(directory.path), error: \(error)")
        }
        
        return FileItem(children: children, name: directory.lastPathComponent, size: totalSize, count: fileCount, url: directory)
    }
}
