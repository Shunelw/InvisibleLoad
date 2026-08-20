//
//  StressItem.swift
//  InvisibleLoad
//
//  Created by Shune Lai Wai on 13/8/2569 BE.
//

import SwiftUI

enum ResponsibilityKind: String {
    case exams
    case familyExpectations
    case lackOfSleep
    case socialPressure
    case personalGoals
    case financialPressure
    case general

    var stoneCount: Int {
        switch self {
        case .socialPressure:
            return 4
        default:
            return 1
        }
    }

    var sizeMultiplier: CGFloat {
        switch self {
        case .familyExpectations:
            return 1.28
        case .socialPressure:
            return 0.58
        case .personalGoals:
            return 0.88
        case .financialPressure:
            return 0.96
        default:
            return 1
        }
    }

    var densityMultiplier: CGFloat {
        switch self {
        case .exams:
            return 1.22
        case .financialPressure:
            return 1.35
        case .lackOfSleep:
            return 0.82
        case .personalGoals:
            return 0.72
        default:
            return 1
        }
    }

    var stressModifier: Int {
        switch self {
        case .exams, .financialPressure:
            return 1
        case .personalGoals:
            return -1
        default:
            return 0
        }
    }

    var color: Color {
        switch self {
        case .exams:
            return .gray
        case .familyExpectations:
            return .indigo
        case .lackOfSleep:
            return .purple
        case .socialPressure:
            return .pink
        case .personalGoals:
            return .green
        case .financialPressure:
            return .brown
        case .general:
            return .orange
        }
    }

    var breakDownActions: [String] {
        switch self {
        case .exams:
            return ["Review notes", "Practice questions", "Take a short break"]
        case .familyExpectations:
            return ["Name one expectation", "Choose one next step", "Ask for clarity"]
        case .lackOfSleep:
            return ["Set a bedtime", "Put phone away", "Rest for ten minutes"]
        case .socialPressure:
            return ["Mute one thread", "Text one safe friend", "Step away briefly"]
        case .personalGoals:
            return ["Pick one goal", "Make a first step", "Notice progress"]
        case .financialPressure:
            return ["List one cost", "Check one deadline", "Ask about options"]
        case .general:
            return ["Name the task", "Choose one step", "Take a short break"]
        }
    }
}

struct StressItem: Identifiable {
    let id = UUID()
    let name: String
    let icon: String
    let weight: Int
    let kind: ResponsibilityKind
    let isBrokenDown: Bool

    init(
        name: String,
        icon: String,
        weight: Int,
        kind: ResponsibilityKind = .general,
        isBrokenDown: Bool = false
    ) {
        self.name = name
        self.icon = icon
        self.weight = weight
        self.kind = kind
        self.isBrokenDown = isBrokenDown
    }

    var loadImpact: Int {
        let wholeImpact = max(weight + kind.stressModifier, 1)
        return isBrokenDown ? max(wholeImpact - 2, 1) : wholeImpact
    }

    var visibleStoneCount: Int {
        isBrokenDown ? max(kind.stoneCount, 3) : kind.stoneCount
    }

    var sizeMultiplier: CGFloat {
        isBrokenDown ? kind.sizeMultiplier * 0.54 : kind.sizeMultiplier
    }

    var densityMultiplier: CGFloat {
        isBrokenDown ? max(kind.densityMultiplier - 0.28, 0.65) : kind.densityMultiplier
    }

    var breakDownActions: [String] {
        kind.breakDownActions
    }

    func brokenDown() -> StressItem {
        StressItem(
            name: name,
            icon: icon,
            weight: weight,
            kind: kind,
            isBrokenDown: true
        )
    }
}
