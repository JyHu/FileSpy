//
//  RandomViewModel.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/27.
//

import SwiftUI
import Combine

class RandomViewModel: ObservableObject {
    enum Strategy: String, Identifiable, CaseIterable {
        case hsb
        case rgb
        
        var id: String { rawValue }
        
        var name: String {
            switch self {
            case .hsb: "HSB"
            case .rgb: "RGB"
            }
        }
    }
    
    @Published var strategy: Strategy = .rgb
    
    @Published var hueValue = RangeSliderValue<Double>(minV: 0, maxV: 1)
    @Published var saturationValue = RangeSliderValue<Double>(minV: 0, maxV: 1)
    @Published var brightnessValue = RangeSliderValue<Double>(minV: 0, maxV: 1)
    
    @Published var redValue = RangeSliderValue<Int>(minV: 0, maxV: 255)
    @Published var greenValue = RangeSliderValue<Int>(minV: 0, maxV: 255)
    @Published var blueValue = RangeSliderValue<Int>(minV: 0, maxV: 255)
    
    @Published var hsbColors: [Color] = []
    @Published var rgbColors: [Color] = []
    
    @Published var textColor: Color = Color(.labelColor)
    
    private var cancellables = Set<AnyCancellable>()
    
    static let shared = RandomViewModel()
    
    init() {
        if let dict = UserDefaults.standard.dictionary(forKey: "com.auu.randomPreference") {
            if let hsb = dict["hsb"] as? [String: Any] {
                self.hueValue = hsb.makeRangeValue("hue", defaultValue: hueValue)
                self.saturationValue = hsb.makeRangeValue("saturation", defaultValue: saturationValue)
                self.brightnessValue = hsb.makeRangeValue("brightness", defaultValue: brightnessValue)
            }
            
            if let rgb = dict["rgb"] as? [String: Any] {
                self.redValue = rgb.makeRangeValue("red", defaultValue: redValue)
                self.greenValue = rgb.makeRangeValue("green", defaultValue: greenValue)
                self.blueValue = rgb.makeRangeValue("blue", defaultValue: blueValue)
            }
            
            if let val = dict["text"] as? [String: Int] {
                self.textColor = Color(keyValues: val)
            }
        }
        
        Publishers.CombineLatest3($hueValue, $saturationValue, $brightnessValue)
            .sink { [weak self] _ in
                self?.generateHSBColors()
            }
            .store(in: &cancellables)
        
        Publishers.CombineLatest3($redValue, $greenValue, $blueValue)
            .sink { [weak self] _ in
                self?.generateRGBColors()
            }
            .store(in: &cancellables)
        
        generateHSBColors()
        generateRGBColors()
    }
    
    deinit {
        cancellables.forEach { $0.cancel() }
    }
    
    func randomColor() -> Color {
        switch strategy {
        case .hsb: generateHSBColor()
        case .rgb: generateRGBColor()
        }
    }
    
    func save() {
        let dict: [String: Any] = [
            "strategy": strategy.rawValue,
            "hsb": [
                "hue": hueValue.keyValues,
                "saturation": saturationValue.keyValues,
                "brightness": brightnessValue.keyValues
            ],
            "rgb": [
                "red": redValue.keyValues,
                "green": greenValue.keyValues,
                "blue": blueValue.keyValues
            ],
            "text": textColor.keyValues ?? [:]
        ]
        
        UserDefaults.standard.set(dict, forKey: "com.auu.randomPreference")
        UserDefaults.standard.synchronize()
    }
}

private extension RandomViewModel {
    func generateHSBColor() -> Color {
        let hueRange = hueValue.minV...hueValue.maxV
        let saturationRange = saturationValue.minV...saturationValue.maxV
        let brightnessRange = brightnessValue.minV...brightnessValue.maxV
        
        return Color(
            hue: Double.random(in: hueRange),
            saturation: Double.random(in: saturationRange),
            brightness: Double.random(in: brightnessRange)
        )
    }
    
    func generateRGBColor() -> Color {
        func d(_ val: Int) -> Double {
            Double(val) / 255.0
        }
        
        let redRange = d(redValue.minV)...d(redValue.maxV)
        let greenRange = d(greenValue.minV)...d(greenValue.maxV)
        let blueRange = d(blueValue.minV)...d(blueValue.maxV)
        
        return Color(
            red: Double.random(in: redRange),
            green: Double.random(in: greenRange),
            blue: Double.random(in: blueRange)
        )
    }
    
    func generateHSBColors() {
        hsbColors = (0..<50).map { _ in generateHSBColor() }
    }
    
    func generateRGBColors() {
        rgbColors = (0..<50).map { _ in generateRGBColor() }
    }
}

private extension Dictionary where Key == String {
    func makeRangeValue<T>(_ key: String, defaultValue: RangeSliderValue<T>) -> RangeSliderValue<T> {
        return RangeSliderValue(anyValue: self[key]) ?? defaultValue
    }
}
