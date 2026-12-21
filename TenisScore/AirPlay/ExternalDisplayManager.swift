//
//  ExternalDisplayManager.swift
//  TenisScore
//
//  Created by Leonardo Gonçalves da Silva on 17/12/26.
//
import Observation

/// Manages and synchronizes the screen displayed on an external AirPlay display with the app's navigation ``Route``.
///
/// ``ExternalDisplayManager`` acts as the single source of truth for ``ScreenManager``. As the user
/// navigates in the main app, ``sync(with:)`` translates the active ``Route`` into the corresponding
/// ``ExternalScreen`` state, while ``registerMatchViewModel(_:)`` attaches the live ``MatchViewModel``
/// once the match screen is active.
///
/// - Note: Cancelled matches are never presented on the external display; instead, ``screen`` falls back
///   to ``ExternalScreen/waiting``.
@Observable
final class ExternalDisplayManager {
    /// The shared singleton instance used across the application.
    static let shared = ExternalDisplayManager()
    
    /// The screen currently presented on the external display.
    ///
    /// Defaults to ``ExternalScreen/waiting`` when no active match is being displayed.
    var screen: ExternalScreen = .waiting
    
    /// A Boolean value that indicates whether custom AirPlay external display presentation is enabled.
    ///
    /// Bound to `ExternalNonInteractiveAccessory` in ``MyApp`` to toggle custom external screen rendering.
    var isCustomDisplayEnabled: Bool = true

    private var activeMatchViewModel: MatchViewModel?
    private var currentRoute: Route?

    /// Creates an isolated external display manager instance.
    ///
    /// Use ``shared`` in production code. This initializer is exposed primarily for unit testing.
    init() {}

    /// Registers the active match view model so it can be shared with the external display.
    ///
    /// If the current route is already ``Route/matchView(match:)`` for the same non-cancelled match,
    /// this method immediately transitions ``screen`` to ``ExternalScreen/match(_:)``.
    ///
    /// - Parameter viewModel: The ``MatchViewModel`` driving the active match screen.
    func registerMatchViewModel(_ viewModel: MatchViewModel) {
        activeMatchViewModel = viewModel
        if case .matchView(let match) = currentRoute,
           match === viewModel.match,
           !match.isCancelled {
            screen = .match(viewModel)
        }
    }

    /// Synchronizes the external display state with the app's current navigation route.
    ///
    /// Transitions ``screen`` according to the active route:
    /// - ``Route/matchView(match:)`` displays ``ExternalScreen/match(_:)`` if a matching ``MatchViewModel``
    ///   is registered and the match is not cancelled; otherwise it remains on ``ExternalScreen/waiting``.
    /// - ``Route/endStageView(match:result:)`` displays ``ExternalScreen/matchFinished(_:_:)`` when the match
    ///   ends, or ``ExternalScreen/endStage(_:_:)`` for a completed game or set, reusing the active
    ///   ``MatchViewModel`` when available.
    /// - Any other route (or `nil`) clears the registered view model and returns to ``ExternalScreen/waiting``.
    ///
    /// - Parameter route: The topmost ``Route`` in the navigation stack, or `nil` when at the root screen.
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
            let viewModel = (activeMatchViewModel?.match === match ? activeMatchViewModel : nil)
                ?? MatchViewModel(match: match)
            screen = result.stage == .match
                ? .matchFinished(viewModel, result)
                : .endStage(viewModel, result)

        default:
            activeMatchViewModel = nil
            screen = .waiting
        }
    }
}
