//
//  Color+.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/23.
//

import SwiftUI

extension Color {
    static var random: Color {
        Color(hue: .random(in: 0...1), saturation: 0.7, brightness: 0.9)
    }
}
