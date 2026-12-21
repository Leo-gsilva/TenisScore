//
//  Manager.swift
//  TenisScore
//
//  Created by Leonardo Gonçalves da Silva on 17/12/26.
//
import SwiftUI

/// The root view rendered on an external AirPlay display.
///
/// Observes ``ExternalDisplayManager/shared`` and routes each ``ExternalScreen`` state
/// to its corresponding external display view.
///
/// - Important: Inject a ``ThemeStore`` instance into this view's environment (for example,
///   inside `ExternalNonInteractiveAccessory` in ``MyApp``), as all external display screens
///   read it from `@Environment(ThemeStore.self)`.
struct ScreenManager: View {
    
    private var manager: ExternalDisplayManager = ExternalDisplayManager.shared
    
    var body: some View {
        switch manager.screen {
        case .waiting:
            ExternalWaitingView()
            
        case .match(let viewModel):
            ExternalMatchContainerView(viewModel: viewModel)
            
        case .endStage(let viewModel, let result):
            ExternalEndStageView(viewModel: viewModel, result: result)
            
        case .matchFinished(let viewModel, let result):
            ExternalWinnerMatchView(viewModel: viewModel, result: result)
        }
    }
    
}

