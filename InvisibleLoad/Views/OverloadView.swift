//
//  OverloadView.swift
//  InvisibleLoad
//
//  Created by Shune Lai Wai on 19/8/2569 BE.
//

import SwiftUI

struct OverloadView: View {

    let model: LoadModel
    let onReset: () -> Void

    @State private var showSorting = false

    var body: some View {

        if showSorting {
            SortAndDecideView(
                model: model,
                onReset: onReset
            )
        } else {
            VStack(spacing: 24) {

                Text("Overloaded")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("The backpack is full.")
                    .foregroundStyle(.secondary)

                BackpackView(itemCount: max(model.selectedItems.count, 6))
                    .frame(width: 220, height: 190)
                    .scaleEffect(1.12)
                    .symbolEffect(.bounce, value: model.selectedItems.count)
                    .padding(.vertical, 12)

                VStack(spacing: 8) {
                    Text("Stress Level: High")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundStyle(.red)

                    Text("\(model.selectedItems.count) responsibilities carried")
                        .foregroundStyle(.secondary)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(model.selectedItems) { item in
                            HStack(spacing: 6) {
                                Image(systemName: item.icon)
                                Text(item.name)
                            }
                            .font(.caption)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background(.thinMaterial)
                            .clipShape(Capsule())
                        }
                    }
                    .padding(.horizontal, 4)
                }
                .frame(minHeight: 44)

                Button("Sort and Decide") {
                    withAnimation(.easeInOut(duration: 0.28)) {
                        showSorting = true
                    }
                }
                .buttonStyle(.borderedProminent)

                Spacer()
            }
            .padding()
            .transition(.opacity.combined(with: .scale(scale: 0.98)))
        }
    }
}
