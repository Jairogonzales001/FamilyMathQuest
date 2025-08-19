//
//  Backgrounds.swift
//  FamilyMathQuest
//
//  Created by Jairo Gonzales on 8/18/25.
//

import SwiftUI

private struct SymbolSprite: Identifiable {
    let id = UUID()
    let name: String
    let x: CGFloat   // 0...1 (relative)
    let y: CGFloat   // 0...1 (relative)
    let size: CGFloat
    let rotation: Double
}

struct MathBackgroundView: View {
    private let sprites: [SymbolSprite]
    
    init(count: Int = 28) {
        let symbols = [
            "plus.circle.fill", "minus.circle.fill",
            "multiply.circle.fill", "divide.circle.fill",
            "0.circle.fill","1.circle.fill","2.circle.fill","3.circle.fill",
            "4.circle.fill","5.circle.fill","6.circle.fill","7.circle.fill",
            "8.circle.fill","9.circle.fill"
        ]
        var g = SystemRandomNumberGenerator()
        self.sprites = (0..<count).map { _ in
            SymbolSprite(
                name: symbols.randomElement(using: &g)!,
                x: .random(in: 0.05...0.95, using: &g),
                y: .random(in: 0.05...0.95, using: &g),
                size: CGFloat.random(in: 22...56, using: &g),
                rotation: Double.random(in: -18...18, using: &g)
            )
        }
    }
    
    var body: some View {
        ZStack {
            // Soft kid-friendly gradient
            LinearGradient(
                colors: [Color(red:0.93, green:0.97, blue:1.0),
                         Color(red:0.86, green:0.93, blue:1.0)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Light doodles
            GeometryReader { geo in
                ForEach(sprites) { s in
                    Image(systemName: s.name)
                        .font(.system(size: s.size, weight: .regular))
                        .rotationEffect(.degrees(s.rotation))
                        .foregroundStyle(.blue.opacity(0.10))
                        .position(x: s.x * geo.size.width, y: s.y * geo.size.height)
                }
            }
            .allowsHitTesting(false)
        }
    }
}
