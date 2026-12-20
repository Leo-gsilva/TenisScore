//
//  MatchResumeView.swift
//  TenisScore
//
//  Created by Igor Carrasco on 27/11/26.
//

import SwiftData
import SwiftUI

/// View that displays a summary of match details and configuration
/// so the user can confirm all information before starting the match.
struct ConfirmMatchView: View {
    @Environment(AppRouter.self) private var router
    @Environment(\.modelContext) private var modelContext
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(ThemeStore.self) private var themeStore

    
    @State private var showSaveError = false
    @State private var isLandscape = false
    
    let match: Match
    
    private var isRegular: Bool {
        sizeClass == .regular
    }
    
    private var useWideLayout: Bool {
        isRegular && isLandscape
    }
    
    var body: some View {
        VStack(spacing: useWideLayout ? 36 : (isRegular ? 28 : 16)) {
            if useWideLayout {
                Spacer(minLength: 0)
            }
            
            ConfirmMatchViewComponent(match: match, isLandscape: isLandscape)
            
            if !useWideLayout {
                Spacer(minLength: 0)
            }
            
            startButton
                .frame(maxWidth: isRegular ? 340 : .infinity)
            
            if useWideLayout {
                Spacer(minLength: 0)
            }
        }
        .padding(.horizontal, isRegular ? 0 : 16)
        .padding(.vertical, isRegular ? 24 : 16)
        .containerRelativeFrame(.horizontal) { width, _ in
            if useWideLayout {
                return min(width * 0.86, 1120)
            } else if isRegular {
                return min(width * 0.82, 760)
            }
            return width
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onGeometryChange(for: Bool.self) { geometry in
            geometry.size.width > geometry.size.height
        } action: { newValue in
            isLandscape = newValue
        }
        .background {
            AppBackgroundImg(Image("\(themeStore.theme.imageName)"))
        }
        .navigationTitle("Informações da partida")
        .alert("Não foi possível salvar a partida", isPresented: $showSaveError) {
            Button("OK", role: .cancel) {}
        }
        .toolbarTitleDisplayMode(.inlineLarge)
    }
    
    /// Primary button that persists the match and navigates to the active scoreboard.
    private var startButton: some View {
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
            HStack(spacing: 6) {
                Text("Iniciar primeiro Game")
                Image(systemName: "tennis.racket")
            }
            .font(isRegular ? .headline : .body.weight(.medium))
            .foregroundStyle(.white)
            .padding(.horizontal, isRegular ? 28 : 20)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, minHeight: isRegular ? 54 : 50)
            .background(.btnBackground, in: Capsule())
            .glassEffect(.regular.tint(.btnBackground).interactive(), in: Capsule())
        }
        .buttonStyle(.plain)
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
        .environment(ThemeStore())
    }
}

/// Summary card component showing match metadata, teams, and initial server.
struct ConfirmMatchViewComponent: View {
    @Environment(\.horizontalSizeClass) private var sizeClass
    
    let match: Match
    var isLandscape: Bool = false
    
    private var isRegular: Bool {
        sizeClass == .regular
    }
    
    private var useWideLayout: Bool {
        isRegular && isLandscape
    }
    
    private var cardPadding: CGFloat {
        isRegular ? 24 : 18
    }
    
    var body: some View {
        LiquidGlassCard {
            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: isRegular ? 8 : 12) {
                    Text("Partida de Tênis")
                        .font(isRegular ? .title2 : .title3)
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Text(
                        [match.format?.name, match.rules.bestOf.name]
                            .compactMap { $0 }
                            .joined(separator: " ∙ ")
                    )
                    .font(isRegular ? .subheadline : .footnote)
                }
                .foregroundStyle(.text)
                .padding(.horizontal, cardPadding)
                .padding(.top, cardPadding)
                
                CustomDivider(viewPadding: cardPadding)
                    .padding(.top, isRegular ? 14 : 8)
                
                VStack(alignment: .leading, spacing: isRegular ? 12 : 8) {
                    Text("Primeiro Game")
                        .font(isRegular ? .headline : .callout)
                        .fontWeight(.medium)
                        .foregroundStyle(.text)
                        .padding(.top, isRegular ? 14 : 8)
                    
                    HStack(spacing: isRegular ? 24 : 16) {
                        ScoreTeamCard(match: match, side: .a )
                            .aspectRatio(useWideLayout ? 1.6 : 1, contentMode: .fit)
                        
                        ScoreTeamCard(match: match, side: .b)
                            .aspectRatio(useWideLayout ? 1.6 : 1, contentMode: .fit)
                    }
                }
                .padding(.horizontal, cardPadding)
                .padding(.bottom, cardPadding)
                
                ServeTextCapsule(match: match)
            }
        }
    }
    
    /// Formats a date relative to the current month or year using the `pt_BR` locale.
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
