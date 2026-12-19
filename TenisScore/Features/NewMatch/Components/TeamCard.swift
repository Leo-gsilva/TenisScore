//
//  TeamCard.swift
//  TenisScore
//
//  Created by Igor Carrasco on 07/12/26.
//

import SwiftUI

/// A view with all the team form components
struct TeamFields: View {
    @Binding var draft: NewMatchDraft

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Jogadores")
                Spacer()
            }
            .foregroundStyle(.titleBtnText)

            TeamCard(
                title: "Time A",
                color: .team1,
                icon: "tennisball.fill",
                players: $draft.teamA,
                count: draft.format.playersPerTeam,
                side: .a,
                onMove: move
            )

            Image(systemName: "xmark")
                .foregroundStyle(.white.opacity(0.7))

            TeamCard(
                title: "Time B",
                color: .team2,
                icon: "tennisball.fill",
                players: $draft.teamB,
                count: draft.format.playersPerTeam,
                side: .b,
                onMove: move
            )
        }
        .padding()
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(.white, lineWidth: 1)
        )
        .animation(.snappy(duration: 0.25), value: draft.format)
    }

    private func move(_ dragged: String?, toTeam targetTeam: Side, index targetIndex: Int) -> Bool {
        guard let dragged else { return false }

        if let sourceIndex = draft.teamA.firstIndex(of: dragged) {
            if targetTeam == .a {
                guard sourceIndex != targetIndex else { return false }
                draft.teamA.swapAt(sourceIndex, targetIndex)
            } else {
                let temp = draft.teamB[targetIndex]
                draft.teamB[targetIndex] = draft.teamA[sourceIndex]
                draft.teamA[sourceIndex] = temp
            }
            return true
        }

        if let sourceIndex = draft.teamB.firstIndex(of: dragged) {
            if targetTeam == .b {
                guard sourceIndex != targetIndex else { return false }
                draft.teamB.swapAt(sourceIndex, targetIndex)
            } else {
                let temp = draft.teamA[targetIndex]
                draft.teamA[targetIndex] = draft.teamB[sourceIndex]
                draft.teamB[sourceIndex] = temp
            }
            return true
        }

        return false
    }
}

/// A card with one editable row per player of a team.
struct TeamCard: View {
    let title: String
    let color: Color
    let icon: String
    @Binding var players: [String]
    let count: Int
    let side: Side
    let onMove: (String?, Side, Int) -> Bool

    var body: some View {
        VStack(spacing: 0) {
            ForEach(0..<min(count, players.count), id: \.self) { index in
                VStack {
                    if index > 0 { Divider() }
                    PlayerRow(
                        name: $players[index],
                        placeholder: "Jogador \(index + 1) (opcional)",
                        teamTitle: title, color: color, icon: icon
                    )
                }
                .transition(.opacity)
                .dropDestination(for: String.self) { items, _ in
                    onMove(items.first, side, index)
                }
            }
        }
        .clipped()
        .padding(.horizontal)
        .glassEffect(.regular, in: .rect(cornerRadius: 24))
    }
}

/// A text field for a player's name, with a capsule showing the team.
struct PlayerRow: View {
    @Binding var name: String
    let placeholder: String
    let teamTitle: String
    let color: Color
    let icon: String

    var body: some View {
        HStack {
            TextField(name, text: $name, prompt: Text(placeholder).foregroundStyle(.secondary))
                .textInputAutocapitalization(.words)
                .lineLimit(1)
                .onChange(of: name) { _, new in
                    if new.count > 20 {
                        name = String(new.prefix(20))
                    }
                }
            Spacer()
            HStack {
                Text(teamTitle)
                Image(systemName: icon)
            }
            .font(.callout)
            .foregroundStyle(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(.white.opacity(0.7), in: .capsule)
            Image(systemName: "line.3.horizontal")
                
        }
        .draggable(name)
        .padding(.vertical, 14)
    }

    
}
