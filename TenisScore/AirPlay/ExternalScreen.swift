//
//  ExternalScreen.swift
//  TenisScore
//
//  Created by Leonardo Gonçalves da Silva on 17/12/26.
//
enum ExternalScreen {
    case waiting
    case match(MatchViewModel)
    case endStage(Match, StageResult)
    case confirm(Match) 
}
