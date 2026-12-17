//
//  ExternalEndStageView.swift
//  TenisScore
//
//  Created by Leonardo Gonçalves da Silva on 17/12/26.
//

import ConfettiSwiftUI
import SwiftUI

struct ExternalEndStageView: View {
    let match: Match
    let result: StageResult

    @State private var trigger: Int = 0

    private static let serveLabelColor = Color(red: 0.24, green: 0.38, blue: 0.21)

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
                AppBackgroundImg(Image(.appBackgroundImg))

                VStack(spacing: unit * 0.36) {
                    ExternalWinnerCard(
                        match: match,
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
        .onAppear {
            trigger += 1
        }
    }

    @ViewBuilder
    private func nextStageCapsule(unit: CGFloat) -> some View {
        let servingPlayers = match.whoServes == .a ? match.teamA : match.teamB
        let serverDetail = servingPlayers.first.map { " - \($0)" } ?? ""

        HStack(spacing: unit * 0.28) {
            if result.stage == .match {
                Text("Partida encerrada:")
                    .font(.system(size: unit * 0.28, weight: .semibold))
                    .foregroundStyle(Self.serveLabelColor)

                HStack(spacing: unit * 0.12) {
                    Text("\(match.teamName(for: result.winner)) venceu")
                    Image(systemName: "tennisball.fill")
                }
                .font(.system(size: unit * 0.28, weight: .bold))
                .foregroundStyle(.white)
                .padding(.horizontal, unit * 0.28)
                .padding(.vertical, unit * 0.12)
                .background(Capsule().fill(result.winner.color))
            } else {
                Text("Saque do próximo Game:")
                    .font(.system(size: unit * 0.28, weight: .semibold))
                    .foregroundStyle(Self.serveLabelColor)

                HStack(spacing: unit * 0.12) {
                    Text("\(match.teamName(for: match.whoServes))\(serverDetail)")
                    Image(systemName: "figure.tennis")
                }
                .font(.system(size: unit * 0.28, weight: .bold))
                .foregroundStyle(.white)
                .padding(.horizontal, unit * 0.28)
                .padding(.vertical, unit * 0.12)
                .background(Capsule().fill(match.whoServes.color))
            }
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
        match: match,
        result: StageResult(stage: .game(number: 1), winner: .a)
    )
}
