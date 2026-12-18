//
//  MatchViewComponent.swift
//  TenisScore
//
//  Created by João Duque Nardelli Wandermuren on 26/11/26.
//

import SwiftUI

/// Card component for Home View. It style the card of on going, ended and cancealled matchs.
struct MatchViewComponent: View {
    let match: Match
    private let paddingDefaultValueForThisView: CGFloat = 18
    
    var body: some View {
        LiquidGlassCard {
            VStack {
                headerSectionCard(match: match)
                    .padding(.horizontal, paddingDefaultValueForThisView)
                    .padding(.top, paddingDefaultValueForThisView)
                
                CustomDivider(viewPadding: paddingDefaultValueForThisView)
                
                bodySectionCard(match)
                    .padding()
                
                FooterSectionCard(match: match, viewPadding: paddingDefaultValueForThisView)
            }
        }
    }
}

/// Component view for the top part of the Match view.
struct headerSectionCard: View {
    let match: Match

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack{
                Text("Partida de Tênis")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                Spacer()
                
                Text(formattedDate(match.createdAt))
                
            }
                        
            Text([match.format?.name, match.rules.bestOf.name].compactMap { $0 }.joined(separator: " ∙ "))
                .font(.footnote)
        }
        .foregroundStyle(.text)
    }
    
    private func formattedDate(_ date: Date) -> String {
        let calendar = Calendar.current
        let now = Date()
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "pt_BR")

        if calendar.isDate(date, equalTo: now, toGranularity: .month) {
            formatter.dateFormat = "dd/MM HH:mm" // 24/11 14:30
        } else if calendar.isDate(date, equalTo: now, toGranularity: .year) {
            formatter.dateFormat = "dd/MMM"     // 24/nov
        } else {
            formatter.dateFormat = "dd/MM/yyyy" // 24/11/2026
        }

        return formatter.string(from: date)
            .replacingOccurrences(of: ".", with: "")
    }
}

/// Component view for the body part of the Match view.
struct bodySectionCard: View {
    let match: Match
    
    init(_ match: Match) {
        self.match = match
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("Resultado")
                .font(.footnote)
                .fontWeight(.medium)
                .foregroundStyle(.text)
            
            HStack(spacing: 12) {
                MatchScoreComponent(match: match, side: .a)
                    .frame(maxHeight: .infinity)
                MatchScoreComponent(match: match, side: .b)
                    .frame(maxHeight: .infinity)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Component view for the bottom part of the Match view.
struct FooterSectionCard: View {
    private let cardCornerRadius: CGFloat = 28
    
    let match: Match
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
                Text("Em andamento")
                Spacer()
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

/// Custom divider with bigger line width than the default ``Divider()``
struct CustomDivider: View {
    let viewPadding: CGFloat
    
    var body: some View {
        Rectangle()
            .fill(.text.opacity(0.3))
            .frame(height: 2)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, viewPadding)
    }
}

#Preview {
    NavigationView {
        MatchViewComponent(match: MatchViewComponent.preview)
    }
}
