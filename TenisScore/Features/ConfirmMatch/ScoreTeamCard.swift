//
//  ScoreTeamCard.swift
//  TenisScore
//
//  Created by Vinicius de Brito on 26/11/26.
//
import SwiftUI

/// Component for the squares of team cards with team color and the name of players.
struct ScoreTeamCard: View {
 
    private let side: Side
    private let match: Match

    init(match: Match, side: Side) {
        self.match = match
        self.side = side
    }
    
    var matchSide: [String] {
        side == .a ? match.teamA : match.teamB
    }

    var body: some View {

        ZStack {
            RoundedRectangle(cornerRadius: 30)
                .fill(side.color)
                .glassEffect(
                    .regular.tint(side.color),
                    in: .rect(cornerRadius: 30)
                )
            VStack(spacing: 12) {
                Text(match.teamName(for: side))
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                Text(matchSide.joined(separator: " · "))
                    .foregroundStyle(.white)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                    .multilineTextAlignment(.center)
            }
            .padding()
        }
    }
}
