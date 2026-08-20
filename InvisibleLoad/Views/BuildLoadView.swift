//
//  BuildLoadView.swift
//  InvisibleLoad
//
//  Created by Shune Lai Wai on 19/8/2569 BE.
//

import SwiftUI

struct BuildLoadView: View {

    @State private var model = LoadModel()
    @State private var backpackFrame: CGRect = .zero
    @State private var showOverload = false

    private let stressItems = [
        StressItem(
            name: "Exams",
            icon: "book.fill",
            weight: 3
        ),
        StressItem(
            name: "Work",
            icon: "briefcase.fill",
            weight: 3
        ),
        StressItem(
            name: "Family",
            icon: "person.2.fill",
            weight: 2
        ),
        StressItem(
            name: "Sleep",
            icon: "moon.fill",
            weight: 2
        ),
        StressItem(
            name: "Money",
            icon: "dollarsign.circle.fill",
            weight: 3
        ),
        StressItem(
            name: "Notifications",
            icon: "bell.fill",
            weight: 1
        )
    ]

    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {

        if showOverload {
            OverloadView(
                model: model,
                onReset: resetExperience
            )
        } else {
            VStack(spacing: 20) {

                Text("Build Your Load")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("What are you carrying today?")
                    .foregroundStyle(.secondary)

                BackpackView(itemCount: model.selectedItems.count)
                    .frame(width: 180, height: 160)
                    .scaleEffect(model.selectedItems.isEmpty ? 1 : 1.04)
                    .background(
                        GeometryReader { proxy in
                            Color.clear
                                .onAppear {
                                    backpackFrame = proxy.frame(in: .global)
                                }
                                .onChange(of: proxy.frame(in: .global)) { _, newFrame in
                                    backpackFrame = newFrame
                                }
                        }
                    )
                    .animation(.spring(response: 0.35, dampingFraction: 0.7), value: model.selectedItems.count)

                VStack(spacing: 6) {
                    Text("Stress Level: \(model.stressLevel)")
                        .font(.headline)

                    Text("\(model.selectedItems.count) items carried")
                        .foregroundStyle(.secondary)
                }
                .contentTransition(.numericText())
                .animation(.easeInOut(duration: 0.2), value: model.selectedItems.count)

                LazyVGrid(
                    columns: columns,
                    spacing: 12
                ) {

                    ForEach(stressItems) { item in

                        StressItemView(
                            item: item,
                            dropTargetFrame: backpackFrame
                        ) {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                                model.addItem(item)
                            }
                        }
                    }
                }

                HStack(spacing: 12) {
                    Button("Remove Last Item") {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                            model.removeItem()
                        }
                    }
                    .buttonStyle(.bordered)
                    .disabled(model.selectedItems.isEmpty)

                    Button("Feel the Load") {
                        withAnimation(.easeInOut(duration: 0.28)) {
                            showOverload = true
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(model.selectedItems.isEmpty)
                }

                Spacer()
            }
            .padding()
            .transition(.opacity.combined(with: .move(edge: .trailing)))
        }
    }

    private func resetExperience() {
        model = LoadModel()
        backpackFrame = .zero
        showOverload = false
    }
}
