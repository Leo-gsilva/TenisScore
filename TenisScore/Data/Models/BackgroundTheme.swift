//
//  BackgroundTheme.swift
//  TenisScore
//
//  Created by Pedro Monge Silveira on 17/12/26.
//

import Foundation

enum BackgroundTheme: String, Hashable, CaseIterable, Sendable{
    case grass
    case hard
    case saibro
    
    var imageName: String{
        switch self {
        case .grass:
            return "AppBackgroundImg"
        case .hard:
            return "hardBackgroundImg"
        case .saibro:
            return "saibroBackgroundImg"
        }
    }
    
}
