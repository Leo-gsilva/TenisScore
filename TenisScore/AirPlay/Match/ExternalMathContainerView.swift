//
//  ExternalMathContainer.swift
//  TenisScore
//
//  Created by Leonardo Gonçalves da Silva on 17/12/26.
//
import SwiftUI

struct ExternalMatchContainerView: View {
    let viewModel: MatchViewModel
    
    private static let courtGreenLight = Color(red: 0.31, green: 0.46, blue: 0.27)
    private static let courtGreenDark = Color(red: 0.21, green: 0.34, blue: 0.19)
    private static let serveAccent = Color(red: 0.24, green: 0.38, blue: 0.21)

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let isLandscape = size.width >= size.height
            let unit = min(
                size.width / (isLandscape ? 16 : 9),
                size.height / (isLandscape ? 9 : 16)
            )

            ZStack {
                externalBackground(size: size)

                    matchContent(
                        viewModel: viewModel,
                        size: size,
                        isLandscape: isLandscape,
                        unit: unit
                    )
            }
            .frame(width: size.width, height: size.height)
        }
        .ignoresSafeArea()
    }

    private func externalBackground(size: CGSize) -> some View {
        RadialGradient(
            colors: [Self.courtGreenLight, Self.courtGreenDark],
            center: .center,
            startRadius: 0,
            endRadius: max(size.width, size.height) * 0.75
        )
        .ignoresSafeArea()
    }

    @ViewBuilder
    private func matchContent(
        viewModel: MatchViewModel,
        size: CGSize,
        isLandscape: Bool,
        unit: CGFloat
    ) -> some View {
        let horizontalPadding = isLandscape ? size.width * 0.14 : unit * 0.5
        let verticalPadding = unit * 0.45

        VStack(spacing: unit * 0.3) {
            headerSection(viewModel: viewModel, unit: unit)

            VStack(spacing: unit * 0.18) {
                Text("PONTOS NO GAME")
                    .font(.system(size: unit * 0.24, weight: .semibold))
                    .tracking(1.4)
                    .foregroundStyle(.white.opacity(0.9))

                Group {
                    if isLandscape {
                        HStack(spacing: unit * 0.28) {
                            teamCard(viewModel: viewModel, side: .a, unit: unit)
                            teamCard(viewModel: viewModel, side: .b, unit: unit)
                        }
                    } else {
                        VStack(spacing: unit * 0.24) {
                            teamCard(viewModel: viewModel, side: .a, unit: unit)
                            teamCard(viewModel: viewModel, side: .b, unit: unit)
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            serveBanner(match: viewModel.match, unit: unit)
        }
        .padding(.horizontal, horizontalPadding)
        .padding(.vertical, verticalPadding)
        .frame(width: size.width, height: size.height)
    }

    @ViewBuilder
    private func headerSection(
        viewModel: MatchViewModel,
        unit: CGFloat
    ) -> some View {
        HStack(alignment: .bottom, spacing: unit * 0.3) {
            VStack(alignment: .leading, spacing: unit * 0.04) {
                Text("PLACAR")
                    .font(.system(size: unit * 0.22, weight: .medium))
                    .tracking(1.2)
                    .foregroundStyle(.white.opacity(0.75))

                Text(
                    viewModel.winner.map {
                        "\(viewModel.match.teamName(for: $0)) venceu!"
                    } ?? "Partida em andamento"
                )
                .font(.system(size: unit * 0.44, weight: .bold))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            }

            Spacer(minLength: unit * 0.2)

            VStack(alignment: .trailing, spacing: unit * 0.04) {
                Text("Tempo de jogo")
                    .font(.system(size: unit * 0.22, weight: .medium))
                    .foregroundStyle(.white.opacity(0.8))

                TimelineView(.periodic(from: .now, by: 1)) { timeline in
                    Text(viewModel.formattedElapsedTime(at: timeline.date))
                        .font(.system(size: unit * 0.44, weight: .bold))
                        .monospacedDigit()
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
        }
    }

    @ViewBuilder
    private func teamCard(
        viewModel: MatchViewModel,
        side: Side,
        unit: CGFloat
    ) -> some View {
        let players = side == .a ? viewModel.match.teamA : viewModel.match.teamB
        let cardRadius = unit * 0.28
        let scoreRadius = unit * 0.22

        VStack(alignment: .leading, spacing: unit * 0.2) {
            VStack(alignment: .leading, spacing: unit * 0.04) {
                Text(viewModel.match.teamName(for: side).uppercased())
                    .font(.system(size: unit * 0.22, weight: .semibold))
                    .tracking(0.8)
                    .foregroundStyle(side.color)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)

                Text(players.joined(separator: " · "))
                    .font(.system(size: unit * 0.36, weight: .bold))
                    .foregroundStyle(Color("TextWhiteBg"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }

            ZStack {
                RoundedRectangle(cornerRadius: scoreRadius, style: .continuous)
                    .fill(side.color)

                Text(viewModel.formattedPoints(for: side))
                    .font(.system(size: unit * 1.65, weight: .bold))
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .padding(.horizontal, unit * 0.2)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            HStack(spacing: unit * 0.2) {
                statCounter(
                    title: "SETS",
                    value: viewModel.sets(for: side),
                    unit: unit
                )
                statCounter(
                    title: "GAMES",
                    value: viewModel.games(for: side),
                    unit: unit
                )
            }
            .padding(.top, unit * 0.04)
        }
        .padding(unit * 0.26)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            RoundedRectangle(cornerRadius: cardRadius, style: .continuous)
                .fill(Color("cardBgColor"))
        )
    }

    @ViewBuilder
    private func statCounter(
        title: String,
        value: Int,
        unit: CGFloat
    ) -> some View {
        VStack(spacing: unit * 0.04) {
            Text(title)
                .font(.system(size: unit * 0.20, weight: .semibold))
                .tracking(0.8)
                .foregroundStyle(Color("TextWhiteBg").opacity(0.8))

            Text("\(value)")
                .font(.system(size: unit * 0.54, weight: .bold))
                .monospacedDigit()
                .contentTransition(.numericText())
                .foregroundStyle(Color("TextWhiteBg"))
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private func serveBanner(
        match: Match,
        unit: CGFloat
    ) -> some View {
        let servingPlayers = match.whoServes == .a ? match.teamA : match.teamB
        let serverDetail = servingPlayers.first.map { " · \($0)" } ?? ""

        HStack(spacing: unit * 0.2) {
            Text("SAQUE DO GAME")
                .font(.system(size: unit * 0.25, weight: .bold))
                .tracking(0.8)
                .foregroundStyle(Self.serveAccent)

            Spacer(minLength: unit * 0.2)

            HStack(spacing: unit * 0.12) {
                Text("\(match.teamName(for: match.whoServes))\(serverDetail)")
                    .font(.system(size: unit * 0.29, weight: .bold))
                    .foregroundStyle(Self.serveAccent)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)

                Image(systemName: "figure.tennis")
                    .font(.system(size: unit * 0.30, weight: .semibold))
                    .foregroundStyle(Self.serveAccent)
            }
        }
        .padding(.horizontal, unit * 0.32)
        .padding(.vertical, unit * 0.20)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: unit * 0.22, style: .continuous)
                .fill(Color("cardBgColor"))
        )
    }

    
}
