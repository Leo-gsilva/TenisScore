//
//  WinnerView.swift
//  TenisScore
//
//  Created by Paulo Eduardo Barbosa da Silva on 26/11/26.
//

import SwiftUI

/// Component to style the card of winners that shows up when an stage ends.
struct WinnerCardView: View {
    let match: Match
    let result: StageResult
    
    private let paddingDefaultValueForThisView: CGFloat = 18

    var typeText: String {
        switch result.stage {
        case .match:
            return "Fim da Partida"
        case .game(let number):
            return "Fim do \(number)º Game"
        case .set(let number):
            return "Fim do \(number)º Set"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 8) {
                Text(typeText)
                    .font(.subheadline)
                    .foregroundStyle(.text)
                HStack {
                    Text("Vitória de \(match.teamName(for: result.winner))")
                        .bold()
                        .font(.title2)
                        .foregroundStyle(.text)
                    
                    Image(systemName: "tennisball.fill")
                        .foregroundStyle(result.winner == .a ? .team1 : .team2)
                }
                Text(result.winner == .a ? "\(match.teamA.joined(separator: " • "))" : "\(match.teamB.joined(separator: " • "))")
                    .foregroundStyle(.text)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                    .multilineTextAlignment(.center)
                
                if match.score.gamesPlayed % 2 == 1 {
                    Text("Troquem o lado da quadra")
                        .foregroundStyle(.text)
                }
            }
            .padding(.top)
            .padding(.horizontal)

            FooterSectionCard(match: match, result: result, viewPadding: paddingDefaultValueForThisView)

        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassEffect(.regular, in: .rect(cornerRadius: 30))
    }
    
    private struct FooterSectionCard: View {
        private let cardCornerRadius: CGFloat = 28
        
        let match: Match
        let result: StageResult
        let viewPadding: CGFloat

        var body: some View {
            HStack {
                if match.isCancelled {
                    Text("Cancelada")
                    Spacer()
                } else if let winner = match.winner {
                    Text("Encerrada")
                    Spacer()
                    Text("\(match.teamName(for: winner)) venceu")
                    Image(systemName: "tennisball.fill")
                } else {
                    if result.stage != .match {
                        HStack(spacing: 1) {
                            Text("Saque do próximo game:")
                                .font(.headline)
                                .bold()
                            Spacer()
                            Text("\(match.teamName(for: match.whoServes))")
                                .font(.headline)
                                .bold()
                            Image(systemName: "figure.tennis")
                                .foregroundStyle(match.whoServes == .a ? .team1 : .team2)
                        }
                    }
                }
            }
            .font(.subheadline)
            .fontWeight(.semibold)
            .foregroundStyle(.textColorCard)
            .padding(.horizontal, viewPadding)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .background(.white)
            .clipShape(UnevenRoundedRectangle(
                topLeadingRadius: 0,
                bottomLeadingRadius: cardCornerRadius,
                bottomTrailingRadius: cardCornerRadius,
                topTrailingRadius: 0,
                style: .continuous
                )
            )
        }
    }
}



#Preview {
    WinnerCardView(match: Match(teamA: ["Marco", "Polo"], teamB: ["Jose", "Maria"], rules: MatchRules(bestOf: .three, usesTieBreak: false, firstServer: .a)), result: StageResult(stage: .set(number: 2), winner: .a))
        .background(.black)
}
