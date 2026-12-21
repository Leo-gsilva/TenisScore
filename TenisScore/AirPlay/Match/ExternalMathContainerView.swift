//
//  ExternalMathContainer.swift
//  TenisScore
//
//  Created by Leonardo Gonçalves da Silva on 17/12/26.
//

import SwiftUI

/// Live scoreboard view presented on the external AirPlay display during an active match.
///
/// Displays the match status, a live elapsed timer updated every second, sets, games, current
/// game points for both teams, and the current serving team. Layout metrics scale proportionally
/// to fit both landscape (`16:9`) and portrait (`9:16`) screens.
struct ExternalMatchContainerView: View {
    @Environment(ThemeStore.self) private var themeStore

    /// The view model providing real-time match scores, player names, serving state, and elapsed time.
    let viewModel: MatchViewModel

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let isLandscape = size.width >= size.height
            let unit = min(
                size.width / (isLandscape ? 16 : 9),
                size.height / (isLandscape ? 9 : 16)
            )
            let statWidth = unit * (isLandscape ? 1.75 : 1.05)
            let pointsWidth = unit * (isLandscape ? 3.85 : 2.20)
            let columnSpacing = unit * (isLandscape ? 0.25 : 0.14)
            let rowLeading = unit * (isLandscape ? 0.40 : 0.24)
            let rowTrailing = unit * (isLandscape ? 0.20 : 0.14)
            let cardInnerPadding = unit * (isLandscape ? 0.40 : 0.25)

            ZStack {
                AppBackgroundImg(Image("\(themeStore.theme.imageName)"))

                VStack(spacing: unit * 0.42) {
                    HStack(alignment: .bottom, spacing: unit * 0.3) {
                        VStack(alignment: .leading, spacing: unit * 0.04) {
                            Text("PLACAR")
                                .font(.system(size: unit * 0.20, weight: .medium))
                                .tracking(1.0)
                                .foregroundStyle(.white.opacity(0.75))

                            Text(viewModel.statusTitle)
                                .font(.system(size: unit * 0.56, weight: .bold))
                                .foregroundStyle(.white)
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)
                        }

                        Spacer(minLength: unit * 0.2)

                        VStack(alignment: .trailing, spacing: unit * 0.04) {
                            Text("Tempo de jogo")
                                .font(.system(size: unit * 0.22, weight: .medium))
                                .foregroundStyle(.white.opacity(0.85))

                            TimelineView(.periodic(from: .now, by: 1)) { timeline in
                                Text(viewModel.formattedElapsedTime(at: timeline.date))
                                    .font(.system(size: unit * 0.44, weight: .semibold))
                                    .monospacedDigit()
                                    .foregroundStyle(.white)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)
                            }
                        }
                    }

