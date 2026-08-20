//
//  TransformationView.swift
//  InvisibleLoad
//
//  Created by Shune Lai Wai on 19/8/2569 BE.
//

import SwiftUI

struct TransformationView: View {

    let model: LoadModel
    let onReset: () -> Void

    @State private var isRebalanced = false
    @State private var showReflection = false

    private var doNowItems: [StressItem] {
        model.items(in: .doNow)
    }

    private var plannedItems: [StressItem] {
        model.items(in: .planForLater)
    }

    private var supportItems: [StressItem] {
        model.items(in: .askForSupport)
    }

    private var activeWeight: Int {
        max(doNowItems.reduce(0) { $0 + $1.loadImpact }, doNowItems.isEmpty ? 0 : 1)
    }

    var body: some View {

        if showReflection {
            ReflectionView(model: model, onReset: onReset)
        } else {
            ScrollView {
                VStack(spacing: 24) {

                    VStack(spacing: 8) {
                        Text("The Transformation")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)

                        Text(isRebalanced ? "The responsibilities are still here. They are being carried differently." : "You have named the load. Now choose how to carry it.")
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .animation(.easeInOut(duration: 0.25), value: isRebalanced)
                    }

                    TransformationScene(
                        allItems: model.selectedItems,
                        doNowItems: doNowItems,
                        plannedItems: plannedItems,
                        supportItems: supportItems,
                        activeWeight: activeWeight,
                        totalWeight: model.totalWeight,
                        isRebalanced: isRebalanced
                    )
                    .frame(height: 310)
                    .accessibilityElement(children: .contain)

                    LoadChangeSummary(
                        totalCount: model.selectedItems.count,
                        activeCount: doNowItems.count,
                        plannedCount: plannedItems.count,
                        supportCount: supportItems.count,
                        isRebalanced: isRebalanced
                    )

                    if isRebalanced {
                        Text("Carrying less does not always mean having less. Sometimes it means having a place, a plan, and support.")
                            .font(.headline)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.primary)
                            .padding(.horizontal, 6)
                            .transition(.opacity.combined(with: .move(edge: .bottom)))
                            .accessibilityLabel("Final message. Carrying less does not always mean having less. Sometimes it means having a place, a plan, and support.")
                    }

                    HStack(spacing: 12) {
                        Button {
                            withAnimation(.spring(response: 0.72, dampingFraction: 0.78)) {
                                isRebalanced = true
                            }
                        } label: {
                            Label("Rebalance the Backpack", systemImage: "arrow.triangle.2.circlepath")
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(isRebalanced)
                        .accessibilityLabel("Rebalance the backpack")
                        .accessibilityHint("Organizes responsibilities into what to carry now, what can wait, and what can be shared.")

                        Button("Continue") {
                            withAnimation(.easeInOut(duration: 0.28)) {
                                showReflection = true
                            }
                        }
                        .buttonStyle(.bordered)
                        .disabled(!isRebalanced)
                        .opacity(isRebalanced ? 1 : 0.45)
                        .accessibilityHint(isRebalanced ? "Moves to the closing reflection." : "Rebalance the backpack first.")
                    }

                    Spacer(minLength: 12)
                }
                .padding()
            }
            .background(sceneBackground.ignoresSafeArea())
            .animation(.easeInOut(duration: 0.3), value: isRebalanced)
            .transition(.opacity.combined(with: .scale(scale: 0.98)))
        }
    }

    private var sceneBackground: LinearGradient {
        LinearGradient(
            colors: isRebalanced
            ? [.cyan.opacity(0.12), .green.opacity(0.08), .clear]
            : [.orange.opacity(0.12), .red.opacity(0.08), .clear],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}

private struct TransformationScene: View {

    let allItems: [StressItem]
    let doNowItems: [StressItem]
    let plannedItems: [StressItem]
    let supportItems: [StressItem]
    let activeWeight: Int
    let totalWeight: Int
    let isRebalanced: Bool

    var body: some View {
        ZStack {
            calmField

            BackpackView(
                itemCount: isRebalanced ? doNowItems.count : max(allItems.count, 6),
                totalWeight: isRebalanced ? activeWeight : max(totalWeight, 12),
                items: isRebalanced ? doNowItems : allItems
            )
            .frame(width: isRebalanced ? 150 : 220, height: isRebalanced ? 140 : 198)
            .scaleEffect(isRebalanced ? 0.92 : 1.1)
            .rotationEffect(.degrees(isRebalanced ? 0 : -4), anchor: .bottom)
            .offset(y: isRebalanced ? 6 : 24)
            .accessibilityLabel(isRebalanced ? "Balanced backpack carrying responsibilities for now." : "Overwhelmed backpack carrying the full load.")

            if isRebalanced {
                organizedLoad
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
            } else {
                scatteredLoad
                    .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var calmField: some View {
        RoundedRectangle(cornerRadius: 22)
            .fill(.thinMaterial)
            .overlay {
                RoundedRectangle(cornerRadius: 22)
                    .stroke(isRebalanced ? .green.opacity(0.22) : .red.opacity(0.16), lineWidth: 1)
            }
            .shadow(color: .black.opacity(isRebalanced ? 0.05 : 0.12), radius: isRebalanced ? 8 : 16, y: isRebalanced ? 4 : 10)
    }

    private var scatteredLoad: some View {
        ZStack {
            ForEach(Array(allItems.prefix(8).enumerated()), id: \.element.id) { index, item in
                ResponsibilityToken(item: item, isCompact: false)
                    .rotationEffect(.degrees(scatteredRotation(for: index)))
                    .offset(scatteredOffset(for: index))
                    .accessibilityHidden(true)
            }
        }
        .accessibilityLabel("Responsibilities are crowded around the backpack before rebalancing.")
    }

    private var organizedLoad: some View {
        VStack {
            HStack(alignment: .top, spacing: 8) {
                CategoryShelf(category: .planForLater, items: plannedItems)
                CategoryShelf(category: .askForSupport, items: supportItems)
            }

            Spacer()

            CategoryShelf(category: .doNow, items: doNowItems, isCentered: true)
        }
        .padding(14)
        .accessibilityLabel("Responsibilities are organized. \(doNowItems.count) to carry now, \(plannedItems.count) planned for later, and \(supportItems.count) shared with support.")
    }

    private func scatteredOffset(for index: Int) -> CGSize {
        let offsets = [
            CGSize(width: -118, height: -82),
            CGSize(width: 112, height: -74),
            CGSize(width: -132, height: 38),
            CGSize(width: 126, height: 36),
            CGSize(width: -72, height: 102),
            CGSize(width: 82, height: 104),
            CGSize(width: -16, height: -116),
            CGSize(width: 18, height: 126)
        ]

        return offsets[index % offsets.count]
    }

    private func scatteredRotation(for index: Int) -> Double {
        [-10, 8, 13, -14, 7, -8, 11, -6][index % 8]
    }
}

private struct CategoryShelf: View {

    let category: LoadCategory
    let items: [StressItem]
    var isCentered = false

    var body: some View {
        VStack(alignment: isCentered ? .center : .leading, spacing: 8) {
            Label(category.rawValue, systemImage: category.icon)
                .font(.caption.weight(.semibold))
                .foregroundStyle(category.color)
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            if items.isEmpty {
                Text("Nothing here")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .frame(minHeight: 26)
            } else {
                FlowLayout(spacing: 6) {
                    ForEach(items.prefix(4)) { item in
                        ResponsibilityToken(item: item, isCompact: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: isCentered ? .center : .leading)
            }
        }
        .frame(maxWidth: isCentered ? 260 : .infinity, minHeight: isCentered ? 64 : 78)
        .padding(10)
        .background(category.color.opacity(0.1), in: RoundedRectangle(cornerRadius: 14))
        .overlay {
            RoundedRectangle(cornerRadius: 14)
                .stroke(category.color.opacity(0.24), lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(category.rawValue), \(items.count) responsibilities")
    }
}

private struct ResponsibilityToken: View {

    let item: StressItem
    let isCompact: Bool

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: item.isSupported ? "person.2.fill" : item.icon)
                .font(.system(size: isCompact ? 10 : 12, weight: .semibold))

            Text(item.name)
                .font(isCompact ? .caption2 : .caption)
                .fontWeight(.medium)
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        }
        .foregroundStyle(item.kind.color)
        .padding(.horizontal, isCompact ? 7 : 9)
        .padding(.vertical, isCompact ? 5 : 7)
        .background(.regularMaterial, in: Capsule())
        .overlay {
            Capsule()
                .stroke(item.kind.color.opacity(item.isSupported ? 0.34 : 0.18), lineWidth: 1)
        }
        .shadow(color: .black.opacity(isCompact ? 0.04 : 0.1), radius: isCompact ? 2 : 5, y: isCompact ? 1 : 3)
        .accessibilityLabel("\(item.name)\(item.isBrokenDown ? ", broken into smaller steps" : "")\(item.isSupported ? ", shared with support" : "")")
    }
}

private struct LoadChangeSummary: View {

    let totalCount: Int
    let activeCount: Int
    let plannedCount: Int
    let supportCount: Int
    let isRebalanced: Bool

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 12) {
                SummaryValue(title: "Still Here", value: totalCount, color: .primary)
                SummaryValue(title: "Carry Now", value: isRebalanced ? activeCount : totalCount, color: isRebalanced ? .green : .red)
            }

            if isRebalanced {
                HStack(spacing: 12) {
                    SummaryValue(title: "Can Wait", value: plannedCount, color: .blue)
                    SummaryValue(title: "Shared", value: supportCount, color: .purple)
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(isRebalanced ? "\(totalCount) responsibilities still exist. \(activeCount) are carried now, \(plannedCount) can wait, and \(supportCount) are shared." : "\(totalCount) responsibilities are still crowded into one load.")
    }
}

private struct SummaryValue: View {

    let title: String
    let value: Int
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text("\(value)")
                .font(.title2.monospacedDigit().weight(.bold))
                .foregroundStyle(color)
                .contentTransition(.numericText())

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity, minHeight: 58)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
    }
}
