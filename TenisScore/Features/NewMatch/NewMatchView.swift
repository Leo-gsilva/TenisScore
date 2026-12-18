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
    
    @State private var draft = NewMatchDraft()
    
    private var isRegular: Bool {
        sizeClass == .regular
    }
    
    private let verticalFieldPadding: CGFloat = 12
    private let horizontalFieldPadding: CGFloat = 15
    
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                VStack(alignment: .leading) {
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
                    .padding(.bottom)
                    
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
                .padding()
                
                TeamFields(draft: $draft)
                    .padding()
                
                if draft.format.playersPerTeam > 1 {
                    VStack(alignment: .leading) {
                        Toggle(isOn: $draft.randomTeamPlayers) {
                            Text("Sortear membros dos times")
                                .font(isRegular ? .title3 : .body)
                                .foregroundStyle(.text)
                        }
                        .padding(.vertical, verticalFieldPadding)
                        .padding(.horizontal, horizontalFieldPadding)
                        .glassEffect(.regular, in: .rect(cornerRadius: 30))
                        .padding(.bottom, 7)
                        
                        Text(
                            "Caso não selecione essa opção, as equipes serão distribuídas em ordem de inserção dos jogadores."
                        )
                        .font(isRegular ? .footnote : .caption)
                        .foregroundStyle(.titleBtnText)
                    }
                    .padding()
                    .transition(.opacity)
                }
                
                VStack(alignment: .leading) {
                    Toggle(isOn: $draft.randomServe) {
                        Text("Saque aleatório")
                            .font(isRegular ? .title3 : .body)
                            .foregroundStyle(.text)
                    }
                    .padding(.vertical, verticalFieldPadding)
                    .padding(.horizontal, horizontalFieldPadding)
                    .glassEffect(.regular, in: .rect(cornerRadius: 30))
                }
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
        .scrollDismissesKeyboard(.immediately)
        .background {
            AppBackgroundImg(Image(.appBackgroundImg))
        }
        .animation(.default, value: draft.format)
        .navigationTitle("Nova partida de Tênis")
        .toolbarTitleDisplayMode(.inlineLarge)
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
