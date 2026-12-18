//
//  Manager.swift
//  TenisScore
//
//  Created by Leonardo Gonçalves da Silva on 17/12/26.
//
import SwiftUI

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

