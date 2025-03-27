//
//  PieChartView.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/27.
//

import SwiftUI

struct PieChartView: View {
    @ObservedObject var viewModel = FSViewModel.shared
    
    var body: some View {
        if let currentNode = viewModel.currentActiveNode() {
            _PieChart(fileItem: currentNode)
        } else {
            VStack { }
        }
    }
}

private struct _PieChart: View {
    @ObservedObject var fileItem: FileItem
    @ObservedObject var viewModel = FSViewModel.shared
    
    var body: some View {
        if let fileItem = viewModel.currentActiveNode() {
            GeometryReader { proxy in
                let size = proxy.size
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                let radius: Double = min(size.width, size.height) / 2.0 - 10.0
                
                Canvas { context, _ in
                    for child in fileItem.sortedChildren {
                        let expand: Double = child.id == viewModel.hoveringItem?.id ? 5 : 0
                        
                        var path = Path()
                        path.move(to: center)
                        
                        path.addArc(
                            center: center,
                            radius: radius + expand,
                            startAngle: Angle(degrees: child.pieInfo.startDegree),
                            endAngle: Angle(degrees: child.pieInfo.endDegree),
                            clockwise: false
                        )
                        
                        path.closeSubpath()
                        context.fill(path, with: .color(child.color))
                    }
                }
                .onContinuousHover { phase in
                    switch phase {
                    case .active(let cGPoint): viewModel.findHoveringPieItem(at: cGPoint, center: center, radius: radius)
                    case .ended: viewModel.hoveringItem = nil
                    }
                }
                .onTapGesture {
                    viewModel.performClickAction()
                }
            }
        } else {
            EmptyView()
        }
    }
}
