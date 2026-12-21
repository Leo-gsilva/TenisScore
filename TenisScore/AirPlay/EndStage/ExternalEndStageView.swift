//
//  ExternalEndStageView.swift
//  TenisScore
//
//  Created by Leonardo Gonçalves da Silva on 17/12/26.
//

import ConfettiSwiftUI
import SwiftUI

/// Celebration screen presented on the external AirPlay display when a game or set ends.
///
/// Combines ``ExternalWinnerCard`` with a confetti animation triggered on appearance and a capsule
/// indicator showing which team serves in the next game.
struct ExternalEndStageView: View {
    @Environment(ThemeStore.self) private var themeStore

    /// The view model providing team details, serving state, and side-switch status.
    let viewModel: MatchViewModel

    /// The outcome of the completed game or set, including the winning side.
    let result: StageResult

    @State private var trigger: Int = 0

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let isLandscape = size.width >= size.height
            let unit = min(
                size.width / (isLandscape ? 16 : 9),
                size.height / (isLandscape ? 9 : 16)
            )
            let horizontalPadding = isLandscape ? size.width * 0.08 : unit * 0.45

            ZStack {

                VStack(spacing: unit * 0.36) {
                    ExternalWinnerCard(
                        viewModel: viewModel,
                        result: result,
                        unit: unit
                    )

                    nextStageCapsule(unit: unit)
                }
                .padding(.horizontal, horizontalPadding)
                .padding(.vertical, unit * 0.4)
                .frame(width: size.width, height: size.height)
            }
            .confettiCannon(
                trigger: $trigger,
                num: 500,
                confettiSize: max(10, unit * 0.16),
                rainHeight: size.height,
                radius: max(size.width, size.height) * 0.45
            )
        }
        .ignoresSafeArea()
        .courtThemeBackground()
        .onAppear {
            trigger += 1
        }
    }

    /// Builds the pill indicator displaying which team serves in the next game.
    @ViewBuilder
    private func nextStageCapsule(unit: CGFloat) -> some View {
        HStack(spacing: unit * 0.28) {
            Text("Saque do próximo Game:")
                .font(.system(size: unit * 0.28, weight: .semibold))
                .foregroundStyle(.text)

            HStack(spacing: unit * 0.12) {
                Text(viewModel.serverDisplayText(separator: " - "))
                Image(systemName: "figure.tennis")
            }
            .font(.system(size: unit * 0.28, weight: .bold))
            .foregroundStyle(.white)
            .padding(.horizontal, unit * 0.28)
            .padding(.vertical, unit * 0.12)
            .background(Capsule().fill(viewModel.servingSide.color))
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .padding(.leading, unit * 0.32)
        .padding(.trailing, unit * 0.16)
        .padding(.vertical, unit * 0.14)
        .background(
            Capsule()
                .fill(Color("cardBgColor").opacity(0.95))
        )
    }
}

#Preview(traits: .landscapeLeft) {
    let match = Match(
        teamA: ["Vini", "Igor"],
        teamB: ["Paulo", "Duque"],
        rules: MatchRules(bestOf: .three, usesTieBreak: false, firstServer: .a),
        teamAName: "Time 1",
        teamBName: "Time 2"
    )
        
    let viewModel = MatchViewModel(match: match)
    let _ = (0..<4).forEach { _ in viewModel.addPoint(.a) }

    ExternalEndStageView(
        viewModel: viewModel,
        result: StageResult(stage: .game(number: 1), winner: .a)
    )
}
