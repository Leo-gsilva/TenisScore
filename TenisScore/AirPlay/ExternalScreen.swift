//
//  ExternalScreen.swift
//  TenisScore
//
//  Created by Leonardo Gonçalves da Silva on 17/12/26.
//

/// Represents the screens that can be presented on an external AirPlay display.
enum ExternalScreen {
    /// Standby screen displayed when no match is active.
    case waiting

    /// Live scoreboard screen displaying an ongoing match driven by the associated ``MatchViewModel``.
    case match(MatchViewModel)

    /// Celebration screen shown after a game or set finishes, using the associated ``MatchViewModel`` and ``StageResult``.
    case endStage(MatchViewModel, StageResult)

    /// Final summary screen shown when the entire match finishes, using the associated ``MatchViewModel`` and ``StageResult``.
    case matchFinished(MatchViewModel, StageResult)
}
