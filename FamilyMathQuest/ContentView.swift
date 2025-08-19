//
//  ContentView.swift
//  FamilyMathQuest
//
//  Created by Jairo Gonzales on 8/18/25.
//

import SwiftUI

struct ContentView: View {
    @AppStorage("selectedPlayerName") private var selectedPlayerName: String = ""
    
    // Edit your players here
    private var family: [FamilyMember] = [
        .init(name: "Mom",   imageName: "MomPhoto"),
        .init(name: "Dad",   imageName: "DadPhoto"),
        .init(name: "Franco", imageName: "FrancoPhoto"),
        .init(name: "Lucas",  imageName: "LucasPhoto")
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Global background for both picker and game
                MathBackgroundView()  // (has .ignoresSafeArea inside)
                
                Group {
                    if let selected = family.first(where: { $0.name == selectedPlayerName }) {
                        // Gameplay
                        GameView(player: selected, all: family) {
                            selectedPlayerName = ""
                        }
                        .navigationBarBackButtonHidden(true)
                    } else {
                        // Player picker
                        PlayerSelectView(family: family) { chosen in
                            selectedPlayerName = chosen.name
                        }
                        .navigationTitle("Family Math Quest")
                    }
                }
            }
            // Make nav bar glassy so the background shows
            .toolbarBackground(.clear, for: .navigationBar)
            .toolbarBackgroundVisibility(.visible, for: .navigationBar)
        }
    }
}
