//
//  FileItem+TreeMap.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/26.
//

import SwiftUI

private struct HeatWeight {
    let weight: Double
    let color = Color.random
    let items: [FileItem]
}

extension FileItem {
    /// 计算treemap视图的所有尺寸
    func buildForTreeMapChart(canvasSize: CGSize, space: Double = 1) {
        calculate(rect: CGRect(origin: .zero, size: canvasSize), items: sortedChildren, space: space)
    }
}

private extension FileItem {
    func calculate(rect: CGRect, items: [FileItem], space: Double = 1) {
        if items.count == 0 {
            return
        }
        
        if items.count == 1 {
            items[0].blockRect = rect
            return
        }
        
        let (leading, trailing) = split(items: items)
        
        if rect.width > rect.height {
            let leadingWidth = leading.weight * (rect.width - space)
            let trailingWidth = trailing.weight * (rect.width - space)
            
            calculate(
                rect: CGRect(
                    x: rect.minX,
                    y: rect.minY,
                    width: leadingWidth,
                    height: rect.height
                ),
                items: leading.items,
                space: space
            )
            
            calculate(
                rect: CGRect(
                    x: rect.minX + leadingWidth + space,
                    y: rect.minY,
                    width: trailingWidth,
                    height: rect.height
                ),
                items: trailing.items,
                space: space
            )
        } else {
            let leadingHeight = leading.weight * (rect.height - space)
            let trailingHeight = trailing.weight * (rect.height - space)
            
            calculate(
                rect: CGRect(
                    x: rect.minX,
                    y: rect.minY,
                    width: rect.width,
                    height: leadingHeight
                ),
                items: leading.items,
                space: space
            )
            
            calculate(
                rect: CGRect(
                    x: rect.minX,
                    y: rect.minY + leadingHeight + space,
                    width: rect.width,
                    height: trailingHeight
                ),
                items: trailing.items,
                space: space
            )
        }
    }
    
    func split(items: [FileItem]) -> (HeatWeight, HeatWeight) {
        let center = items.count / 2
        
        let leading = Array(items.prefix(center))
        let trailing = Array(items.suffix(from: center))
        
        let leadingSize: Double = leading.reduce(0) { $0 + Double($1.size) }
        let trailingSize: Double = trailing.reduce(0) { $0 + Double($1.size) }
        
        let totalSize = leadingSize + trailingSize
        
        return (
            HeatWeight(weight: leadingSize / totalSize, items: leading),
            HeatWeight(weight: trailingSize / totalSize, items: trailing)
        )
    }
}
