//
//  VisualStyle.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/23.
//

import SwiftUI

/// 显示样式
enum VisualStyle: String, Identifiable, CaseIterable {
    case treeMap
    case radar
    case pie
    
    var id: String { rawValue }
    
    /// 名称
    var displayName: String {
        switch self {
        case .treeMap: "热力图"
        case .radar: "雷达图"
        case .pie: "饼状图"
        }
    }
    
    /// icon名
    var systemSymbolName: String {
        switch self {
        case .treeMap: "rectangle.3.group"
        case .radar: "chart.pie.fill"
        case .pie: "chart.pie.fill"
        }
    }
    
    /// 快捷键
    var keyEquivalent: KeyEquivalent {
        switch self {
        case .treeMap: "1"
        case .radar: "2"
        case .pie: "3"
        }
    }
}
