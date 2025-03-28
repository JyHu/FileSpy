//
//  SliderView.swift
//  MaxVision
//
//  Created by hujinyou on 2025/2/15.
//

import SwiftUI

typealias RangeSliderValueType = Numeric & Equatable & Codable & Comparable

struct RangeSliderValue <T: RangeSliderValueType>: Codable {
    let minV: T
    let maxV: T
    
    init(minV: T, maxV: T) {
        self.minV = minV
        self.maxV = maxV
    }
    
    init?(anyValue: Any?) {
        guard let keyValues = anyValue as? [String: T] else {
            return nil
        }
        
        self.init(keyValues: keyValues)
    }
    
    init?(keyValues: [String: T]) {
        guard let minV = keyValues["min"], let maxV = keyValues["max"] else {
            return nil
        }
        
        self.minV = minV
        self.maxV = maxV
    }
    
    enum CodingKeys: String, CodingKey {
        case minV
        case maxV
    }
    
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        minV = try container.decode(T.self, forKey: .minV)
        maxV = try container.decode(T.self, forKey: .maxV)
    }
    
    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(minV, forKey: .minV)
        try container.encode(maxV, forKey: .maxV)
    }
    
    var keyValues: [String: T] {
        return [
            "min": minV,
            "max": maxV
        ]
    }
}

private enum _RangeSliderSquareSide {
    case left
    case right
}

struct RangeSlider<T: RangeSliderValueType>: View {
    @Binding var value: RangeSliderValue<T>
    
    let range: ClosedRange<T>
    
    @State private var squareSide: _RangeSliderSquareSide?

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            
            /// 滑动条的高度
            let sliderHeight = size.height * 0.6
            /// 滑动条的弧度
            let sliderRadius = sliderHeight / 2
            /// 滑动条的y坐标
            let sliderY = (size.height - sliderHeight) / 2
            
            /// 滑块的宽高，圆形
            let squareSize = size.height
            
            let squareRadius = squareSize / 2
            
            /// 滑动条显示的数值范围
            let sliderMax = convertToDouble(range.upperBound - range.lowerBound)
            
            /// 将 range 数值范围映射到滑动条
            /// 滑块的宽度不算
            let step = (size.width - squareSize * 2) / sliderMax

            let leftSquareX = calcX(value.minV, step: step)
            let rightSquareX = calcX(value.maxV, step: step) + squareSize

            ///
            ///
            ///         ╭────╮                     ╭────╮╌╌╌╌╌╌╌╌╌╌╌╌╌ m
            ///   ╭╴────╯    ╰─────────────────────╯    ╰─────╮╌╌╌╌╌╌╌ n
            ///   ╰─────╮    ╭─────────────────────╮    ╭─────╯╌╌╌╌╌╌╌ p
            ///   ┆     ╰────╯                     ╰────╯╌╌╌╌╌┆╌╌╌╌╌╌╌ q
            ///   ┆     ┆    ┆                     ┆    ┆     ┆
            ///   ┆     ┆    ┆                     ┆    ┆     ┆
            ///   ┆     ┆    ┆                     ┆    ┆     ┆
            ///   a     b    c                     d    e     f
            ///
            ///  a: 滑动条的最左侧，表示最小值，即 range.lowerBound
            ///  f: 滑动条的最右侧，表示最大值，即 range.upperBound
            ///
            ///  b-c: 左侧的滑块
            ///  d-e: 右侧的滑块
            ///
            ///  b: 左侧滑块的 x 坐标位置，即 leftSquareX
            ///  d: 右侧滑块的 x 坐标位置，即 rightSquareX
            ///
            ///  ab + cd + ef: 实际有效的滑动数值区间，滑块区域的宽度不计算
            ///
            
            Canvas { context, _ in
                /// 绘制滑条背景
                context.fill(Path(roundedRect: CGRect(x: 0, y: sliderY, width: size.width, height: sliderHeight), cornerRadius: sliderRadius), with: .color(.gray.opacity(0.6)))

                /// 绘制选中区间
                context.fill(Path(CGRect(x: leftSquareX + squareRadius, y: sliderY, width: rightSquareX - leftSquareX, height: sliderHeight)), with: .color(Color.accentColor))

                /// 绘制左侧滑块
                context.fill(Path(ellipseIn: CGRect(x: leftSquareX, y: 0, width: squareSize, height: squareSize)), with: .color(.white))

                /// 绘制右侧滑块
                context.fill(Path(ellipseIn: CGRect(x: rightSquareX, y: 0, width: squareSize, height: squareSize)), with: .color(.white))
            }
            .frame(width: size.width, height: size.height)
            .simultaneousGesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let location = value.location

                        if let squareSide {
                            let newV: Double
                            if squareSide == .left {
                                newV = location.x / step
                            } else {
                                newV = (location.x - squareSize) / step
                            }

                            let newValue = convertFromDouble(newV) + range.lowerBound

                            let minV: T
                            let maxV: T
                            
                            if squareSide == .left {
                                minV = max(range.lowerBound, min(newValue, self.value.maxV))
                                maxV = self.value.maxV
                            } else {
                                minV = self.value.minV
                                maxV = min(range.upperBound, max(newValue, self.value.minV))
                            }
                            
                            self.value = RangeSliderValue(minV: minV, maxV: maxV)
                        } else {
                            if location.x > leftSquareX && location.x < leftSquareX + squareSize {
                                self.squareSide = .left
                            } else if location.x > rightSquareX && location.x < rightSquareX + squareSize {
                                self.squareSide = .right
                            }
                        }
                    }
                    .onEnded { _ in
                        squareSide = nil
                    }
            )
        }
        .frame(height: 24)
    }
}

private extension RangeSlider {
    /// 计算 `value` 在滑动条上的 `x` 坐标
    func calcX(_ value: T, step: CGFloat) -> CGFloat {
        let validValue = min(max(range.lowerBound, value), range.upperBound)
        return CGFloat(convertToDouble(validValue - range.lowerBound)) * step
    }

    /// 统一 `T` 到 `Double` 的转换
    func convertToDouble(_ value: T) -> Double {
        if let v = value as? any BinaryInteger {
            return Double(v)
        } else if let v = value as? any BinaryFloatingPoint {
            return Double(v)
        }
        return 0
    }

    /// 统一 `Double` 到 `T` 的转换
    func convertFromDouble(_ value: Double) -> T {
        if T.self == Int.self {
            return Int(value) as! T
        } else if T.self == UInt.self {
            return UInt(value) as! T
        } else if T.self == Float.self {
            return Float(value) as! T
        } else if T.self == Double.self {
            return value as! T
        }
        
        return range.lowerBound
    }
}
