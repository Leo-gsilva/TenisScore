//
//  Menager.swift
//  TenisScore
//
//  Created by Leonardo Gonçalves da Silva on 17/12/26.
//
import SwiftUI

struct ScreenMenager: View {
    
    private var manager: ExternalDisplayManager = ExternalDisplayManager.shared
    
    var body: some View {
        switch manager.screen {
        case .waiting:
            ExternalWaitingView()
            
        case .match(let viewModel):
            ExternalMatchContainerView(viewModel: viewModel)
            
        case .endStage(let match, let result):
            ExternalEndStageView(match: match, result: result)
            
        case .confirm(let match):
            ConfirmMatchViewComponent(match: match)
        }
    }
    
}