                    VStack(spacing: 0) {
                        VStack(spacing: unit * 0.26) {
                            HStack(spacing: columnSpacing) {
                                Text("TIME")
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                Text("SETS")
                                    .frame(width: statWidth)
                                Text("GAMES")
                                    .frame(width: statWidth)
                                Text("PONTOS NO GAME")
                                    .frame(width: pointsWidth)
                            }
                            .font(.system(size: unit * (isLandscape ? 0.21 : 0.16), weight: .semibold))
                            .tracking(0.5)
                            .foregroundStyle(Color("TextWhiteBg"))
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                            .padding(.leading, rowLeading)
                            .padding(.trailing, rowTrailing)

                            teamRow(
                                side: .a,
                                isLandscape: isLandscape,
                                statWidth: statWidth,
                                pointsWidth: pointsWidth,
                                columnSpacing: columnSpacing,
                                rowLeading: rowLeading,
                                rowTrailing: rowTrailing,
                                unit: unit
                            )

                            teamRow(
                                side: .b,
                                isLandscape: isLandscape,
                                statWidth: statWidth,
                                pointsWidth: pointsWidth,
                                columnSpacing: columnSpacing,
                                rowLeading: rowLeading,
                                rowTrailing: rowTrailing,
                                unit: unit
                            )
                        }
                        .padding(.horizontal, cardInnerPadding)
                        .padding(.top, unit * 0.36)
                        .padding(.bottom, unit * 0.34)
                        .background(Color("cardBgColor").opacity(0.85))

                        HStack(spacing: unit * 0.2) {
                            Text("SAQUE DO GAME")
                                .font(.system(size: unit * (isLandscape ? 0.32 : 0.24), weight: .bold))
                                .tracking(0.5)
                                .foregroundStyle(.textColorCard)
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)

                            Spacer(minLength: unit * 0.2)

                            HStack(spacing: unit * 0.14) {
                                Text(viewModel.serverDisplayText(separator: " - "))
                                Image(systemName: "figure.tennis")
                            }
                            .font(.system(size: unit * (isLandscape ? 0.30 : 0.24), weight: .semibold))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                            .padding(.horizontal, unit * 0.40)
                            .padding(.vertical, unit * 0.14)
                            .background(Capsule().fill(viewModel.servingSide.color))
                        }
                        .padding(.horizontal, cardInnerPadding)
                        .padding(.vertical, unit * 0.26)
                        .background(.white)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: unit * 0.34, style: .continuous))
                }
                .frame(maxWidth: isLandscape ? unit * 14.2 : .infinity)
                .padding(.horizontal, isLandscape ? unit * 0.9 : unit * 0.45)
                .padding(.vertical, unit * 0.5)
                .frame(width: size.width, height: size.height)
            }
        }
        .ignoresSafeArea()
    }

    /// Builds a single team row displaying team info, sets, games, and highlighted game points.
    private func teamRow(
        side: Side,
        isLandscape: Bool,
        statWidth: CGFloat,
        pointsWidth: CGFloat,
        columnSpacing: CGFloat,
        rowLeading: CGFloat,
        rowTrailing: CGFloat,
        unit: CGFloat
    ) -> some View {
        HStack(spacing: columnSpacing) {
            VStack(alignment: .leading, spacing: unit * 0.08) {
                Text(viewModel.teamName(for: side).uppercased())
                    .font(.system(size: unit * (isLandscape ? 0.21 : 0.17), weight: .semibold))
                    .foregroundStyle(side.color)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)

                Text(viewModel.playersText(for: side))
                    .font(.system(size: unit * (isLandscape ? 0.44 : 0.30), weight: .bold))
                    .foregroundStyle(Color("TextWhiteBg"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.55)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Text("\(viewModel.sets(for: side))")
                .font(.system(size: unit * (isLandscape ? 0.72 : 0.48), weight: .semibold))
                .monospacedDigit()
                .contentTransition(.numericText())
                .foregroundStyle(side.color)
                .frame(width: statWidth)

            Text("\(viewModel.games(for: side))")
                .font(.system(size: unit * (isLandscape ? 0.72 : 0.48), weight: .semibold))
                .monospacedDigit()
                .contentTransition(.numericText())
                .foregroundStyle(side.color)
                .frame(width: statWidth)

            Text(viewModel.formattedPoints(for: side))
                .font(.system(size: unit * (isLandscape ? 1.15 : 0.78), weight: .bold))
                .monospacedDigit()
                .contentTransition(.numericText())
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .frame(width: pointsWidth, height: unit * (isLandscape ? 1.55 : 1.15))
                .background(
                    RoundedRectangle(cornerRadius: unit * 0.24, style: .continuous)
                        .fill(side.color)
                )
        }
        .padding(.leading, rowLeading)
        .padding(.trailing, rowTrailing)
        .padding(.vertical, unit * 0.18)
        .background(
            RoundedRectangle(cornerRadius: unit * 0.28, style: .continuous)
                .fill(.white)
        )
    }
}

#Preview(traits: .landscapeLeft) {
    let match = Match(
        teamA: ["Vini", "Igor"],
        teamB: ["Duque", "Paulo"],
        rules: MatchRules(bestOf: .three, usesTieBreak: true, firstServer: .a),
        teamAName: "Time 1",
        teamBName: "Time 2"
    )
    match.activeDuration = 83
    let viewModel = MatchViewModel(match: match)
    viewModel.addPoint(.a)
    viewModel.addPoint(.a)
    viewModel.addPoint(.a)
    viewModel.addPoint(.b)

    return ExternalMatchContainerView(viewModel: viewModel)
        .environment(ThemeStore())
}
