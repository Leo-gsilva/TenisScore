import SwiftData
import SwiftUI

/// Main app view
@main struct MyApp: App {
    /// Stores the application's navigation router.
    ///
    /// The router is declared as `@State` so SwiftUI can react to
    /// whenever the navigation state changes.
        @State private var router = AppRouter()
    
    
    /// Stores the selected court background theme.
    ///
    /// Injected into both the main navigation hierarchy and ``ScreenManager``
    /// inside `ExternalNonInteractiveAccessory` so the external AirPlay display
    /// stays synchronized with the active theme.
    @State private var themeStore = ThemeStore()

    /// This `init()` is to set the largeTitleText and titleTextAttributes to color white
    init() {
        let white: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor.white
        ]
        UINavigationBar.appearance().largeTitleTextAttributes = white
        UINavigationBar.appearance().titleTextAttributes = white
    }
    
//    static let rulesMockUp: MatchRules = MatchRules(bestOf: .three, usesTieBreak: false, firstServer: .a)
//    let matchMockUp: Match = Match(teamA: ["player 1"], teamB: ["player 2"], rules: rulesMockUp)

    var body: some Scene {
        WindowGroup {
            /// Root navigation container for the application.
            ///
            /// Navigation is driven by `AppRouter` through its `NavigationPath`.
            NavigationStack(path: $router.path) {
                Group {
                    HomeView()
                }
                .navigationDestination(for: Route.self) { route in
                    RouterManager(route: route)
                }
            }
            .environment(router)
            .modelContainer(Persistence.container)
            .onChange(of: router.path) { _, newPath in
                ExternalDisplayManager.shared.sync(with: newPath.last)
            }
            .sceneAccessory {
                ExternalNonInteractiveAccessory(
                isEnabled: Binding(
                               get: { ExternalDisplayManager.shared.isCustomDisplayEnabled },
                               set: { ExternalDisplayManager.shared.isCustomDisplayEnabled = $0 }
                                )
                ) {
                    ScreenManager()
                        .environment(themeStore)
                }
            }
            .environment(themeStore)
        }
    }
}
