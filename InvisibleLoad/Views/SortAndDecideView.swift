//
//  SortAndDecideView.swift
//  InvisibleLoad
//
//  Created by Shune Lai Wai on 19/8/2569 BE.
//

import SwiftUI

struct SortAndDecideView: View {

    let model: LoadModel

    @State private var categoryFrames: [LoadCategory: CGRect] = [:]

    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {

        ScrollView {
            VStack(spacing: 22) {

                VStack(spacing: 8) {
                    Text("Sort and Decide")
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Text("Drag each responsibility where it belongs.")
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 18) {
                    BackpackView(itemCount: model.unsortedItems.count)
                        .frame(width: 110, height: 100)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Manageable Stress: \(model.manageableStressLevel)")
                            .font(.headline)

                        Text("\(model.manageableWeight) load weight remaining")
                            .foregroundStyle(.secondary)

                        ProgressView(
                            value: Double(model.sortedItemCount),
                            total: Double(max(model.selectedItems.count, 1))
                        )
                    }
                }
                .padding()
                .background(.thinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 15))
                .contentTransition(.numericText())
                .animation(.easeInOut(duration: 0.2), value: model.sortedItemCount)

                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(model.unsortedItems) { item in
                        SortableResponsibilityView(
                            item: item,
                            categoryFrames: categoryFrames
                        ) { category in
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.76)) {
                                model.assign(item, to: category)
                            }
                        }
                    }
                }
                .frame(minHeight: model.unsortedItems.isEmpty ? 36 : nil)
                .overlay {
                    if model.unsortedItems.isEmpty {
                        Text("Everything has a place.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }

                VStack(spacing: 12) {
                    ForEach(LoadCategory.allCases) { category in
                        CategoryDropZone(
                            category: category,
                            items: model.items(in: category)
                        ) { frame in
                            categoryFrames[category] = frame
                        }
                    }
                }
            }
            .padding()
        }
    }
}

private struct SortableResponsibilityView: View {

    let item: StressItem
    let categoryFrames: [LoadCategory: CGRect]
    let onCategoryDrop: (LoadCategory) -> Void

    @State private var offset: CGSize = .zero
    @State private var isDragging = false

    var body: some View {

        VStack(spacing: 8) {
            Image(systemName: item.icon)
                .font(.title2)

            Text(item.name)
                .font(.caption)
                .fontWeight(.medium)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity, minHeight: 76)
        .padding(10)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(.primary.opacity(0.08), lineWidth: 1)
        )
        .shadow(color: .black.opacity(isDragging ? 0.18 : 0.05), radius: isDragging ? 12 : 4, y: isDragging ? 8 : 2)
        .scaleEffect(isDragging ? 1.08 : 1)
        .offset(offset)
        .zIndex(isDragging ? 10 : 0)
        .animation(.spring(response: 0.3, dampingFraction: 0.78), value: isDragging)
        .gesture(
            DragGesture(coordinateSpace: .global)
                .onChanged { value in
                    isDragging = true
                    offset = value.translation
                }
                .onEnded { value in
                    if let category = categoryFrames.first(where: { $0.value.contains(value.location) })?.key {
                        onCategoryDrop(category)
                    }

                    withAnimation(.spring(response: 0.35, dampingFraction: 0.72)) {
                        offset = .zero
                        isDragging = false
                    }
                }
        )
        .accessibilityLabel("Drag \(item.name) into a decision category")
    }
}

private struct CategoryDropZone: View {

    let category: LoadCategory
    let items: [StressItem]
    let onFrameChange: (CGRect) -> Void

    var body: some View {

        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label(category.rawValue, systemImage: category.icon)
                    .font(.headline)
                    .foregroundStyle(category.color)

                Spacer()

                Text("\(items.count)")
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(.secondary)
            }

            if items.isEmpty {
                Text("Drop responsibilities here")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, minHeight: 42, alignment: .leading)
            } else {
                FlowLayout(spacing: 8) {
                    ForEach(items) { item in
                        HStack(spacing: 6) {
                            Image(systemName: item.icon)
                            Text(item.name)
                        }
                        .font(.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(category.color.opacity(0.15))
                        .clipShape(Capsule())
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding()
        .background(category.color.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 15))
        .overlay(
            RoundedRectangle(cornerRadius: 15)
                .stroke(category.color.opacity(0.25), lineWidth: 1)
        )
        .background(
            GeometryReader { proxy in
                Color.clear
                    .onAppear {
                        onFrameChange(proxy.frame(in: .global))
                    }
                    .onChange(of: proxy.frame(in: .global)) { _, newFrame in
                        onFrameChange(newFrame)
                    }
            }
        )
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: items.count)
    }
}

private struct FlowLayout: Layout {

    let spacing: CGFloat

    func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout Void
    ) -> CGSize {
        let rows = rows(
            for: subviews,
            proposalWidth: proposal.width ?? 0
        )

        return CGSize(
            width: proposal.width ?? 0,
            height: rows.last.map { $0.maxY } ?? 0
        )
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout Void
    ) {
        let rows = rows(
            for: subviews,
            proposalWidth: bounds.width
        )

        for row in rows {
            for item in row.items {
                subviews[item.index].place(
                    at: CGPoint(
                        x: bounds.minX + item.x,
                        y: bounds.minY + row.y
                    ),
                    proposal: ProposedViewSize(item.size)
                )
            }
        }
    }

    private func rows(
        for subviews: Subviews,
        proposalWidth: CGFloat
    ) -> [FlowRow] {
        let availableWidth = max(proposalWidth, 1)
        var rows: [FlowRow] = []
        var currentItems: [FlowItem] = []
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var currentHeight: CGFloat = 0

        for index in subviews.indices {
            let size = subviews[index].sizeThatFits(.unspecified)
            let itemWidth = min(size.width, availableWidth)
            let needsNewRow = currentX > 0 && currentX + itemWidth > availableWidth

            if needsNewRow {
                rows.append(
                    FlowRow(
                        y: currentY,
                        maxY: currentY + currentHeight,
                        items: currentItems
                    )
                )
                currentY += currentHeight + spacing
                currentItems = []
                currentX = 0
                currentHeight = 0
            }

            currentItems.append(
                FlowItem(
                    index: index,
                    x: currentX,
                    size: CGSize(width: itemWidth, height: size.height)
                )
            )
            currentX += itemWidth + spacing
            currentHeight = max(currentHeight, size.height)
        }

        if !currentItems.isEmpty {
            rows.append(
                FlowRow(
                    y: currentY,
                    maxY: currentY + currentHeight,
                    items: currentItems
                )
            )
        }

        return rows
    }

    private struct FlowRow {
        let y: CGFloat
        let maxY: CGFloat
        let items: [FlowItem]
    }

    private struct FlowItem {
        let index: Int
        let x: CGFloat
        let size: CGSize
    }
}
