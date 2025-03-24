//
//  TreeMapView.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/23.
//

import SwiftUI

private struct HeatWeight {
    let weight: Double
    let color = Color.random
    let items: [FileItem]
}

struct TreeMapView: View {
    @ObservedObject var viewModel = FSViewModel.shared
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .topLeading) {
                if viewModel.sortedItems.count == 0 {
                    VStack { }
                } else {
                    heatMap(for: viewModel.sortedItems, in: geometry.size)
                }
            }
        }
    }
    
    @ViewBuilder
    func heatMap(for items: [FileItem], in size: CGSize) -> some View {
        if items.count == 1 {
            makeFileBlock(items[0], size: size)
        } else if items.count > 1 {
            heatMap2(for: items, in: size)
        }
    }
    
    @ViewBuilder
    func heatMap2(for items: [FileItem], in size: CGSize) -> some View {
        let width = size.width
        let height = size.height
        
        let (leading, trailing) = split(items: items)
        
        if width > height {
            HStack(spacing: 1) {
                heatMap(for: leading.items, in: CGSizeMake((width - 1) * leading.weight, height))
                heatMap(for: trailing.items, in: CGSizeMake((width - 1) * trailing.weight, height))
            }
        } else {
            VStack(spacing: 1) {
                heatMap(for: leading.items, in: CGSizeMake(width, (height - 1) * leading.weight))
                heatMap(for: trailing.items, in: CGSizeMake(width, (height - 1) * trailing.weight))
            }
        }
    }
    
    @ViewBuilder
    func makeFileBlock(_ file: FileItem, size: CGSize) -> some View {
        let sizeVal = Double(file.size).formatFileSize()
        
        Button {
            if file.children == nil {
                print("file: \(file.name)")
            } else {
                viewModel.chooice(file)
            }
        } label: {
            let isSmall = size.isLessThan(50)
            
            VStack {
                if isSmall {
                    if size.isLessThan(24) {
                        if size.isLessThan(12) {
                            
                        } else {
                            Text("...")
                                .font(.system(size: min(size.width, size.height) * 0.5))
                        }
                    } else {
                        Text("...")
                    }
                } else {
                    Text(file.name)
                    Text("\(sizeVal.size, specifier: "%.2f") \(sizeVal.unit.unit)")
                }
            }
            .padding(.all, isSmall ? 0 : 5)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(file.color)
        }
        .buttonStyle(.borderless)
        .frame(width: size.width, height: size.height)
        .help("\(file.name)\n\(sizeVal.size, specifier: "%.2f") \(sizeVal.unit.unit)")
    }
    
    private func split(items: [FileItem]) -> (HeatWeight, HeatWeight) {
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

private extension CGSize {
    func isLessThan(_ val: Double) -> Bool {
        width < val || height < val
    }
}
