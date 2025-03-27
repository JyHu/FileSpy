//
//  TreeMapView.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/23.
//

import SwiftUI

struct TreeMapView: View {
    @ObservedObject var viewModel = FSViewModel.shared
    
    var body: some View {
        if let currentNode = viewModel.currentActiveNode() {
            _TreeMapView(fileItem: currentNode)
        } else {
            VStack { }
        }
    }
}

private extension CGSize {
    func isLessThan(_ val: Double) -> Bool {
        width < val || height < val
    }
}

private struct _TreeMapView: View {
    @ObservedObject var fileItem: FileItem
    @ObservedObject var viewModel = FSViewModel.shared

    var body: some View {
        GeometryReader { proxy in
            Canvas { context, size in
                fileItem.buildForTreeMapChart(canvasSize: size)
                
                for child in fileItem.sortedChildren {
                    if child.id == viewModel.hoveringItem?.id {
                        continue
                    }
                    
                    context.drawFileItem(child, isSelected: false)
                }
                
                if let hoveringItem = viewModel.hoveringItem {
                    context.drawFileItem(hoveringItem, isSelected: true)
                }
            }
            .onContinuousHover { phase in
                switch phase {
                case .active(let cGPoint):
                    viewModel.findHoveringTreeMapItem(at: cGPoint)
                case .ended:
                    viewModel.hoveringItem = nil
                }
            }
            .onTapGesture {
                viewModel.performClickAction()
            }
        }
    }
}

extension GraphicsContext {
    func drawFileItem(_ fileItem: FileItem, isSelected: Bool) {
        let rect = fileItem.blockRect

        fill(Path(rect), with: .color(fileItem.color))
        
        if rect.size.isLessThan(12) { return }
        
        if rect.size.isLessThan(24) {
            drawDots(in: rect, fontSize: min(rect.size.width, rect.size.height) * 0.5)
        } else if rect.size.isLessThan(50) {
            drawDots(in: rect, fontSize: 12)
        } else {
            let sizeVal = Double(fileItem.size).formatFileSize()
            let text = String(format: "\(fileItem.name)\n%.2f \(sizeVal.unit.unit)", sizeVal.size)
            let insetRect = rect.insetBy(dx: 5, dy: 5)
            
            if let (fontSize, textSize) = text.suitableFontSize(in: insetRect) {
                drawText(text, in: textSize.centered(in: insetRect), fontSize: fontSize)
            } else {
                drawDots(in: rect, fontSize: 12)
            }
        }
    }
    
    private func drawDots(in rect: CGRect, fontSize: CGFloat) {
        let text = "..."
        let size = text.boundingSize(with: fontSize, in: rect.size)
        let insetRect = size.centered(in: rect)
        drawText(text, in: insetRect, fontSize: fontSize)
    }

    private func drawText(_ text: String, in rect: CGRect, fontSize: CGFloat) {
        let resolvedText = Text(text)
            .font(.system(size: fontSize))
            .foregroundColor(.black)
        
        draw(resolvedText, in: rect)
    }
}

