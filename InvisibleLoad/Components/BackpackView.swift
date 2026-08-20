//
//  BackpackView.swift
//  InvisibleLoad
//
//  Created by Shune Lai Wai on 19/8/2569 BE.
//

import SwiftUI

struct BackpackView: View {

    let itemCount: Int
    let totalWeight: Int
    let items: [StressItem]

    @State private var isWobbling = false

    init(
        itemCount: Int,
        totalWeight: Int? = nil,
        items: [StressItem] = []
    ) {
        self.itemCount = itemCount
        self.totalWeight = totalWeight ?? itemCount
        self.items = items
    }

    private var stage: LoadStage {
        LoadStage(weight: totalWeight)
    }

    private var fullness: CGFloat {
        min(CGFloat(totalWeight) / 12, 1)
    }

    private var hasSleepLoad: Bool {
        items.contains { $0.kind == .lackOfSleep }
    }

    private var displayedStones: [BackpackStone] {
        if items.isEmpty {
            return (0..<min(itemCount, 10)).map { index in
                BackpackStone(
                    id: "fallback-\(index)",
                    icon: "circle.fill",
                    weight: 1,
                    kind: .general,
                    xRatio: BackpackStone.layout[index % BackpackStone.layout.count].xRatio,
                    yRatio: BackpackStone.layout[index % BackpackStone.layout.count].yRatio,
                    rotation: BackpackStone.layout[index % BackpackStone.layout.count].rotation
                )
            }
        }

        var stones: [BackpackStone] = []

        for item in items {
            for splitIndex in 0..<item.kind.stoneCount {
                let layout = BackpackStone.layout[stones.count % BackpackStone.layout.count]
                stones.append(
                    BackpackStone(
                        id: "\(item.id.uuidString)-\(splitIndex)",
                        icon: splitIndex == 0 ? item.icon : "circle.fill",
                        weight: item.loadImpact,
                        kind: item.kind,
                        xRatio: layout.xRatio,
                        yRatio: layout.yRatio,
                        rotation: layout.rotation + Double(splitIndex * 7)
                    )
                )
            }
        }

        return Array(stones.prefix(12))
    }

