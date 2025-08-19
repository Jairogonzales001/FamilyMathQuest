//
//  PlayerSelectView.swift
//  FamilyMathQuest
//
//  Created by Jairo Gonzales on 8/18/25.
//

import SwiftUI

struct PlayerSelectView: View {
    let family: [FamilyMember]
    let onSelect: (FamilyMember) -> Void
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Text("Who is playing?")
                    .font(.largeTitle.bold())
                    .padding(.top, 32)
                Text("Tap your picture to start")
                    .font(.title3)
                    .foregroundStyle(.secondary)
                
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 140), spacing: 20)]) {
                    ForEach(family) { member in
                        Button(action: { onSelect(member); Haptics.light() }) {
                            VStack(spacing: 12) {
                                AvatarView(imageName: member.imageName)
                                    .frame(width: 120, height: 120)
                                Text(member.name)
                                    .font(.title3)
                                    .foregroundStyle(.primary)
                            }
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(.thinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 24))
                            .shadow(radius: 2)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Family Math Quest")
        }
    }
}

struct AvatarView: View {
    var imageName: String
    var body: some View {
        ZStack {
            if UIImage(named: imageName) != nil {
                Image(imageName)
                    .resizable()
                    .scaledToFill()
                    .clipShape(Circle())
                    .overlay(Circle().stroke(.white, lineWidth: 4))
            } else {
                Image(systemName: imageName)
                    .resizable()
                    .scaledToFit()
                    .padding(24)
                    .background(Circle().fill(Color.blue.opacity(0.2)))
            }
        }
    }
}
