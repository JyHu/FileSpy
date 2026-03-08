//
//  RootView.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/23.
//

import SwiftUI
import Cocoa

struct RootView: View {
    @ObservedObject var viewModel = FSViewModel.shared
    @AppStorage(SKs.hoveringRealtimeChange) private var hoveringRealtimeChange: Bool = true

    var body: some View {
        makeContentView()
            .toolbar {
                ToolbarItem {
                    Button {
                        chooiceFile()
                    } label: {
                        Image(systemName: "folder")
                    }
                }
                
                ToolbarItem {
                    Button {
                        let savePanel = NSSavePanel()
                        savePanel.allowedContentTypes = [ .json ]
                        guard savePanel.runModal() == .OK else { return }
                        guard let url = savePanel.url else { return }
                        
                        viewModel.save(to: url)
                    } label: {
                        Image(systemName: "sdcard")
                    }
                    .disabled(viewModel.fileHandler == nil)
                }
            }
            .onDrop(of: [ .fileURL ], isTargeted: nil) { providers in
                providers.first?.loadItem(forTypeIdentifier: "public.file-url", options: nil) { item, error in
                    if let data = item as? Data, let fileURL = URL(dataRepresentation: data, relativeTo: nil) {
                        DispatchQueue.main.async {
                            viewModel.load(fileURL)
                        }
                    }
                }
                return true
            }
    }
}

private extension RootView {
    @ViewBuilder
    func makeContentView() -> some View {
        if viewModel.fileHandler == nil {
            VStack {
                Spacer()
                
                Text("Drop a file or folder, or double click here")
                    .font(.title)
                    .foregroundColor(.secondary)
                
                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.secondary.opacity(0.1))
            .onTapGesture(count: 2) {
                chooiceFile()
            }
        } else {
            VSplitView {
                HStack {
                    Menu {
                        ForEach(VisualStyle.allCases) { style in
                            Button {
                                viewModel.style = style
                            } label: {
                                Label(style.displayName, systemImage: style.systemSymbolName)
                            }
                            .keyboardShortcut(style.keyEquivalent, modifiers: .command)
                        }
                    } label: {
                        HStack(spacing: 2) {
                            Text(viewModel.style.displayName)
                            Image(systemName: "chevron.up.chevron.down")
                                .font(.system(size: 10))
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    Divider()
                    
                    makePathView()
                    
                    Spacer()
                    
                    makeSorterView()
                }
                .frame(height: 30)
                .padding(.horizontal, 18)
                
                HSplitView {
                    makeChartView()
                        .frame(minWidth: 300)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    
                    FileListView()
                        .frame(minWidth: 200, maxWidth: 500)
                }
            }
        }
    }
    
    @ViewBuilder
    func makeChartView() -> some View {
        switch viewModel.style {
        case .treeMap: TreeMapView()
        case .radar: RadarView()
        case .pie: PieChartView()
        }
    }
    
    @ViewBuilder
    func makePathView() -> some View {
        ScrollView(.horizontal) {
            HStack(spacing: 5) {
                Button {
                    viewModel.popToRoot()
                } label: {
                    Image(systemName: "house")
                }
                .buttonStyle(.borderless)
                
                let histories = hoveringRealtimeChange ? (viewModel.hoveringItem?.routePath ?? viewModel.histories) : viewModel.histories
                
                ForEach(0..<histories.count, id: \.self) { index in
                    let item = histories[index]
                    
                    Button(item.name) {
                        viewModel.chooice(item)
                    }
                    .buttonStyle(.borderless)
                    .foregroundStyle(Color(.labelColor))
                    
                    if index != histories.count - 1 {
                        Image(systemName: "chevron.right")
                            .foregroundStyle(.secondary)
                    }
                }
                
                if let url = viewModel.currentActiveNode()?.url {
                    Button {
                        NSWorkspace.shared.activateFileViewerSelecting([url])
                    } label: {
                        Image(systemName: "arrowshape.turn.up.right.fill")
                            .foregroundStyle(Color.accentColor)
                    }
                    .buttonStyle(.borderless)
                }
            }
        }
    }
    
    @ViewBuilder
    func makeSorterView() -> some View {
        ForEach(SorterCategory.allCases) { category in
            Button {
                viewModel.resort(category)
            } label: {
                let isActive = category == viewModel.sortCategory && viewModel.sortStrategy != .none
                
                HStack(spacing: 2) {
                    Text(category.displayName)
                    
                    if category == viewModel.sortCategory {
                        if let symbolName = viewModel.sortStrategy.systemSymbolName {
                            Image(systemName: symbolName)
                        }
                    }
                }
                .foregroundColor(isActive ? .accentColor : .primary)
            }
            .buttonStyle(.borderless)
        }
    }
}

private extension RootView {
    func chooiceFile() {
        let openPanel = NSOpenPanel()
        openPanel.allowsMultipleSelection = false
        openPanel.canChooseDirectories = true
        openPanel.canChooseFiles = true
        guard openPanel.runModal() == .OK else { return }
        guard let url = openPanel.url else { return }
        
        viewModel.load(url)
    }
}
