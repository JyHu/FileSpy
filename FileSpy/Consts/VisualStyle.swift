//
//  VisualStyle.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/23.
//

import SwiftUI

enum VisualStyle: String, Identifiable, CaseIterable {
    case treeMap
    case radar
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .treeMap: "热力图"
        case .radar: "雷达图"
        }
    }
    
    var systemSymbolName: String {
        switch self {
        case .treeMap: "rectangle.3.group"
        case .radar: "chart.pie.fill"
        }
    }
    
    var keyEquivalent: KeyEquivalent {
        switch self {
        case .treeMap: "1"
        case .radar: "2"
        }
    }
}
