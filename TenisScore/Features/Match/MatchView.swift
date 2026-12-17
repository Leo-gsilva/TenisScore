//
//  OnMatchView.swift
//  TenisScore
//
//  Created by Igor Carrasco on 23/11/26.
//

import SwiftData
import SwiftUI

/// Main view for the match User can see both teams score and increase points using the team color buttons.
struct MatchView: View {
    @Environment(AppRouter.self) private var router
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase

    @State private var viewModel: MatchViewModel
    @State private var isVisible = false

    @State private var showEndAlert = false
    @State private var showCancelError = false

    init(match: Match) {
        self.viewModel = MatchViewModel(match: match)
    }

    var body: some View {
        VStack {
            ScoreView(viewModel: viewModel)

            Spacer()

            VStack {
                VStack(alignment: .leading) {
                    Text("Pontuação")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundStyle(
                            .text
                        )
                    
                    HStack(spacing: 16) {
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
                .padding()

                ServeTextCapsule(match: viewModel.match)
            }
            .glassEffect(.regular, in: .rect(cornerRadius: 30))

            Spacer()
            
            Button(role: .destructive) {
                showEndAlert = true
            } label: {
                Text("Cancelar partida")
                    .padding()
                    .frame(maxWidth: .infinity)
                    .glassEffect(.regular.interactive(), in: .capsule)
            }
            .frame(maxWidth: .infinity)
            .disabled(viewModel.isFinished)
        }
        .padding()
        .background {
            AppBackgroundImg(Image("AppBackgroundImg"))
        }
        .navigationTitle("Partida em Andamento")
        .toolbarTitleDisplayMode(.inline)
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
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    presentResult(viewModel.redo())
                } label: {
                    Image(systemName: "arrow.uturn.forward")
                }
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
