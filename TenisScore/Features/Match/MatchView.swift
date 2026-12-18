//
//  OnMatchView.swift
//  TenisScore
//
//  Created by Igor Carrasco on 23/11/26.
//

import SwiftData
import SwiftUI

/// Main view for an active match.
///
/// Displays the scoreboard and interactive team score controls, adapting between a
/// stacked vertical layout in portrait or compact widths and a side-by-side layout
/// in landscape on regular-width devices.
struct MatchView: View {
    @Environment(AppRouter.self) private var router
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.horizontalSizeClass) private var sizeClass
    
    @State private var viewModel: MatchViewModel
    @State private var isVisible = false
    @State private var isLandscape = false
    
    @State private var showEndAlert = false
    @State private var showCancelError = false
    
    private var isRegular: Bool {
        sizeClass == .regular
    }
    
    private var useTwoColumnLayout: Bool {
        isRegular && isLandscape
    }
    
    /// Creates a match view backed by a new ``MatchViewModel`` for the given match.
    /// - Parameter match: The active match to display and update.
    init(match: Match) {
        self.viewModel = MatchViewModel(match: match)
    }
    
    var body: some View {
        VStack(spacing: isRegular ? 28 : 16) {
            if useTwoColumnLayout {
                Spacer(minLength: 0)
                
                HStack(alignment: .center, spacing: 28) {
                    ScoreView(viewModel: viewModel)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    
                    scoringCard
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .frame(maxHeight: 460)
                .containerRelativeFrame(.horizontal) { width, _ in
                    min(width * 0.9, 1080)
                }
                
                Spacer(minLength: 0)
                
                cancelButton
                    .frame(maxWidth: 320)
            } else {
                ScoreView(viewModel: viewModel)
                
                Spacer(minLength: 0)
                
                scoringCard
                
                Spacer(minLength: 0)
                
                cancelButton
            }
        }
        .padding(isRegular ? 28 : 16)
        .frame(maxWidth: isRegular && !useTwoColumnLayout ? 720 : .infinity)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onGeometryChange(for: Bool.self) { geometry in
            geometry.size.width > geometry.size.height
        } action: { newValue in
            isLandscape = newValue
        }
        .background {
            AppBackgroundImg(Image("AppBackgroundImg"))
        }
        .navigationTitle("Partida em Andamento")
        .toolbarTitleDisplayMode(isRegular ? .large : .inline)
        .onAppear {
            isVisible = true
            ExternalDisplayManager.shared.registerMatchViewModel(viewModel)
            if scenePhase == .active {
                viewModel.startTimer()
            }
        }
        .onDisappear {
            isVisible = false
            viewModel.pauseTimer()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active && isVisible {
                viewModel.startTimer()
            } else {
                viewModel.pauseTimer()
            }
        }
        .onChange(of: viewModel.isFinished) { _, isFinished in
            if isFinished {
                viewModel.pauseTimer()
            } else if isVisible && scenePhase == .active {
                viewModel.startTimer()
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    viewModel.undo()
                } label: {
                    Image(systemName: "arrow.uturn.backward")
                }
                .accessibilityLabel("Desfazer ponto")
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    presentResult(viewModel.redo())
                } label: {
                    Image(systemName: "arrow.uturn.forward")
                }
                .accessibilityLabel("Refazer ponto")
            }
        }
        .alert("Cancelar partida?", isPresented: $showEndAlert) {
            Button("Continuar jogando", role: .cancel) {}
            Button("Cancelar", role: .destructive) {
                do {
                    try viewModel.cancel(
                        using: MatchRepository(context: modelContext)
                    )
                    router.popAll()
                } catch {
                    showCancelError = true
                }
            }
        } message: {
            Text(
                "A partida ficará marcada como cancelada no histórico e não poderá ser retomada."
            )
        }
        .alert(
            "Não foi possível cancelar a partida",
            isPresented: $showCancelError
        ) {
            Button("OK", role: .cancel) {}
        }
    }
    
    // MARK: - Subviews
    
    /// Card containing the interactive team score buttons and current server indicator.
    private var scoringCard: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: isRegular ? 20 : 12) {
                Text("Pontuação")
                    .font(isRegular ? .title2 : .title3)
                    .fontWeight(.semibold)
                    .foregroundStyle(.text)
                
                HStack(spacing: isRegular ? 20 : 16) {
                    Button {
                        presentResult(viewModel.addPoint(.a))
                    } label: {
                        MatchScoreView(viewModel: viewModel, side: .a)
                    }
                    
                    Button {
                        presentResult(viewModel.addPoint(.b))
                    } label: {
                        MatchScoreView(viewModel: viewModel, side: .b)
                    }
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .padding(isRegular ? 24 : 16)
            
            ServeTextCapsule(match: viewModel.match)
        }
        .glassEffect(.regular, in: .rect(cornerRadius: 30))
    }
    
    /// Destructive action button to cancel the ongoing match.
    private var cancelButton: some View {
        Button(role: .destructive) {
            showEndAlert = true
        } label: {
            Text("Cancelar partida")
                .font(isRegular ? .headline : .body)
                .padding(.vertical, isRegular ? 16 : 14)
                .padding(.horizontal, 24)
                .frame(maxWidth: .infinity)
                .glassEffect(.regular.interactive(), in: .capsule)
        }
        .frame(maxWidth: .infinity)
        .disabled(viewModel.isFinished)
    }
    
    // MARK: - Actions
    
    /// Navigates to the stage completion screen when a point ends a game, set, or match.
    /// - Parameter result: The stage outcome produced by scoring or redoing a point, if any.
    private func presentResult(_ result: StageResult?) {
        guard let result else { return }
        router.push(.endStageView(match: viewModel.match, result: result))
    }
}

#Preview {
    NavigationStack {
        MatchView(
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
