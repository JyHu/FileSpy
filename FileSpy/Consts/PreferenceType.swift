//
//  PreferenceType.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/27.
//

import SwiftUI

enum PreferenceType: String, Identifiable, CaseIterable {
    case general
    case colors
    
    var id: String { rawValue }
    
    var name: String {
        switch self {
        case .general:
            "General"
        case .colors:
            "Color"
        }
    }
    
    var systemName: String {
        switch self {
        case .general:
            "gear"
        case .colors:
            "paintpalette.fill"
        }
    }
}
