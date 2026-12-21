//
//  ExternalWaitingView.swift
//  TenisScore
//
//  Created by Leonardo Gonçalves da Silva on 17/12/26.
//
import SwiftUI

/// Standby screen shown on the external AirPlay display while no match is in progress.
///
/// Adapts its icon and typography proportionally to both landscape (`16:9`) and portrait (`9:16`)
/// external display dimensions.
struct ExternalWaitingView: View {
    @Environment(ThemeStore.self) private var themeStore

    
    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let isLandscape = size.width >= size.height
            let unit = min(
                size.width / (isLandscape ? 16 : 9),
                size.height / (isLandscape ? 9 : 16)
            )
            
            VStack(spacing: unit * 0.25) {
                Image(systemName: "tennisball.fill")
                    .font(.system(size: unit * 1.1))
                Text("Aguardando partida...")
                    .font(.system(size: unit * 0.48, weight: .semibold))
                    .multilineTextAlignment(.center)
            }
            .padding(unit * 0.4)
            .foregroundStyle(.white)
            .frame(width: size.width, height: size.height)
            .background {
                AppBackgroundImg(Image("\(themeStore.theme.imageName)"))
            }
            
        }
        .ignoresSafeArea()
        
    }
}
