//
//  ExternalScreen.swift
//  TenisScore
//
//  Created by Leonardo Gonçalves da Silva on 17/12/26.
//
enum ExternalScreen {
    case waiting
    case match(MatchViewModel)
    case endStage(MatchViewModel, StageResult)
    case matchFinished(MatchViewModel, StageResult)
}
