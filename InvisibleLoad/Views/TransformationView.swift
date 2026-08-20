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

    @State private var showLighterLoad = false
    @State private var showReflection = false

    var body: some View {

        if showReflection {
            ReflectionView(model: model, onReset: onReset)
        } else {
            VStack(spacing: 26) {

                Text("The Load Changes")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)

                Text("Sorting what you carry makes the weight easier to manage.")
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                ZStack {
                    BackpackView(itemCount: showLighterLoad ? model.unsortedItems.count : max(model.selectedItems.count, 6))
                        .frame(width: showLighterLoad ? 150 : 220, height: showLighterLoad ? 135 : 190)
                        .scaleEffect(showLighterLoad ? 0.86 : 1.12)
                        .opacity(showLighterLoad ? 0.92 : 1)
                        .animation(.spring(response: 0.7, dampingFraction: 0.68), value: showLighterLoad)
                }
                .frame(height: 220)

                VStack(spacing: 10) {
                    Text("Stress Level")
                        .font(.headline)
                        .foregroundStyle(.secondary)

                    Text(showLighterLoad ? model.manageableStressLevel : "High")
                        .font(.system(size: 42, weight: .bold))
                        .foregroundStyle(showLighterLoad ? .green : .red)
                        .contentTransition(.numericText())

                    Text("\(showLighterLoad ? model.manageableWeight : model.totalWeight) load weight remaining")
                        .foregroundStyle(.secondary)
                        .contentTransition(.numericText())
                }
                .animation(.easeInOut(duration: 0.35), value: showLighterLoad)

                Button("Continue") {
                    withAnimation(.easeInOut(duration: 0.28)) {
                        showReflection = true
                    }
                }
                .buttonStyle(.borderedProminent)
                .opacity(showLighterLoad ? 1 : 0)
                .disabled(!showLighterLoad)

                Spacer()
            }
            .padding()
            .onAppear {
                withAnimation(.spring(response: 0.7, dampingFraction: 0.68).delay(0.35)) {
                    showLighterLoad = true
                }
            }
            .transition(.opacity.combined(with: .scale(scale: 0.98)))
        }
    }
}
