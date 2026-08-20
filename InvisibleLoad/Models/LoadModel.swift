//
//  LoadModel.swift
//  InvisibleLoad
//
//  Created by Shune Lai Wai on 13/8/2569 BE.
//

import Observation
import SwiftUI

enum LoadCategory: String, CaseIterable, Identifiable {
    case doNow = "Do Now"
    case planForLater = "Plan for Later"
    case askForSupport = "Ask for Support"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .doNow:
            return "checkmark.circle.fill"
        case .planForLater:
            return "calendar.circle.fill"
        case .askForSupport:
            return "person.2.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .doNow:
            return .green
        case .planForLater:
            return .blue
        case .askForSupport:
            return .purple
        }
    }
}

@Observable
class LoadModel {
    var selectedItems: [StressItem] = []
    var categoryAssignments: [UUID: LoadCategory] = [:]

    var totalWeight: Int {
        selectedItems.reduce(0) {
            $0 + $1.weight
        }
    }

    var manageableWeight: Int {
        unsortedItems.reduce(0) {
            $0 + $1.weight
        }
    }

    var stressLevel: String {
        stressLevel(for: totalWeight)
    }

    var manageableStressLevel: String {
        stressLevel(for: manageableWeight)
    }

    var unsortedItems: [StressItem] {
        selectedItems.filter { categoryAssignments[$0.id] == nil }
    }

    var sortedItemCount: Int {
        selectedItems.count - unsortedItems.count
    }

    func items(in category: LoadCategory) -> [StressItem] {
        selectedItems.filter { categoryAssignments[$0.id] == category }
    }

    func addItem(_ item: StressItem) {
        selectedItems.append(
            StressItem(
                name: item.name,
                icon: item.icon,
                weight: item.weight
            )
        )
    }

    func removeItem() {
        guard let removedItem = selectedItems.popLast() else { return }
        categoryAssignments[removedItem.id] = nil
    }

    func assign(_ item: StressItem, to category: LoadCategory) {
        categoryAssignments[item.id] = category
    }

    private func stressLevel(for weight: Int) -> String {
        switch weight {
        case 0...3:
            return "Low"
        case 4...7:
            return "Medium"
        default:
            return "High"
        }
    }
}
