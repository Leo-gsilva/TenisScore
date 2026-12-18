//
//  ScoreTeamCard.swift
//  TenisScore
//
//  Created by Vinicius de Brito on 26/11/26.
//
import SwiftUI

/// Component for the team color square with team name and score.
struct MatchScoreComponent: View {
    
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

        VStack {
            Text(match.teamName(for: side))
                .font(.title2.weight(.semibold))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity)

            Text(
                side == .a ? match.score.setA : match.score.setB,
                format: .number
            )
            .font(.system(size: 66, weight: .bold))

            Text(matchSide.joined(separator: " · "))
                .lineLimit(2)
                .frame(maxWidth: .infinity)
            Spacer()
        }
        .foregroundStyle(.white)
        .padding()
        .background {
            RoundedRectangle(cornerRadius: 30)
                .fill(side.color)
                .glassEffect(
                    .regular.tint(side.color),
                    in: .rect(cornerRadius: 30)
                )
        }
    }
}
