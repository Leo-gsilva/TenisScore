//
//  TeamCard.swift
//  TenisScore
//
//  Created by Igor Carrasco on 07/12/26.
//

import SwiftUI
import UniformTypeIdentifiers

nonisolated struct PlayerDragItem: Codable, Transferable{
    let side: Side
    let index: Int
    
    static var transferRepresentation: some TransferRepresentation {
        CodableRepresentation(contentType: .playerSlot)
    }
}

extension UTType {
    static let playerSlot = UTType(exportedAs: "brito.vinicius.raposa.tennis.player-slot")
}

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

    private func move(_ item: PlayerDragItem?, toTeam target: Side, index targetIndex: Int) -> Bool {
        guard let item else { return false }
        // Soltou no mesmo lugar de onde saiu
        guard !(item.side == target && item.index == targetIndex) else { return false }

        let source = name(item.side, item.index)
        let destination = name(target, targetIndex)

        setName(destination, item.side, item.index)
        setName(source, target, targetIndex)
        return true
    }

    private func name(_ side: Side, _ index: Int) -> String {
        side == .a ? draft.teamA[index] : draft.teamB[index]
    }

    private func setName(_ value: String, _ side: Side, _ index: Int) {
        if side == .a {
            draft.teamA[index] = value
        } else {
            draft.teamB[index] = value
        }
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
    let onMove: (PlayerDragItem?, Side, Int) -> Bool

    var body: some View {
        VStack(spacing: 0) {
            ForEach(0..<min(count, players.count), id: \.self) { index in
                VStack {
                    if index > 0 { Divider() }
                    PlayerRow(
                        name: $players[index],
                        placeholder: "Jogador \(index + 1) (opcional)",
                        teamTitle: title, color: color, icon: icon, side: side, index: index
                    )
                }
                .transition(.opacity)
                .dropDestination(for: PlayerDragItem.self) { items, _ in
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
    let side: Side
    let index: Int

    private let maxNameLength = 20
    var body: some View {
        HStack {
            TextField(name, text: $name, prompt: Text(placeholder).foregroundStyle(.secondary))
                .textInputAutocapitalization(.words)
                .lineLimit(1)
                .onChange(of: name) { _, newValue in
                    if newValue.count > maxNameLength {
                        name = String(newValue.prefix(maxNameLength))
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
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
                .draggable(PlayerDragItem(side: side, index: index)){
                    Text(name.isEmpty ? placeholder : name)
                        .padding(8)
                        .background(.white, in: .capsule)
                }
                
        }
        .padding(.vertical, 14)
    }

    
}
