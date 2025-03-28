//
//  FileSpyApp.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/23.
//

import SwiftUI

@main
struct FileSpyApp: App {
    @ObservedObject var viewModel = FSViewModel.shared
    @Environment(\.openWindow) var openWindow

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .windowToolbarStyle(.unifiedCompact)
        .commands {
            CommandGroup(replacing: .newItem) {
                ForEach(VisualStyle.allCases) { style in
                    Button {
                        viewModel.style = style
                    } label: {
                        Label(style.displayName, systemImage: style.systemSymbolName)
                    }
                    .keyboardShortcut(style.keyEquivalent, modifiers: .command)
                }
            }
            
            CommandGroup(replacing: .appSettings) {
                Button("Preference") {
                    openWindow(id: WKs.preference)
                }
                .keyboardShortcut(",", modifiers: .command)
            }
        }
        
        WindowGroup(id: WKs.preference) {
            PreferenceView()
        }
        .windowToolbarStyle(.unifiedCompact)
    }
}
