//
//  Double+.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/23.
//

import Foundation

/// 文件的大小单位
enum SizeUnit {
    case byte
    case kb
    case mb
    case gb
    case tb
    
    var unit: String {
        switch self {
        case .byte: return "B"
        case .kb:   return "KB"
        case .mb:   return "MB"
        case .gb:   return "GB"
        case .tb:   return "TB"
        }
    }
}

extension Double {
    typealias SizeFormatResult = (size: Double, unit: SizeUnit)
    
    /// 将一个文件大小转换为对应合适的单位
    /// - Parameter unit: 当前数值对应的单位
    /// - Returns: 转换后的结果
    func formatFileSize(with unit: SizeUnit = .byte) -> SizeFormatResult {
        func formatTB(_ num: Double) -> SizeFormatResult {
            return (num, .tb)
        }
        
        func formatGB(_ num: Double) -> SizeFormatResult {
            let tb = num / 1024
            
            if tb > 1 {
                return formatTB(tb)
            } else {
                return (num, .gb)
            }
        }
        
        func formatMB(_ num: Double) -> SizeFormatResult {
            let gb = num / 1024
            
            if gb > 1 {
                return formatGB(gb)
            } else {
                return (num, .mb)
            }
        }

        func formatKB(_ num: Double) -> SizeFormatResult {
            let mb = num / 1024
            
            if mb > 1 {
                return formatMB(mb)
            } else {
                return (num, .kb)
            }
        }
        
        func formatByte(_ num: Double) -> SizeFormatResult {
            let kb = self / 1024
            
            if kb > 1 {
                return formatKB(kb)
            } else {
                return (self, .byte)
            }
        }
        
        switch unit {
        case .byte: return formatByte(self)
        case .kb:   return formatKB(self)
        case .mb:   return formatMB(self)
        case .gb:   return formatGB(self)
        case .tb:   return formatTB(self)
        }
    }
}
