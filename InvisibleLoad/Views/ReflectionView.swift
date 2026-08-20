//
//  ReflectionView.swift
//  InvisibleLoad
//
//  Created by Shune Lai Wai on 19/8/2569 BE.
//

import SwiftUI

struct ReflectionView: View {

    let model: LoadModel
    let onReset: () -> Void

    var body: some View {

        VStack(spacing: 26) {
            Spacer()

            Image(systemName: "sparkles")
                .font(.system(size: 72))
                .foregroundStyle(.yellow)
                .symbolEffect(.pulse)

            Text("You do not have to carry everything at once.")
                .font(.title)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)

            Text("You sorted \(model.sortedItemCount) responsibilities. Some can be handled now, some can wait, and some can be shared.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            VStack(spacing: 10) {
                ForEach(LoadCategory.allCases) { category in
                    HStack {
                        Label(category.rawValue, systemImage: category.icon)
                            .foregroundStyle(category.color)

                        Spacer()

                        Text("\(model.items(in: category).count)")
                            .font(.headline.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding()
            .background(.thinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 15))

            Button("Keep Moving Forward") {
                withAnimation(.easeInOut(duration: 0.28)) {
                    onReset()
                }
            }
            .buttonStyle(.borderedProminent)

            Spacer()
        }
        .padding()
    }
}
