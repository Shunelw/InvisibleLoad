//
//  StressItemView.swift
//  InvisibleLoad
//
//  Created by Shune Lai Wai on 19/8/2569 BE.
//

import SwiftUI

struct StressItemView: View {

    let item: StressItem
    let dropTargetFrame: CGRect
    let onDrop: () -> Void

    @State private var offset: CGSize = .zero
    @State private var isDragging = false

    var body: some View {

        VStack(spacing: 8) {
            ResponsibilityStonePreview(item: item)
                .frame(height: 36)

            Text(item.name)
                .font(.caption)
                .fontWeight(.medium)
                .lineLimit(2)
                .minimumScaleFactor(0.72)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, minHeight: 92)
        .padding(10)
        .background(item.kind.color.opacity(0.1), in: RoundedRectangle(cornerRadius: 15))
        .overlay(
            RoundedRectangle(cornerRadius: 15)
                .stroke(item.kind.color.opacity(0.24), lineWidth: 1)
        )
        .shadow(
            color: .black.opacity(isDragging ? 0.18 : 0.05 + Double(item.kind.densityMultiplier) * 0.02),
            radius: isDragging ? 12 : 3 + item.kind.densityMultiplier * 1.8,
            y: isDragging ? 8 : 2 + item.kind.densityMultiplier
        )
        .scaleEffect(isDragging ? 1.08 : 1)
        .offset(offset)
        .zIndex(isDragging ? 1 : 0)
        .animation(.spring(response: 0.3, dampingFraction: 0.78), value: isDragging)
        .gesture(
            DragGesture(coordinateSpace: .global)
                .onChanged { value in
                    isDragging = true
                    offset = value.translation
                }
                .onEnded { value in
                    let wasDroppedInBackpack = dropTargetFrame.contains(value.location)

                    if wasDroppedInBackpack {
                        onDrop()
                    }

                    withAnimation(.spring(response: 0.35, dampingFraction: 0.72)) {
                        offset = .zero
                        isDragging = false
                    }
                }
        )
        .accessibilityLabel("Drag \(item.name) into the backpack")
    }
}

private struct ResponsibilityStonePreview: View {
    let item: StressItem

    var body: some View {
        ZStack {
            ForEach(0..<item.kind.stoneCount, id: \.self) { index in
                Capsule()
                    .fill(stoneGradient)
                    .frame(
                        width: stoneWidth(for: index),
                        height: stoneHeight(for: index)
                    )
                    .overlay {
                        Capsule()
                            .stroke(.white.opacity(item.kind == .financialPressure ? 0.12 : 0.24), lineWidth: 1)
                    }
                    .offset(offset(for: index))
                    .rotationEffect(.degrees(rotation(for: index)))
                    .shadow(
                        color: .black.opacity(0.08 + Double(item.kind.densityMultiplier) * 0.07),
                        radius: item.kind == .personalGoals ? 1.5 : 3,
                        y: item.kind == .financialPressure ? 4 : 2
                    )
            }

            Image(systemName: item.icon)
                .font(.system(size: iconSize, weight: .semibold))
                .foregroundStyle(iconColor)
                .offset(y: item.kind == .socialPressure ? -1 : 0)
        }
    }

    private var iconSize: CGFloat {
        item.kind == .socialPressure ? 13 : 15
    }

    private var iconColor: Color {
        item.kind == .personalGoals ? .white : .white.opacity(0.84)
    }

    private var stoneGradient: LinearGradient {
        let baseColor = item.kind.color
        let endColor: Color = item.kind == .financialPressure ? .black.opacity(0.72) : .brown.opacity(0.68)

        return LinearGradient(
            colors: [baseColor.opacity(item.kind == .personalGoals ? 0.9 : 0.78), endColor],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private func stoneWidth(for index: Int) -> CGFloat {
        let baseWidth = 30 + CGFloat(item.weight) * 4
        return baseWidth * item.kind.sizeMultiplier * (item.kind == .socialPressure ? socialScale(for: index) : 1)
    }

    private func stoneHeight(for index: Int) -> CGFloat {
        let baseHeight = 21 + CGFloat(item.weight) * 2
        return baseHeight * item.kind.sizeMultiplier * (item.kind == .socialPressure ? socialScale(for: index) : 1)
    }

    private func socialScale(for index: Int) -> CGFloat {
        [0.82, 0.72, 0.66, 0.58][index % 4]
    }

    private func offset(for index: Int) -> CGSize {
        guard item.kind == .socialPressure else {
            return .zero
        }

        let offsets = [
            CGSize(width: -12, height: 6),
            CGSize(width: 9, height: 5),
            CGSize(width: -1, height: -7),
            CGSize(width: 16, height: -6)
        ]
        return offsets[index % offsets.count]
    }

    private func rotation(for index: Int) -> Double {
        guard item.kind == .socialPressure else {
            switch item.kind {
            case .exams:
                return -5
            case .familyExpectations:
                return 3
            case .lackOfSleep:
                return -9
            case .personalGoals:
                return 4
            case .financialPressure:
                return -2
            default:
                return 0
            }
        }

        return [-12, 9, 3, -5][index % 4]
    }
}
