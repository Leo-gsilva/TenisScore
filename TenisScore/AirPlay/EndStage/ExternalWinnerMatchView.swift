//
//  ExternalWinnerMatchView.swift
//  TenisScore
//
//  Created by Leonardo Gonçalves da Silva on 18/12/26.
//

import ConfettiSwiftUI
import SwiftUI

/// Final summary screen presented on the external AirPlay display once a match concludes.
///
/// Displays a trophy winner banner alongside the final set-by-set scoreboard and total match
/// duration, triggering a confetti animation on appearance. Automatically switches to a compact
/// layout when more than three sets were played, and adapts between horizontal (landscape) and
/// vertical (portrait) orientations.
struct ExternalWinnerMatchView: View {
    @Environment(ThemeStore.self) private var themeStore

    /// The view model supplying the final winner, completed set scores, player names, and match duration.
    let viewModel: MatchViewModel

    /// The final match stage result used as a fallback winner source when needed.
    let result: StageResult

    @State private var trigger: Int = 0

    var body: some View {
        let winner = viewModel.winner ?? result.winner
        let sets = viewModel.completedSets
        let isCompact = sets.count > 3

        GeometryReader { proxy in
            let size = proxy.size
            let isLandscape = size.width >= size.height
            let unit = min(
                size.width / (isLandscape ? 16 : 9),
                size.height / (isLandscape ? 9 : 16)
            )
            let teamInfoWidth = unit * (isCompact ? 2.05 : 2.40)
            let rowPadding = unit * (isCompact ? 0.26 : 0.32)
            let columnSpacing = unit * (isCompact ? 0.18 : 0.22)
            let scoreSpacing = unit * (isCompact ? 0.08 : 0.14)

            let winnerCard = VStack(spacing: unit * 0.24) {
                Image(systemName: "trophy")
                    .font(.system(size: unit * (isCompact ? 1.15 : 1.25), weight: .medium))
                    .foregroundStyle(.white)

                VStack(spacing: unit * 0.12) {
                    Text("Vitória do \(viewModel.teamName(for: winner))!")
                        .font(.system(size: unit * (isCompact ? 0.50 : 0.54), weight: .bold))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.55)

                    Text(viewModel.playersText(for: winner))
                        .font(.system(size: unit * (isCompact ? 0.32 : 0.34), weight: .regular))
                        .foregroundStyle(.white.opacity(0.95))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
            }
            .padding(.horizontal, unit * 0.36)
            .padding(.vertical, unit * 0.48)
            .frame(maxWidth: .infinity, maxHeight: isLandscape ? .infinity : nil)
            .background(
                RoundedRectangle(cornerRadius: unit * 0.30, style: .continuous)
                    .fill(winner.color)
            )

            let scoreboard = VStack(alignment: .leading, spacing: 0) {
                Text("Placar Final")
                    .font(.system(size: unit * 0.52, weight: .semibold))
                    .foregroundStyle(Color("TextWhiteBg"))
                    .padding(.bottom, unit * 0.14)

                HStack(spacing: columnSpacing) {
                    Color.clear.frame(width: teamInfoWidth, height: 1)

                    HStack(spacing: scoreSpacing) {
                        ForEach(sets.indices, id: \.self) { index in
                            Text("SET \(index + 1)")
                                .font(.system(size: unit * (isCompact ? 0.15 : 0.18), weight: .semibold))
                                .foregroundStyle(Color("TextWhiteBg").opacity(0.85))
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)
                                .frame(maxWidth: .infinity)
                        }
                    }
                }
                .padding(.horizontal, rowPadding)
                .padding(.bottom, unit * 0.10)

                VStack(spacing: unit * 0.22) {
                    teamRow(
                        side: .a,
                        sets: sets,
                        isCompact: isCompact,
                        teamInfoWidth: teamInfoWidth,
                        columnSpacing: columnSpacing,
                        scoreSpacing: scoreSpacing,
                        rowPadding: rowPadding,
                        unit: unit
                    )

                    teamRow(
                        side: .b,
                        sets: sets,
                        isCompact: isCompact,
                        teamInfoWidth: teamInfoWidth,
                        columnSpacing: columnSpacing,
                        scoreSpacing: scoreSpacing,
                        rowPadding: rowPadding,
                        unit: unit
                    )

                    HStack(spacing: unit * 0.2) {
                        Text("Tempo total de jogo")
                            .font(.system(size: unit * 0.23, weight: .medium))
                            .foregroundStyle(Color("TextWhiteBg"))
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)

                        Spacer(minLength: unit * 0.2)

                        Text(viewModel.formattedTotalDuration)
                            .font(.system(size: unit * 0.32, weight: .semibold))
                            .monospacedDigit()
                            .foregroundStyle(Color("TextWhiteBg"))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .padding(.horizontal, rowPadding)
                    .padding(.vertical, unit * 0.20)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: unit * 0.18, style: .continuous)
                            .fill(.white)
                    )
                }
            }

            ZStack {
                    AppBackgroundImg(Image("\(themeStore.theme.imageName)"))

                Group {
                    if isLandscape {
                        HStack(spacing: unit * 0.52) {
                            winnerCard
                                .frame(width: unit * (isCompact ? 4.35 : 4.70))
                            scoreboard
                                .frame(maxWidth: .infinity)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                    } else {
                        VStack(spacing: unit * 0.45) {
                            winnerCard
                            scoreboard
                        }
                    }
                }
                .padding(isLandscape ? unit * 0.58 : unit * 0.40)
                .frame(maxWidth: isLandscape ? unit * 13.6 : .infinity)
                .background(
                    RoundedRectangle(cornerRadius: unit * 0.34, style: .continuous)
                        .fill(Color("cardBgColor").opacity(0.85))
                )
                .padding(.horizontal, isLandscape ? unit * 0.8 : unit * 0.45)
                .padding(.vertical, unit * 0.45)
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

    /// Builds a team row showing team details alongside games won in each completed set.
    private func teamRow(
        side: Side,
        sets: [Score.SetScore],
        isCompact: Bool,
        teamInfoWidth: CGFloat,
        columnSpacing: CGFloat,
        scoreSpacing: CGFloat,
        rowPadding: CGFloat,
        unit: CGFloat
    ) -> some View {
        HStack(spacing: columnSpacing) {
            VStack(alignment: .leading, spacing: unit * (isCompact ? 0.10 : 0.14)) {
                Text(viewModel.teamName(for: side).uppercased())
                    .font(.system(size: unit * (isCompact ? 0.16 : 0.18), weight: .semibold))
                    .foregroundStyle(side.color)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)

                Text(viewModel.playersText(for: side))
                    .font(.system(size: unit * (isCompact ? 0.24 : 0.30), weight: .bold))
                    .foregroundStyle(Color("TextWhiteBg"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.55)
            }
            .frame(width: teamInfoWidth, alignment: .leading)

            HStack(spacing: scoreSpacing) {
                ForEach(sets.indices, id: \.self) { index in
                    Text("\(sets[index].games(for: side))")
                        .font(.system(size: unit * (isCompact ? 0.48 : 0.60), weight: .semibold))
                        .monospacedDigit()
                        .foregroundStyle(side.color)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(.horizontal, rowPadding)
        .padding(.vertical, unit * (isCompact ? 0.24 : 0.30))
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: unit * 0.24, style: .continuous)
                .fill(.white)
        )
    }
}

#Preview("3 Sets", traits: .landscapeLeft) {
    let match = Match(
        teamA: ["Vini", "Igor"],
        teamB: ["Duque", "Paulo"],
        rules: MatchRules(bestOf: .three, usesTieBreak: true, firstServer: .a),
        teamAName: "Time 1",
        teamBName: "Time 2"
    )
    match.activeDuration = 2 * 3600 + 25 * 60 + 23
    let viewModel = MatchViewModel(match: match)
    for (a, b) in [(6, 3), (2, 6), (6, 4)] {
        let win: Side = a > b ? .a : .b
        for _ in 0..<(min(a, b) * 4) { viewModel.addPoint(win.opponent) }
        for _ in 0..<(max(a, b) * 4) { viewModel.addPoint(win) }
    }

    return ExternalWinnerMatchView(
        viewModel: viewModel,
        result: StageResult(stage: .match, winner: .a)
    )
}

#Preview("5 Sets", traits: .landscapeLeft) {
    let match = Match(
        teamA: ["Vini", "Igor"],
        teamB: ["Duque", "Paulo"],
        rules: MatchRules(bestOf: .five, usesTieBreak: true, firstServer: .a),
        teamAName: "Time 1",
        teamBName: "Time 2"
    )
    match.activeDuration = 5 * 3600 + 25 * 60 + 23
    let viewModel = MatchViewModel(match: match)
    for (a, b) in [(6, 3), (2, 6), (6, 4), (3, 6), (6, 4)] {
        let win: Side = a > b ? .a : .b
        for _ in 0..<(min(a, b) * 4) { viewModel.addPoint(win.opponent) }
        for _ in 0..<(max(a, b) * 4) { viewModel.addPoint(win) }
    }

    return ExternalWinnerMatchView(
        viewModel: viewModel,
        result: StageResult(stage: .match, winner: .a)
    )
}
