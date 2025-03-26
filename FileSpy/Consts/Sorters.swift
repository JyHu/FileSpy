//
//  SorterCategory.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/23.
//

import SwiftUI

/// 排序类型
enum SorterCategory: String, Identifiable, CaseIterable {
    case name
    case size
    case count
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .name: "名称"
        case .size: "大小"
        case .count: "数量"
        }
    }
}

/// 排序方向
enum SorterStrategy: String, Identifiable, CaseIterable {
    case none
    case descending
    case ascending
    
    var id: String { rawValue }
    
    var systemSymbolName: String? {
        switch self {
        case .none: nil
        case .descending: "arrow.down"
        case .ascending: "arrow.up"
        }
    }
    
    var next: SorterStrategy {
        switch self {
        case .none: .descending
        case .descending: .ascending
        case .ascending: .none
        }
    }
}