    var body: some View {
        GeometryReader { proxy in
            let baseWidth = min(proxy.size.width, proxy.size.height * 0.95)
            let width = baseWidth * (0.58 + fullness * 0.3)
            let height = min(proxy.size.height * (0.7 + fullness * 0.18), proxy.size.height * 0.92)
            let strapStretch = fullness * 14
            let overloadTilt = stage == .overloaded ? 2.6 : 0
            let sleepTilt = hasSleepLoad && itemCount > 1 ? 1.1 : 0
            let instability = isWobbling ? -(overloadTilt + sleepTilt) : overloadTilt + sleepTilt

            ZStack {
                backpackStraps(width: width, height: height, stretch: strapStretch)
                    .offset(y: -height * 0.01)

                backpackBody(width: width, height: height)

                stoneLayer(width: width, height: height)
                    .mask(
                        RoundedRectangle(cornerRadius: height * 0.18)
                            .frame(width: width * 0.78, height: height * 0.66)
                            .offset(y: height * 0.04)
                    )

                frontPocket(width: width, height: height)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .rotationEffect(.degrees(instability), anchor: .bottom)
            .offset(y: stage == .heavy || stage == .overloaded ? fullness * 8 : 0)
            .animation(.spring(response: 0.45, dampingFraction: 0.7), value: totalWeight)
            .onAppear {
                updateWobble()
            }
            .onChange(of: totalWeight) { _, _ in
                updateWobble()
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Backpack carrying \(itemCount) responsibilities")
    }

    private func backpackStraps(width: CGFloat, height: CGFloat, stretch: CGFloat) -> some View {
        ZStack {
            StrapShape(side: .left, stretch: stretch)
                .stroke(.blue.opacity(0.52), style: StrokeStyle(lineWidth: max(width * 0.075, 6), lineCap: .round))
                .frame(width: width * 0.92, height: height * 0.92)

            StrapShape(side: .right, stretch: stretch)
                .stroke(.blue.opacity(0.52), style: StrokeStyle(lineWidth: max(width * 0.075, 6), lineCap: .round))
                .frame(width: width * 0.92, height: height * 0.92)
        }
    }

    private func backpackBody(width: CGFloat, height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: height * (0.22 - fullness * 0.06))
            .fill(bodyGradient)
            .frame(width: width, height: height)
            .overlay(alignment: .top) {
                RoundedRectangle(cornerRadius: height * 0.09)
                    .fill(.white.opacity(0.18))
                    .frame(width: width * 0.5, height: height * 0.12)
                    .padding(.top, height * 0.08)
            }
            .overlay {
                if hasSleepLoad {
                    RoundedRectangle(cornerRadius: height * (0.22 - fullness * 0.06))
                        .fill(.purple.opacity(0.08))
                }
            }
            .overlay {
                RoundedRectangle(cornerRadius: height * (0.22 - fullness * 0.06))
                    .stroke(borderColor, lineWidth: max(width * 0.025, 2))
            }
            .shadow(color: .black.opacity(0.12 + fullness * 0.18), radius: 8 + fullness * 10, y: 5 + fullness * 9)
    }

    private func stoneLayer(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            ForEach(Array(displayedStones.enumerated()), id: \.element.id) { index, stone in
                StoneView(stone: stone)
                    .frame(width: stoneSize(for: stone), height: stoneSize(for: stone) * stoneHeightRatio(for: stone))
                    .position(
                        x: width * stone.xRatio + fatigueShift(for: index),
                        y: height * stone.yRatio + densityDrop(for: stone)
                    )
                    .rotationEffect(.degrees(stone.rotation))
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .frame(width: width, height: height)
    }

    private func frontPocket(width: CGFloat, height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: height * 0.1)
            .fill(.blue.opacity(0.22 + fullness * 0.18))
            .frame(width: width * (0.52 + fullness * 0.08), height: height * (0.22 + fullness * 0.08))
            .overlay {
                RoundedRectangle(cornerRadius: height * 0.1)
                    .stroke(.white.opacity(0.18), lineWidth: 1.5)
            }
            .offset(y: height * (0.2 + fullness * 0.03))
    }

    private var bodyGradient: LinearGradient {
        LinearGradient(
            colors: [
                .blue.opacity(0.92),
                stage == .overloaded ? .indigo.opacity(0.96) : .cyan.opacity(0.78),
                stage == .heavy || stage == .overloaded ? .blue.opacity(0.98) : .blue.opacity(0.78)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var borderColor: Color {
        switch stage {
        case .empty, .light:
            return .blue.opacity(0.35)
        case .medium:
            return .yellow.opacity(0.55)
        case .heavy:
            return .orange.opacity(0.7)
        case .overloaded:
            return .red.opacity(0.75)
        }
    }

    private func stoneSize(for stone: BackpackStone) -> CGFloat {
        (16 + CGFloat(min(stone.weight, 5)) * 4 + fullness * 3) * stone.kind.sizeMultiplier
    }

    private func stoneHeightRatio(for stone: BackpackStone) -> CGFloat {
        stone.kind == .financialPressure ? 0.66 : 0.78
    }

    private func densityDrop(for stone: BackpackStone) -> CGFloat {
        CGFloat(stone.kind.densityMultiplier - 1) * 8
    }

    private func fatigueShift(for index: Int) -> CGFloat {
        guard hasSleepLoad && itemCount > 1 else { return 0 }
        return (isWobbling ? 1 : -1) * CGFloat(index.isMultiple(of: 2) ? 2 : -2)
    }

    private func updateWobble() {
        guard stage == .overloaded || (hasSleepLoad && itemCount > 1) else {
            isWobbling = false
            return
        }

        let duration = stage == .overloaded ? 0.14 : 0.32
        withAnimation(.easeInOut(duration: duration).repeatForever(autoreverses: true)) {
            isWobbling = true
        }
    }
}

private struct BackpackStone: Identifiable {
    let id: String
    let icon: String
    let weight: Int
    let kind: ResponsibilityKind
    let xRatio: CGFloat
    let yRatio: CGFloat
    let rotation: Double

    static let layout: [(xRatio: CGFloat, yRatio: CGFloat, rotation: Double)] = [
        (0.42, 0.7, -8),
        (0.58, 0.69, 7),
        (0.5, 0.58, 2),
        (0.36, 0.56, 11),
        (0.64, 0.55, -10),
        (0.48, 0.46, -3),
        (0.57, 0.43, 9),
        (0.39, 0.42, -12),
        (0.5, 0.33, 6),
        (0.61, 0.32, -7),
        (0.33, 0.31, 12),
        (0.69, 0.42, -4)
    ]
}

private struct StoneView: View {
    let stone: BackpackStone

    var body: some View {
        ZStack {
            Capsule()
                .fill(stoneColor)
                .overlay {
                    Capsule()
                        .stroke(.white.opacity(stone.kind == .financialPressure ? 0.1 : 0.22), lineWidth: 1)
                }

            Image(systemName: stone.icon)
                .font(.system(size: iconSize, weight: .semibold))
                .foregroundStyle(.white.opacity(stone.kind == .personalGoals ? 0.94 : 0.8))
        }
        .shadow(
            color: .black.opacity(0.08 + Double(stone.kind.densityMultiplier) * 0.07),
            radius: stone.kind == .personalGoals ? 1.5 : 2.5 + stone.kind.densityMultiplier,
            y: stone.kind == .financialPressure ? 4 : 1.5 + stone.kind.densityMultiplier
        )
    }

    private var iconSize: CGFloat {
        stone.kind == .socialPressure ? 7 : 9 + CGFloat(stone.weight) * 1.2
    }

    private var stoneColor: LinearGradient {
        let endColor: Color = stone.kind == .financialPressure ? .black.opacity(0.72) : .brown.opacity(0.72)

        return LinearGradient(
            colors: [stone.kind.color.opacity(stone.kind == .personalGoals ? 0.92 : 0.78), endColor],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

private struct StrapShape: Shape {
    enum Side {
        case left
        case right
    }

    let side: Side
    let stretch: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let isLeft = side == .left
        let topX = rect.midX + (isLeft ? -rect.width * 0.2 : rect.width * 0.2)
        let bottomX = rect.midX + (isLeft ? -rect.width * 0.38 : rect.width * 0.38)
        let controlX = rect.midX + (isLeft ? -rect.width * 0.54 : rect.width * 0.54)

        path.move(to: CGPoint(x: topX, y: rect.minY + rect.height * 0.18))
        path.addQuadCurve(
            to: CGPoint(x: bottomX, y: rect.maxY - rect.height * 0.1 + stretch),
            control: CGPoint(x: controlX, y: rect.midY + stretch * 0.5)
        )

        return path
    }
}
