//
//  NewMatchView.swift
//  TenisScore
//
//  Created by Igor Carrasco on 26/11/26.
//

import SwiftUI

/// View for the user set the match configurations and add player names to create a ``Match``
struct NewMatchView: View {
    @Environment(AppRouter.self) private var router
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(ThemeStore.self) private var themeStore

    
    @State private var draft = NewMatchDraft()
    @State private var isLandscape = false
    
    private var isRegular: Bool {
        sizeClass == .regular
    }
    
    private var useTwoColumnLayout: Bool {
        isRegular && isLandscape
    }
    
    private let verticalFieldPadding: CGFloat = 12
    private let horizontalFieldPadding: CGFloat = 15
    
    var body: some View {
        ScrollView {
            if useTwoColumnLayout {
                VStack(spacing: 32) {
                    HStack(alignment: .top, spacing: 32) {
                        VStack(alignment: .leading, spacing: 16) {
                            matchSettingsSection
                            randomServeToggle
                        }
                        .padding(24)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .overlay(
                            RoundedRectangle(cornerRadius: 24)
                                .stroke(.white.opacity(0.25), lineWidth: 1)
                        )
                        VStack(alignment: .leading, spacing: 20) {
                            TeamFields(draft: $draft)
                                .padding(20)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 24)
                                        .stroke(.white.opacity(0.25), lineWidth: 1)
                                )
                            
                            if draft.format.playersPerTeam > 1 {
                                randomTeamPlayersSection
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    
                    ConfirmButton("Continuar") {
                        router.push(.confirmMatchView(match: draft.makeMatch()))
                    }
                    .frame(maxWidth: 360)
                }
                .containerRelativeFrame(.horizontal) { width, _ in
                    min(width * 0.85, 1020)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
            } else {
                VStack(spacing: 0) {
                    matchSettingsSection
                        .padding()
                    
                    TeamFields(draft: $draft)
                        .padding()
                    
                    if draft.format.playersPerTeam > 1 {
                        randomTeamPlayersSection
                            .padding()
                    }
                    
                    randomServeToggle
                        .padding(.horizontal)
                    
                    ConfirmButton("Continuar") {
                        router.push(.confirmMatchView(match: draft.makeMatch()))
                    }
                    .padding()
                }
                .containerRelativeFrame(.horizontal) { width, _ in
                    isRegular ? min(width * 0.72, 820) : width
                }
                .frame(maxWidth: .infinity)
                .padding(.top, isRegular ? 24 : 0)
            }
        }
        .onGeometryChange(for: Bool.self) { geometry in
            geometry.size.width > geometry.size.height
        } action: { newValue in
            isLandscape = newValue
        }
        .scrollDismissesKeyboard(.immediately)
        .background {
            AppBackgroundImg(Image("\(themeStore.theme.imageName)"))
        }
        .animation(.default, value: draft.format)
        .navigationTitle("Nova partida de Tênis")
        .toolbarTitleDisplayMode(.inlineLarge)
    }
    
    // MARK: - Subviews
    
    private var matchSettingsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            FormSectionTitle("Defina a quantidade de Sets e Jogadores")
            
            HStack {
                Text("Número de sets")
                    .font(isRegular ? .title3 : .body)
                    .foregroundStyle(.text)
                Spacer()
                Picker("Sets", selection: $draft.bestOf) {
                    ForEach(MatchRules.BestOf.allCases) {
                        Text($0.name)
                            .foregroundStyle(.text)
                    }
                }
            }
            .padding(.vertical, verticalFieldPadding)
            .padding(.horizontal, horizontalFieldPadding)
            .glassEffect(.regular.interactive(false), in: .rect(cornerRadius: 30))
            
            HStack {
                Text("Modalidade")
                    .font(isRegular ? .title3 : .body)
                    .foregroundStyle(.text)
                Spacer()
                Picker("Modalidade", selection: $draft.format) {
                    ForEach(MatchFormat.allCases, id: \.self) { format in
                        Text(format.name).tag(format)
                    }
                }
            }
            .padding(.vertical, verticalFieldPadding)
            .padding(.horizontal, horizontalFieldPadding)
            .glassEffect(.regular, in: .rect(cornerRadius: 30))
        }
    }
    
    private var randomServeToggle: some View {
        Toggle(isOn: $draft.randomServe) {
            Text("Saque aleatório")
                .font(isRegular ? .title3 : .body)
                .foregroundStyle(.text)
        }
        .padding(.vertical, verticalFieldPadding)
        .padding(.horizontal, horizontalFieldPadding)
        .glassEffect(.regular, in: .rect(cornerRadius: 30))
    }
    
    private var randomTeamPlayersSection: some View {
        VStack(alignment: .leading, spacing: 7) {
            Toggle(isOn: $draft.randomTeamPlayers) {
                Text("Sortear membros dos times")
                    .font(isRegular ? .title3 : .body)
                    .foregroundStyle(.text)
            }
            .padding(.vertical, verticalFieldPadding)
            .padding(.horizontal, horizontalFieldPadding)
            .glassEffect(.regular, in: .rect(cornerRadius: 30))
            
            Text(
                "Caso não selecione essa opção, as equipes serão distribuídas em ordem de inserção dos jogadores."
            )
            .font(isRegular ? .footnote : .caption)
            .foregroundStyle(.titleBtnText)
            .padding(.horizontal, 4)
        }
        .transition(.opacity)
    }
}

/// Component for the title section of the form to create and configure a new ``Match``
struct FormSectionTitle: View {
    @Environment(\.horizontalSizeClass) private var sizeClass
    let text: String
    
    init(_ text: String) {
        self.text = text
    }
    
    var body: some View {
        Text(text)
            .font(sizeClass == .regular ? .headline : .subheadline)
            .fontWeight(.semibold)
            .foregroundStyle(.white)
    }
}

#Preview {
    NavigationStack {
        NewMatchView()
    }
    .environment(AppRouter())
}
