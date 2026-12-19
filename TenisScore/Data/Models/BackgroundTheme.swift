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
            return "grassBackgroundImg"
        case .hard:
            return "hardBackgroundImg"
        case .saibro:
            return "saibroBackgroundImg"
        }
    }
    
    var userName: String{
        switch self {
        case .grass:
            return "Verde"
        case .hard:
            return "Azul"
        case .saibro:
            return "Laranja"
        }
    }
    
    var colorName: String{
        switch self{
        case .grass:
            return "TextColorCard"
        case .hard:
            return "Team1"
        case .saibro:
            return "Team2"
        }
        }
    
}
