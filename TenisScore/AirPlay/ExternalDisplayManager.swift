//
//  ExternalDisplayManager.swift
//  TenisScore
//
//  Created by Leonardo Gonçalves da Silva on 17/12/26.
//
import Observation

@Observable
final class ExternalDisplayManager {
    static let shared = ExternalDisplayManager()
    var screen: ExternalScreen = .waiting
    var isCustomDisplayEnabled: Bool = true

    private var activeMatchViewModel: MatchViewModel?
    private var currentRoute: Route?

    private init() {}

    func registerMatchViewModel(_ viewModel: MatchViewModel) {
        activeMatchViewModel = viewModel
        if case .matchView(let match) = currentRoute,
           match === viewModel.match,
           !match.isCancelled {
            screen = .match(viewModel)
        }
    }

    func sync(with route: Route?) {
        currentRoute = route

        switch route {
        case .matchView(let match) where !match.isCancelled:
            if let viewModel = activeMatchViewModel, viewModel.match === match {
                screen = .match(viewModel)
            } else {
                screen = .waiting
            }

        case .endStageView(let match, let result) where !match.isCancelled:
            screen = .endStage(match, result)

        case .confirmMatchView(let match) where !match.isCancelled:
            activeMatchViewModel = nil
            screen = .confirm(match)

        default:
            activeMatchViewModel = nil
            screen = .waiting
        }
    }
}
