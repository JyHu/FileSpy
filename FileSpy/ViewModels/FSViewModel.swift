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
    @Published private(set) var fileHandler: FileItem? {
        didSet {
            fileHandler?.buildTree()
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
    
    @Published var maxLevel: Int = 0
    
    @Published var hoveringItem: FileItem?
    
    func currentActiveNode() -> FileItem? {
        return histories.last ?? fileHandler
    }
    
    func load(_ url: URL) {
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
        } else {
            if let fileItem = FileEnumerator.parse(url) {
                self.fileHandler = fileItem
                self.histories = []
                recheckTreeNodes()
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
        recheckTreeNodes()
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
        
        recheckTreeNodes()
    }
    
    func performClickAction() {
        if let current = hoveringItem {
            self.histories = current.routePath
            recheckTreeNodes()
        }
    }
    
    func resort(_ category: SorterCategory) {
        if category == sortCategory {
            sortStrategy = sortStrategy.next
        } else {
            sortCategory = category
            sortStrategy = .descending
        }
        
        fileHandler?.sorted(by: sortCategory, strategy: sortStrategy)
        
        recheckTreeNodes()
    }
    
    func recheckTreeNodes() {
        if style == .radar {
            if let maxLevel = currentActiveNode()?.buildForRadarChart() {
                self.maxLevel = maxLevel
                
                if let node = currentActiveNode() {
                    print("\(node)")
                }
            }
        }
    }
    
    func findHoveringItem(at point: CGPoint, center: CGPoint, radius: Double) {
        self.hoveringItem = currentActiveNode()?.findHoveringRadarItem(at: point, center: center, radius: radius, maxLevel: maxLevel)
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
