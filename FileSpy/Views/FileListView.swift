//
//  FileListView.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/23.
//

import SwiftUI

struct FileListView: View {
    @ObservedObject var viewModel = FSViewModel.shared
    
    var body: some View {
        VStack {
            ScrollView {
                if let items = activeFileItems() {
                    LazyVStack {
                        ForEach(items) { child in
                            if child.children == nil {
                                makeFileRow(of: child)
                            } else {
                                Button {
                                    viewModel.chooice(child)
                                } label: {
                                    makeFileRow(of: child)
                                }
                                .buttonStyle(.borderless)
                            }
                        }
                    }
                    .padding(.vertical, 5)
                } else {
                    VStack { }
                }
            }
        }
    }
}

private extension FileListView {
    @ViewBuilder
    func makeFileRow(of item: FileItem) -> some View {
        HStack {
            HStack {
                Image(systemName: item.children == nil ? "doc" : "folder")
                    .frame(width: 30)
                
                Text(item.name)
                
                Spacer()
                
                let (size, unit) = Double(item.size).formatFileSize()
                
                Text("\(size, specifier: "%.2f") \(unit.unit)")
                    .foregroundColor(.gray)
            }
        }
        .frame(height: 20)
        .padding(.horizontal, 10)
    }
    
    func activeFileItems() -> [FileItem]? {
        if let items = viewModel.hoveringItem?.fileItem.children, items.count > 0 {
            return items
        }
        
        if viewModel.sortedItems.count > 0 {
            return viewModel.sortedItems
        }
        
        return nil
    }
}
