//
//  FileItem+Pie.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/27.
//

import SwiftUI

extension FileItem {
    func calculatePieAngles() {
        if sortedChildren.isEmpty {
            return
        }
        
        let total = sortedChildren.reduce(0, { $0 + $1.size })
        var startDegree: Double = 0
        
        for child in sortedChildren {
            child.calculatePieAngles()
            
            let endDegree = startDegree + Double(child.size) / Double(total) * 360
            child.pieInfo = PieInfo(startDegree: startDegree, endDegree: endDegree)
            startDegree = endDegree
        }
    }
}
