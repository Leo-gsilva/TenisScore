//
//  ThemeStore.swift
//  TenisScore
//
//  Created by Pedro Monge Silveira on 17/12/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class ThemeStore {
    private static let storageKey = "appTheme"

    var theme: BackgroundTheme
    
    init() {
        let saved = UserDefaults.standard.string(forKey: Self.storageKey)
        
        if let saved = saved, let valid = BackgroundTheme(rawValue: saved) {
            theme = valid
        } else {
            theme = .grass
        }
    }
    
    public func update(_ newTheme: BackgroundTheme) {
        self.theme = newTheme
        
        UserDefaults.standard.set(newTheme.rawValue, forKey: Self.storageKey)
    }
}
