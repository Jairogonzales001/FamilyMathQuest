//
//  GameEngine.swift
//  FamilyMathQuest
//
//  Created by Jairo Gonzales on 8/18/25.
//

import Foundation

final class GameEngine: ObservableObject {
    @Published var score: Int = 0
    @Published var round: Int = 1
    @Published var question: Question
    @Published var isRoundOver: Bool = false
    
    var currentPlayer: FamilyMember
    let allMembers: [FamilyMember]
    
    private var rng = SystemRandomNumberGenerator()
    
    init(player: FamilyMember, all: [FamilyMember]) {
        self.currentPlayer = player
        self.allMembers = all
        self.question = Question(
            prompt: "",
            imageName: nil,
            choices: [],
            correctIndex: 0,
            visualCount: nil,
            twoGroup: nil,
            operatorText: nil
        )
        self.question = generateQuestion()
    }
    
    func nextRound() {
        isRoundOver = false
        round += 1
        question = generateQuestion()
    }
    
    @discardableResult
    func checkAnswer(_ index: Int) -> Bool {
        let correct = (index == question.correctIndex)
        if correct { score += 1 }
        isRoundOver = true
        return correct
    }
    // MARK: - Question generation
    
    func generateQuestion() -> Question {
        let type = QuestionType.allCases.randomElement(using: &rng) ?? .counting
        switch type {
            
        case .counting:
            // Count 1–10 stars
            let n = Int.random(in: 1...10, using: &rng)
            let prompt = "Count the stars for \(currentPlayer.name). How many are there?"
            let distractors = uniqueDistractors(correct: n)
            let choices = (distractors + [n]).shuffled()
            let correctIndex = choices.firstIndex(of: n) ?? 0
            return Question(
                prompt: prompt,
                imageName: "star.fill",
                choices: choices,
                correctIndex: correctIndex,
                visualCount: n,
                twoGroup: nil,
                operatorText: nil
            )
            
        case .addition:
            // a + b ≤ 10, show two groups of apples
            let a = Int.random(in: 0...5, using: &rng)
            let b = Int.random(in: 0...(10 - a), using: &rng)
            let sum = a + b
            let prompt = "\(currentPlayer.name) has \(a) apples and gets \(b) more. How many now?"
            let distractors = uniqueDistractors(correct: sum)
            let choices = (distractors + [sum]).shuffled()
            let correctIndex = choices.firstIndex(of: sum) ?? 0
            let visual = TwoGroupVisual(
                symbolName: "applelogo",     // use "apple.logo" on iOS 17+
                leftCount: a,
                rightCount: b,
                leftLabel: "\(a)",
                rightLabel: "\(b)"
            )
            return Question(
                prompt: prompt,
                imageName: nil,
                choices: choices,
                correctIndex: correctIndex,
                visualCount: nil,
                twoGroup: visual,
                operatorText: "+"
            )
            
        case .compare:
            // Compare two numbers, show two groups with names
            var x = Int.random(in: 0...9, using: &rng)
            var y = Int.random(in: 0...9, using: &rng)
            if y == x { y = (y + 1) % 10 }
            let bigger = max(x, y)
            let other = allMembers.first(where: { $0.id != currentPlayer.id }) ?? currentPlayer
            let prompt = "Who has more cookies? \(currentPlayer.name): \(x) or \(other.name): \(y)?"
            let distractors = uniqueDistractors(correct: bigger)
            let choices = (distractors + [bigger]).shuffled()
            let correctIndex = choices.firstIndex(of: bigger) ?? 0
            let visual = TwoGroupVisual(
                symbolName: "circle.fill",   // cookie dot
                leftCount: x,
                rightCount: y,
                leftLabel: currentPlayer.name,
                rightLabel: other.name
            )
            return Question(
                prompt: prompt,
                imageName: nil,
                choices: choices,
                correctIndex: correctIndex,
                visualCount: nil,
                twoGroup: visual,
                operatorText: "vs"
            )
        }
    }
    
    private func uniqueDistractors(correct: Int) -> [Int] {
        var set = Set<Int>()
        while set.count < 2 {
            let d = Int.random(in: 0...10, using: &rng)
            if d != correct { set.insert(d) }
        }
        return Array(set)
    }
}
