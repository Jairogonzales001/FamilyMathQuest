//
//  GameView.swift
//  FamilyMathQuest
//
//  Created by Jairo Gonzales on 8/18/25.
//

// GameView.swift
import SwiftUI
import UIKit

struct GameView: View {
    @StateObject private var engine: GameEngine
    let onExit: () -> Void
    
    init(player: FamilyMember, all: [FamilyMember], onExit: @escaping () -> Void) {
        _engine = StateObject(wrappedValue: GameEngine(player: player, all: all))
        self.onExit = onExit
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                header
                prompt
                choices
                footer
            }
            .padding()
            // Speak the prompt for the current question on first load and every time it changes.
            .task(id: engine.question.id) {
                Speaker.shared.speak(engine.question.prompt, interrupt: true)
            }
            .navigationTitle("Round \(engine.round)")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Switch Player", action: onExit)
                }
            }
        }
    }

    
    // MARK: - Sections
    
    private var header: some View {
        HStack {
            AvatarView(imageName: engine.currentPlayer.imageName)
                .frame(width: 56, height: 56)
            VStack(alignment: .leading) {
                Text(engine.currentPlayer.name)
                    .font(.title2.bold())
                Text("Score: \(engine.score)")
                    .font(.headline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
    }
    
    private var prompt: some View {
        VStack(spacing: 12) {
            // Two-group visuals (addition / compare)
            if let two = engine.question.twoGroup {
                TwoGroupSymbolsView(
                    visual: two,
                    operatorText: engine.question.operatorText
                )
                .padding(.bottom, 4)
                
                // Counting visuals
            } else if let count = engine.question.visualCount,
                      let symbol = engine.question.imageName {
                RepeatingSymbolsView(symbolOrAssetName: symbol, count: count)
                    .frame(height: 120)
                    .padding(.bottom, 4)
                
                // Fallback single image
            } else if let img = engine.question.imageName {
                ImageOrSymbol(name: img)
                    .frame(height: 120)
                    .padding(.bottom, 4)
            }
            
            Text(engine.question.prompt)
                .font(.title2.bold())
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.6)
            // (Removed .onAppear speech here; .task above handles speaking on every new question.)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.thickMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }
    
    private var choices: some View {
        VStack(spacing: 12) {
            ForEach(engine.question.choices.indices, id: \.self) { i in
                let value = engine.question.choices[i]
                Button(action: { answerTapped(i) }) {
                    Text("\(value)")
                        .font(.system(size: 32, weight: .bold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(Color.accentColor.opacity(0.15))
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                }
                .disabled(engine.isRoundOver)
            }
        }
        .padding(.horizontal, 4)
        }

    private var footer: some View {
        HStack {
            if engine.isRoundOver {
                Button {
                    Haptics.light()
                    engine.nextRound()
                } label: {
                    Label("Next", systemImage: "arrow.right.circle.fill")
                        .font(.title3.bold())
                }
                .buttonStyle(.borderedProminent)
            }
            Spacer()
            Button {
                Haptics.light()
                engine.score = 0
                engine.round = 1
                engine.nextRound()
            } label: {
                Label("Restart", systemImage: "gobackward")
            }
        }
        .padding(.top, 8)
    }
    
    private func answerTapped(_ index: Int) {
        let correct = engine.checkAnswer(index)
        if correct {
            Haptics.success()
            Speaker.shared.speak("Great job! That is correct!", interrupt: true)
        } else {
            Haptics.error()
            let correctValue = engine.question.choices[engine.question.correctIndex]
            Speaker.shared.speak("Nice try. The correct answer is \(correctValue).", interrupt: true)
        }
    }
}

// MARK: - Helpers

struct ImageOrSymbol: View {
    let name: String
    var body: some View {
        Group {
            if UIImage(named: name) != nil {
                Image(name)
                    .resizable()
                    .scaledToFit()
            } else {
                Image(systemName: name)
                    .resizable()
                    .scaledToFit()
                    .padding(24)
            }
        }
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

struct RepeatingSymbolsView: View {
    let symbolOrAssetName: String
    let count: Int
    
    private let columns = [GridItem(.adaptive(minimum: 44), spacing: 12)]
    
    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(0..<count, id: \.self) { _ in
                if UIImage(named: symbolOrAssetName) != nil {
                    Image(symbolOrAssetName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 44, height: 44)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                } else {
                    Image(systemName: symbolOrAssetName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 44, height: 44)
                        .padding(6)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct TwoGroupSymbolsView: View {
    let visual: TwoGroupVisual
    let operatorText: String?
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            groupColumn(count: visual.leftCount, label: visual.leftLabel)
            if let op = operatorText {
                Text(op)
                    .font(.system(size: 28, weight: .bold))
                    .frame(minWidth: 28)
            }
            groupColumn(count: visual.rightCount, label: visual.rightLabel)
        }
    }
    
    // Shrinks cell size as counts increase so nothing gets clipped
    @ViewBuilder
    private func groupColumn(count: Int, label: String?) -> some View {
        let maxCount = max(visual.leftCount, visual.rightCount)
        let cell: CGFloat =
        maxCount >= 10 ? 26 :
        maxCount >= 9  ? 28 :
        maxCount >= 7  ? 32 : 36
        let spacing: CGFloat = (maxCount >= 9) ? 6 : (maxCount >= 7 ? 7 : 8)
        let columns = [GridItem(.adaptive(minimum: cell, maximum: cell), spacing: spacing)]
        
        VStack(spacing: 6) {
            LazyVGrid(columns: columns, spacing: spacing) {
                ForEach(0..<count, id: \.self) { _ in
                    symbol(name: visual.symbolName, size: cell)
                }
            }
            if let label {
                Text(label)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(8)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    @ViewBuilder
    private func symbol(name: String, size: CGFloat) -> some View {
        if UIImage(named: name) != nil {
            Image(name)
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: 6))
        } else {
            Image(systemName: name)
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
                .padding(size * 0.1)
        }
    }
}
