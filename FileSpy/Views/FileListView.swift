//
//  FileListView.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/23.
//

import SwiftUI

/// 右侧文件列表页面
struct FileListView: View {
    @ObservedObject var viewModel = FSViewModel.shared
    @AppStorage(SKs.hoveringRealtimeChange) private var hoveringRealtimeChange: Bool = true

    var body: some View {
        VStack {
            ScrollView {
                if let item = hoveringRealtimeChange ? (viewModel.hoveringItem ?? viewModel.currentActiveNode()) : viewModel.currentActiveNode() {
                    _FileListView(fileItem: item)
                } else {
                    Text("No Data")
                }
            }
        }
    }
}

private struct _FileListView: View {
    @ObservedObject var fileItem: FileItem
    @ObservedObject var viewModel = FSViewModel.shared
    
    var body: some View {
        LazyVStack {
            ForEach(fileItem.sortedChildren) { child in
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
    }

    @ViewBuilder
    func makeFileRow(of item: FileItem) -> some View {
        HStack {
            HStack {
                RoundedRectangle(cornerRadius: 3)
                    .fill(item.color)
                    .frame(width: 24, height: 18)
                
                Image(systemName: item.isDirectory ? "folder" : "doc")
                    .frame(width: 30)
                    .foregroundStyle(Color(.labelColor))
                
                Text(item.name)
                    .foregroundStyle(Color(.labelColor))
                
                Spacer()
                
                let (size, unit) = Double(item.size).formatFileSize()
                
                Text("\(size, specifier: "%.2f") \(unit.unit)")
                    .foregroundColor(.gray)
            }
        }
        .frame(height: 20)
        .padding(.horizontal, 10)
        .contextMenu {
            if let url = item.url {
                Button {
                    NSWorkspace.shared.activateFileViewerSelecting([url])
                } label: {
                    HStack {
                        Image(systemName: "folder")
                        Text("Activate")
                    }
                }
                
                Button {
                    viewModel.chooice(item)
                } label: {
                    HStack {
                        Image(systemName: "hand.tap")
                        Text("Select")
                    }
                }
            }
        }
    }
}
