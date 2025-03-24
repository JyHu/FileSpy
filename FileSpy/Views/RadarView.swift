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
            
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let radius = min(size.width, size.height) / 2 - 10
            
            Canvas { context, size in
                func draw(fan: FanItem, active: Bool) {
                    let r = radius * Double(fan.level) / Double(viewModel.maxLevel) + (active ? 5 : 0)
                    
                    var path = Path()
                    path.move(to: center)
                    path.addArc(center: center, radius: r, startAngle: Angle(degrees: fan.startDegree), endAngle: Angle(degrees: fan.endDegree), clockwise: false)
                    path.closeSubpath()
                    context.fill(path, with: .color(fan.fileItem.color))
                }
                
                var hoveringItem: FanItem?
                
                for fan in viewModel.fanItems {
                    if fan.id == viewModel.hoveringItem?.id {
                        hoveringItem = fan
                        continue
                    }
                    
                    draw(fan: fan, active: false)
                }
                
                if let hoveringItem {
                    draw(fan: hoveringItem, active: true)
                }
            }
            .frame(width: size.width, height: size.height)
            .onContinuousHover { hover in
                switch hover {
                case .active(let cGPoint): viewModel.findHoveringItem(at: cGPoint, center: center, radius: radius)
                case .ended: viewModel.hoveringItem = nil
                }
            }
            .onTapGesture {
                viewModel.performClickAction()
            }
        }
    }
}
