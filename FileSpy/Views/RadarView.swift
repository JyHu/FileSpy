//
//  RadarView.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/23.
//

import SwiftUI

struct RadarView: View {
    
    @ObservedObject var viewModel = FSViewModel.shared
    
    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            
            if let fileItem = viewModel.currentActiveNode() {
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                let radius = min(size.width, size.height) / 2 - 10
                
                Canvas { context, size in
                    func draw(item: FileItem) {
                        for child in item.sortedChildren {
                            draw(item: child)
                        }
                        
                        let expand: Double = item.id == viewModel.hoveringItem?.id ? 5 : 0
                        let r = radius * Double(item.radarInfo.level) / Double(viewModel.maxRadarLevel) + expand
                        
                        var path = Path()
                        path.move(to: center)
                        path.addArc(
                            center: center,
                            radius: r,
                            startAngle: Angle(degrees: item.radarInfo.startDegree),
                            endAngle: Angle(degrees: item.radarInfo.endDegree),
                            clockwise: false
                        )
                        path.closeSubpath()
                        context.fill(path, with: .color(item.color))
                    }
                    
                    draw(item: fileItem)
                    
                    if let hoveringItem = viewModel.hoveringItem {
                        context.draw(Text(hoveringItem.displayInfo), at: center)
                    } else {
                        context.draw(Text(fileItem.displayInfo), at: center)
                    }
                }
                .frame(width: size.width, height: size.height)
                .onContinuousHover { hover in
                    switch hover {
                    case .active(let cGPoint):
                        viewModel.findHoveringRadarItem(at: cGPoint, center: center, radius: radius)
                    case .ended:
                        viewModel.hoveringItem = nil
                    }
                }
                .onTapGesture {
                    viewModel.performClickAction()
                }
            } else {
                VStack {
                    
                }
            }
        }
    }
}
