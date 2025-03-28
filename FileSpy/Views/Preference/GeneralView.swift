//
//  GeneralView.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/27.
//

import SwiftUI

struct GeneralView: View {
    @AppStorage(SKs.hoveringRealtimeChange) private var hoveringRealtimeChange: Bool = true

    var body: some View {
        ScrollView {
            LazyVStack {
                Toggle("hover状态实时更新", isOn: $hoveringRealtimeChange)
            }
        }
    }
}
