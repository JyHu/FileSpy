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
    
    var body: some View {
        makeContentView()
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
            .toolbar {
                ToolbarItem {
                    Button {
                        let openPanel = NSOpenPanel()
                        openPanel.allowsMultipleSelection = false
                        openPanel.canChooseDirectories = true
                        openPanel.canChooseFiles = true
                        guard openPanel.runModal() == .OK else { return }
                        guard let url = openPanel.url else { return }
                        
                        viewModel.load(url)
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
                    .disabled(viewModel.sortedItems.count == 0)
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
                
                Text("Drop a file or folder here")
                    .font(.title)
                    .foregroundColor(.secondary)
                
                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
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
                    
                    if viewModel.style == .treeMap {
                        makeSorterView()
                    }
                }
                .frame(height: 30)
                
                HSplitView {
                    makeChartView()
                        .frame(minWidth: 300)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    
                    FileListView()
                        .frame(minWidth: 200, maxWidth: .infinity)
                }
            }
        }
    }
    
    @ViewBuilder
    func makeChartView() -> some View {
        switch viewModel.style {
        case .treeMap: TreeMapView()
        case .radar: RadarView()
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
                
                ForEach(0..<viewModel.histories.count, id: \.self) { index in
                    let item = viewModel.histories[index]
                    
                    Button(item.name) {
                        viewModel.chooice(item)
                    }
                    .buttonStyle(.borderless)
                    
                    if index != viewModel.histories.count - 1 {
                        Image(systemName: "chevron.right")
                    }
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

