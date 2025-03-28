//
//  PreferenceView.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/27.
//

import SwiftUI

struct PreferenceView: View {
    @State private var preferType: PreferenceType = .general
    
    var body: some View {
        HSplitView {
            ScrollView {
                LazyVStack(spacing: 2) {
                    ForEach(PreferenceType.allCases) { type in
                        Button {
                            preferType = type
                        } label: {
                            HStack {
                                Image(systemName: type.systemName)
                                    .frame(width: 30)
                                Text(type.name)
                                
                                Spacer()
                            }
                            .font(.system(size: 15))
                            .modifier(PreferModifier(isSelected: preferType == type))
                        }
                        .buttonStyle(.borderless)
                    }
                }
                .padding(.horizontal, 18)
            }
            .padding(.vertical, 20)
            .frame(width: 320)
            
            makePreferenceContent()
                .frame(maxWidth: .infinity)
        }
        .toolbar {
            ToolbarItem {
                Button("aa") {
                    
                }
            }
        }
    }
}

private extension PreferenceView {
    @ViewBuilder
    func makePreferenceContent() -> some View {
        switch preferType {
        case .general: GeneralView()
        case .colors: ColorView()
        }
    }
}

private struct PreferModifier: ViewModifier {
    let isSelected: Bool
    @State private var isHovering: Bool = false
    
    func body(content: Content) -> some View {
        let color: Color = isSelected ? .accentColor : (isHovering ? .accentColor.opacity(0.3) : .clear)
        
        content
            .frame(maxWidth: .infinity)
            .frame(height: 30)
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(color)
            .clipShape(RoundedRectangle(cornerRadius: 5))
            .foregroundStyle(isSelected ? .white : Color(.labelColor))
            .onHover {
                isHovering = $0
            }
    }
}
