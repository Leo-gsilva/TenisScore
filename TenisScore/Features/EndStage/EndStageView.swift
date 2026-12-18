//
//  EndMatchView.swift
//  TenisScore
//
//  Created by Igor Carrasco on 23/11/26.
//

import SwiftUI
import ConfettiSwiftUI

/// View that appears when a stage of the match ends, showing the winner of the current stage.
///
/// Adapts the card width, button layout, typography, and confetti spread between compact
/// devices and regular-width layouts in both portrait and landscape orientations.
struct EndStageView: View {
    @Environment(AppRouter.self) private var router
    @Environment(\.horizontalSizeClass) private var sizeClass
    
    let match: Match
    let result: StageResult
    
    @State private var trigger: Int = 40
    @State private var isLandscape = false
    
    private var isRegular: Bool {
        sizeClass == .regular
    }
    
    private var useWideLayout: Bool {
        isRegular && isLandscape
    }
    
    var body: some View {
        ZStack {
            AppBackgroundImg(Image("AppBackgroundImg"))
            
            VStack(spacing: useWideLayout ? 36 : (isRegular ? 28 : 16)) {
                Spacer(minLength: 0)
                
                WinnerCardView(match: match, result: result)
                    .frame(maxWidth: .infinity)
                
                if !useWideLayout {
                    Spacer(minLength: 0)
                }
                
                actionButton
                    .frame(maxWidth: isRegular ? 340 : .infinity)
                
                if useWideLayout {
                    Spacer(minLength: 0)
                }
            }
            .padding(.horizontal, isRegular ? 0 : 16)
            .padding(.vertical, isRegular ? 24 : 16)
            .containerRelativeFrame(.horizontal) { width, _ in
                if useWideLayout {
                    return min(width * 0.62, 780)
                } else if isRegular {
                    return min(width * 0.80, 680)
                }
                return width
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onGeometryChange(for: Bool.self) { geometry in
            geometry.size.width > geometry.size.height
        } action: { newValue in
            isLandscape = newValue
        }
        .confettiCannon(
            trigger: $trigger,
            num: 500,
            confettiSize: isRegular ? 12 : 10,
            rainHeight: isRegular ? 1400.0 : 1000.0,
            radius: useWideLayout ? 700 : (isRegular ? 580 : 450)
        )
        .onAppear {
            trigger += 40
        }
    }
    
    /// Primary action button to return to the matches list or advance to the next game.
    private var actionButton: some View {
        Button {
            if result.stage == .match {
                router.popAll()
            } else {
                router.pop()
            }
        } label: {
            HStack(spacing: 6) {
                Text(result.stage == .match ? "Voltar para meus Jogos" : "Iniciar próximo Game")
                Image(systemName: "tennis.racket")
            }
            .font(isRegular ? .headline : .body.weight(.medium))
            .foregroundStyle(.white)
            .padding(.horizontal, isRegular ? 28 : 20)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, minHeight: isRegular ? 54 : 50)
            .background(.btnBackground, in: Capsule())
            .glassEffect(.regular.tint(.btnBackground).interactive(), in: Capsule())
        }
        .buttonStyle(.plain)
    }
}
