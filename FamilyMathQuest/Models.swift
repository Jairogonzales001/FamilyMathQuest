//
//  Models.swift
//  FamilyMathQuest
//
//  Created by Jairo Gonzales on 8/18/25.
//

import Foundation

struct FamilyMember: Identifiable, Hashable {
    let id = UUID()
    var name: String
    var imageName: String   // asset or SF Symbol name
}

struct TwoGroupVisual {
    let symbolName: String      // image or SF Symbol to repeat
    let leftCount: Int
    let rightCount: Int
    let leftLabel: String?      // shown under the left group
    let rightLabel: String?     // shown under the right group
}

struct Question: Identifiable {
    let id = UUID()
    let prompt: String
    let imageName: String?
    let choices: [Int]
    let correctIndex: Int
    let visualCount: Int?        // for COUNTING
    let twoGroup: TwoGroupVisual?// for ADDITION/COMPARE
    let operatorText: String?    // e.g. "+", "vs"
}

enum QuestionType: CaseIterable {
    case counting, addition, compare
}
