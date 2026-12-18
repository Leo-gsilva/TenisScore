//
//  MatchResumeView.swift
//  TenisScore
//
//  Created by Igor Carrasco on 27/11/26.
//

import SwiftData
import SwiftUI

/// View that shows a resume with match details and configuration
/// so the user can confirm all information before start the match.
struct ConfirmMatchView: View {
    @Environment(AppRouter.self) private var router
    @Environment(\.modelContext) private var modelContext
    @State private var showSaveError = false

    let match: Match

    var body: some View {
        VStack {
           ConfirmMatchViewComponent(match: match)

            Spacer()

            
            Button {
                do {
                    try MatchRepository(context: modelContext).save(match)
                } catch {
                    showSaveError = true
                    return
                }
                withAnimation {
                    router.path = [.matchView(match: match)]
                }
            } label: {
                HStack(spacing: 4) {
                    Text("Iniciar primeiro Game")
                    Image(systemName: "tennis.racket")
                }
                .font(.body.weight(.medium))
                .foregroundStyle(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .frame(maxWidth: .infinity, minHeight: 50)
                .background(.btnBackground, in: Capsule())
                .glassEffect(.regular.tint(.btnBackground).interactive(), in: Capsule())
            }
            .buttonStyle(.plain)

        }
        .padding()
        .background {
            AppBackgroundImg(Image(.appBackgroundImg))
        }
        .navigationTitle("Informações da partida")
        .alert("Não foi possível salvar a partida", isPresented: $showSaveError)
        {
            Button("OK", role: .cancel) {}
        }
        .toolbarTitleDisplayMode(.inlineLarge)
    }
}

#Preview {
    NavigationStack {
        ConfirmMatchView(
            match: Match(
                teamA: ["Duque"],
                teamB: ["Igor"],
                rules: MatchRules(
                    bestOf: .three,
                    usesTieBreak: false,
                    firstServer: .a
                )
            )
        )
        .environment(AppRouter())
    }
}

/// Component for the Match resume card
struct ConfirmMatchViewComponent: View {
    let match: Match
    private let paddingDefaultValueForThisView: CGFloat = 18

    var body: some View {
        LiquidGlassCard {
            VStack {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Partida de Tênis")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Text(
                        [match.format?.name, match.rules.bestOf.name].compactMap
                        { $0 }.joined(separator: " ∙ ")
                    )
                    .font(.footnote)
                }
                .foregroundStyle(.text)
                .padding(.horizontal, paddingDefaultValueForThisView)
                .padding(.top, paddingDefaultValueForThisView)

                CustomDivider(viewPadding: paddingDefaultValueForThisView)
                    .padding(.top, 8)

                VStack(alignment: .leading) {
                    Text("Primeiro Game")
                        .font(.callout)
                        .fontWeight(.medium)
                        .foregroundStyle(.text)
                        .padding(.vertical, 8)

                    HStack(spacing: 16) {
                        ScoreTeamCard(match: match, side: .a)
                            .aspectRatio(1, contentMode: .fit)

                        ScoreTeamCard(match: match, side: .b)
                            .aspectRatio(1, contentMode: .fit)
                    }
                }
                .padding(.horizontal)
                .padding(.bottom)

                ServeTextCapsule(match: match)
            }
        }
    }

    /// Private function to format day time properly.
    private func formattedDate(_ date: Date) -> String {
        let calendar = Calendar.current
        let now = Date()
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "pt_BR")

        if calendar.isDate(date, equalTo: now, toGranularity: .month) {
            formatter.dateFormat = "dd/MM HH:mm"  // 24/11 14:30
        } else if calendar.isDate(date, equalTo: now, toGranularity: .year) {
            formatter.dateFormat = "dd/MMM"  // 24/nov
        } else {
            formatter.dateFormat = "dd/MM/yyyy"  // 24/11/2026
        }

        return formatter.string(from: date)
            .replacingOccurrences(of: ".", with: "")
    }
}
