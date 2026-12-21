//
//  CourtThemeBackground.swift
//  TenisScore
//
//  Created by Pedro Monge Silveira on 20/12/26.
//

import SwiftUI

private struct CourtThemeBackground: ViewModifier {
    @Environment(ThemeStore.self) private var themeStore

    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                AppBackgroundImg(Image(themeStore.theme.imageName))
            }
    }
}

extension View {
    /// Aplica o fundo do tema selecionado. Use como última linha do `body`
    /// de cada tela do app.
    func courtThemeBackground() -> some View {
        modifier(CourtThemeBackground())
    }
}
