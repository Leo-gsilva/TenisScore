//
//  ExternalWinnerCard.swift
//  TenisScore
//
//  Created by Leonardo Gonçalves da Silva on 17/12/26.
//
import SwiftUI

/// Card component displaying the winner of a completed game or set on the external display.
///
/// Shows the winning team's name and players styled in their team color, and conditionally
/// displays a court side-switch reminder when ``MatchViewModel/shouldSwitchSides`` is `true`.
struct ExternalWinnerCard: View {
    /// The view model providing team names, player lists, and side-switch rules.
    let viewModel: MatchViewModel

    /// The completed stage result identifying the winning side.
    let result: StageResult

    /// The proportional layout unit derived from the external screen dimensions. Defaults to `60`.
    var unit: CGFloat = 60

    var body: some View {
        let outerPadding = unit * 0.36
        let outerRadius = unit * 0.56
        let innerRadius = unit * 0.32

        VStack(spacing: 0) {
            HStack(spacing: unit * 0.4) {
                VStack(alignment: .leading, spacing: unit * 0.14) {
                    Text("Vitória de \(viewModel.teamName(for: result.winner))")
                        .font(.system(size: unit * 0.56, weight: .bold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)

                    Text(viewModel.playersText(for: result.winner))
                        .font(.system(size: unit * 0.34, weight: .regular))
                        .foregroundStyle(.white.opacity(0.95))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }

                Spacer(minLength: unit * 0.2)

                Image(systemName: "tennisball.fill")
                    .font(.system(size: unit * 1.15))
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, unit * 0.52)
            .padding(.vertical, unit * 0.44)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: innerRadius, style: .continuous)
                    .fill(result.winner.color)
            )

            if viewModel.shouldSwitchSides {
                Text("Troquem o lado da quadra")
                    .font(.system(size: unit * 0.32, weight: .medium))
                    .foregroundStyle(Color("TextWhiteBg"))
                    .multilineTextAlignment(.center)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.top, unit * 0.32)
                    .padding(.bottom, unit * 0.08)
            }
        }
        .padding(outerPadding)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: outerRadius, style: .continuous)
                .fill(Color("cardBgColor").opacity(0.85))
        )
    }
}

#Preview(traits: .landscapeLeft) {
    let match = Match(
        teamA: ["Vini", "Igor"],
        teamB: ["Duque", "Paulo"],
        rules: MatchRules(bestOf: .three, usesTieBreak: false, firstServer: .a),
        teamAName: "Time 1",
        teamBName: "Time 2"
    )
    let viewModel = MatchViewModel(match: match)
    let _ = (0..<4).forEach { _ in viewModel.addPoint(.a) }

    GeometryReader { proxy in
        let unit = min(proxy.size.width / 16, proxy.size.height / 9)

        ZStack {

            ExternalWinnerCard(
                viewModel: viewModel,
                result: StageResult(stage: .game(number: 1), winner: .a),
                unit: unit
            )
            .padding(.horizontal, proxy.size.width * 0.14)
        }
    }
}
