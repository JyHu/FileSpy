//
//  ColorView.swift
//  FileSpy
//
//  Created by hujinyou on 2025/3/27.
//

import SwiftUI

struct ColorView: View {
    @ObservedObject var randoms = RandomViewModel.shared
    
    var body: some View {
        ScrollView {
            LazyVStack {
                GroupBox("背景色") {
                    VStack {
                        HStack {
                            Text("策略")
                            
                            Picker("", selection: $randoms.strategy) {
                                ForEach(RandomViewModel.Strategy.allCases) { strategy in
                                    Text(strategy.name).tag(strategy)
                                }
                            }
                            .labelsHidden()
                            .pickerStyle(.segmented)
                        }
                        
                        if randoms.strategy == .hsb {
                            SliderRow("Hue", range: 0...1, value: $randoms.hueValue)
                            SliderRow("Saturation", range: 0...1, value: $randoms.saturationValue)
                            SliderRow("Brightness", range: 0...1, value: $randoms.brightnessValue)
                        } else if randoms.strategy == .rgb {
                            SliderRow("Red", range: 0...255, value: $randoms.redValue)
                            SliderRow("Green", range: 0...255, value: $randoms.greenValue)
                            SliderRow("Blue", range: 0...255, value: $randoms.blueValue)
                        }
                        
                        let colors = randoms.strategy == .hsb ? randoms.hsbColors : randoms.rgbColors
                        
                        VStack(spacing: 2) {
                            ForEach(0..<5, id: \.self) { row in
                                HStack(spacing: 2) {
                                    ForEach(0..<10, id: \.self) { column in
                                        HStack {
                                            VStack {
                                                Text("text")
                                            }
                                            .padding()
                                        }
                                        .foregroundStyle(randoms.textColor)
                                        .frame(minWidth: 50, maxWidth: .infinity)
                                        .frame(height: 30)
                                        .background(colors[row * 10 + column])
                                        .clipShape(RoundedRectangle(cornerRadius: 4))
                                    }
                                }
                            }
                        }
                    }
                    .padding()
                }
                
                GroupBox("文本色") {
                    VStack {
                        HStack {
                            Text("策略")
                            
                            Spacer()
                            
                            ColorPicker("", selection: $randoms.textColor)
                        }
                    }
                    .padding()
                }
                
                HStack {
                    Button("Save") {
                        randoms.save()
                    }
                }
            }
            .padding(.all, 8)
        }
        .padding(.all, 20)
    }
}

private struct SliderRow<T: ColorfulValueProtocol>: View {
    let title: String
    let range: ClosedRange<T>
    
    @Binding var value: RangeSliderValue<T>
    @ObservedObject var randoms = RandomViewModel.shared

    init(_ title: String, range: ClosedRange<T>, value: Binding<RangeSliderValue<T>>) {
        self.title = title
        self.range = range
        self._value = value
    }
    
    var body: some View {
        VStack(spacing: 2) {
            HStack {
                Text(title)
                
                Spacer()
                
                Text("\(value.minV.displayValue()) ~ \(value.maxV.displayValue())")
                    .fontDesign(.monospaced)
            }
            
            RangeSlider(value: $value, range: range)
        }
    }
}

private protocol ColorfulValueProtocol: RangeSliderValueType {
    func displayValue() -> String
}

extension Double: ColorfulValueProtocol {
    func displayValue() -> String {
        String(format: "%.2f", self)
    }
}

extension Int: ColorfulValueProtocol {
    func displayValue() -> String {
        return String(describing: self)
    }
}
