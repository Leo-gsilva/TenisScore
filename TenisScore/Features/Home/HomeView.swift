//
//  Home.swift
//  TenisScore
//
//  Created by Igor Carrasco on 23/11/26.
//

import SwiftData
import SwiftUI

/// Home view that shows previous and on going matchs.
struct HomeView: View {
    @Environment(AppRouter.self) private var router
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(ThemeStore.self) private var themeStore
    @Environment(\.horizontalSizeClass) private var sizeClass
    
    @State private var viewModel = HomeViewModel()
    @State private var showDeleteError = false
    @State private var swipedMatchID: UUID?
    @State private var titleCollapseProgress: CGFloat = 0
    @State private var contentBounds: CGRect = .zero
    @State private var titleOriginX: CGFloat = 0
    
    @ScaledMetric(relativeTo: .largeTitle) private var expandedTitleSize: CGFloat = 34
    @ScaledMetric(relativeTo: .headline) private var collapsedTitleSize: CGFloat = 17
    
    private var titleSize: CGFloat {
        expandedTitleSize + (collapsedTitleSize - expandedTitleSize) * titleCollapseProgress
    }
    
    private var repository: MatchRepository {
        MatchRepository(context: context)
    }
    
    private var isRegular: Bool {
        sizeClass == .regular
    }
    
    private var gridColumns: [GridItem] {
        [GridItem(.adaptive(minimum: 300, maximum: 420), spacing: 20, alignment: .top)]
    }
    
    private func loadMatches() {
        viewModel.load(from: repository)
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: isRegular ? 24 : 16) {
                Text("Crie novas partidas e acompanhe suas partidas anteriores")
                    .font(isRegular ? .title3 : .subheadline)
                    .foregroundStyle(.white.opacity(0.9))
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                if viewModel.loadFailed {
                    ContentUnavailableView {
                        Label(
                            "Não foi possível carregar as partidas",
                            systemImage: "exclamationmark.triangle"
                        )
                    } actions: {
                        Button("Tentar novamente", action: loadMatches)
                    }
                    .foregroundStyle(.white)
                    .padding(.top, 40)
                } else if viewModel.matches.isEmpty {
                    ContentUnavailableView(
                        "Nenhuma partida salva",
                        systemImage: "tennisball"
                    )
                    .foregroundStyle(.white)
                    .padding(.top, 40)
                } else {
                    if isRegular {
                        LazyVGrid(columns: gridColumns, spacing: 20) {
                            ForEach(viewModel.matches) { match in
                                matchCard(for: match)
                            }
                        }
                        Text("Inicie um novo jogo tocando no \"+\"")
                            .font(.body)
                            .fontWeight(.medium)
                            .foregroundStyle(.white.opacity(0.9))
                            .frame(maxWidth: .infinity)
                            .padding(.top, 16)
                    } else {
                        LazyVStack(spacing: 16) {
                            ForEach(viewModel.matches) { match in
                                matchCard(for: match)
                                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                        deleteButton(for: match)
                                    } onPresentationChanged: { isPresented in
                                        if isPresented {
                                            swipedMatchID = match.id
                                        } else if swipedMatchID == match.id {
                                            swipedMatchID = nil
                                        }
                                    }
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, isRegular ? 32 : 16)
            .padding(.bottom, 32)
        }
        .onScrollGeometryChange(for: CGFloat.self) { geometry in
            let offset = geometry.contentOffset.y + geometry.contentInsets.top
            return min(max(offset / 60, 0), 1)
        } action: { _, progress in
            titleCollapseProgress = progress
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                CollapsingTitleLayout(
                    progress: titleCollapseProgress,
                    centerX: contentBounds.midX - titleOriginX
                ) {
                    HStack(spacing: 8) {
                        Text("Meus Jogos")
                            .font(.system(size: titleSize, weight: .bold))
                        Image(systemName: "sportscourt.fill")
                            .font(.system(size: titleSize * 0.7))
                    }
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                }
                .frame(width: max(contentBounds.width - 96, 0))
                .onGeometryChange(for: CGFloat.self) { geometry in
                    geometry.frame(in: .global).minX
                } action: { originX in
                    titleOriginX = originX
                }
            }
            .sharedBackgroundVisibility(.hidden)
            
            ToolbarItem(placement: .confirmationAction) {
                Button {
                    router.push(.newMatchView)
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .swipeActionsContainer()
        .onAppear(perform: loadMatches)
        .alert(
            "Não foi possível excluir a partida",
            isPresented: $showDeleteError
        ) {
            Button("OK", role: .cancel) {}
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onGeometryChange(for: CGRect.self) { geometry in
            geometry.frame(in: .global)
        } action: { bounds in
            contentBounds = bounds
        }
        .background {
            AppBackgroundImg(Image("\(themeStore.theme.imageName)"))
        }
    }
    
    // MARK: - Subviews & Actions
    
    @ViewBuilder
    private func matchCard(for match: Match) -> some View {
        Button {
            guard swipedMatchID == nil,
                  viewModel.matches.contains(where: { $0 === match }),
                  !match.isFinished else { return }
            
            router.push(.matchView(match: match))
        } label: {
            MatchViewComponent(match: match)
        }
        .buttonStyle(.plain)
        .contextMenu {
            if isRegular {
                deleteButton(for: match)
            }
        }
    }
    
    private func deleteButton(for match: Match) -> some View {
        Button(role: .destructive) {
            do {
                try withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
                    try viewModel.delete(match: match, from: repository)
                }
                swipedMatchID = nil
            } catch {
                showDeleteError = true
            }
        } label: {
            Label("Excluir", systemImage: "trash")
        }
    }
}

/// Custom modifier for navigation title behavior
private struct CollapsingTitleLayout: Layout {
    var progress: CGFloat
    var centerX: CGFloat
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let title = subviews.first else { return .zero }
        let size = title.sizeThatFits(proposal)
        return CGSize(width: proposal.width ?? size.width, height: size.height)
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let title = subviews.first else { return }
        let titleProposal = ProposedViewSize(width: bounds.width, height: bounds.height)
        let size = title.sizeThatFits(titleProposal)
        let offset = max(centerX - size.width / 2, 0) * progress
        title.place(
            at: CGPoint(x: bounds.minX + offset, y: bounds.midY),
            anchor: .leading,
            proposal: titleProposal
        )
    }
}

#Preview {
    NavigationStack {
        HomeView()
    }
    .modelContainer(for: Match.self, inMemory: true)
    .environment(AppRouter())
    .environment(ThemeStore())
}
