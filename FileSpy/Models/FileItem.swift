//
//  FileItem.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/23.
//

import SwiftUI

class FileItem: Identifiable, Codable {
    let children: [FileItem]?
    let name: String
    let size: UInt64
    let count: Int?
        
    /// 文件所在的路径，只有遍历文件的时候才会有，对于读取json文件的时候不会有
    var url: URL?
    /// 显示的颜色
    var color = Color.random
    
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
}
