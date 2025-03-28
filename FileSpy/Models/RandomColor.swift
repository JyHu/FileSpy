//
//  RandomColor.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/27.
//

import SwiftUI

class RandomColor: ObservableObject {
    enum Strategy: String, Identifiable, CaseIterable {
        case hsb
        case rgb
        
        var id: String { rawValue }
    }
}
