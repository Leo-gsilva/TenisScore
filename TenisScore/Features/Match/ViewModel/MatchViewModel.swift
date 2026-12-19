//
//  MatchViewModel.swift
//  TenisScore
//
//  Created by Igor Carrasco on 03/12/26.
//

import Foundation
import Observation

///The struct receive result of match and winer of every stage
nonisolated struct StageResult: Hashable, Sendable {
    
    /// The enum contains games and sets quantity of match
    nonisolated enum Stage: Hashable, Sendable {
        case game(number: Int), set(number: Int), match
    }
    ///Stage of match
    let stage: Stage
    ///Winer Side of game, set or match
    let winner: Side
}


/// The match ViewModel
@MainActor
@Observable
final class MatchViewModel {
    /// The match that this ViewModel manages
    let match: Match
    private var timerStartedAt: Date?
    
    init(match: Match) {
        self.match = match
    }
    
    /// The side that won the match, if any.
    var winner: Side? { match.winner }

    /// Whether the match is over.
    var isFinished: Bool { match.isFinished }

    /// Whether the teams should switch court sides (after odd total games played).
    var shouldSwitchSides: Bool { match.score.gamesPlayed % 2 == 1 }

    /// Current match status headline.
    var statusTitle: String {
        winner.map { "\(match.teamName(for: $0)) venceu!" } ?? "Partida em andamento"
    }

    /// The side serving the current game.
    var servingSide: Side { match.whoServes }

    /// Games won in each completed set, in order.
    var completedSets: [Score.SetScore] { match.score.completedSets }

    /// Total match duration formatted as HH:mm:ss.
    var formattedTotalDuration: String { formattedElapsedTime(at: .now) }

    /// Display name for a side.
    func teamName(for side: Side) -> String {
        match.teamName(for: side)
    }

    /// Formatted player names for a side.
    func playersText(for side: Side) -> String {
        (side == .a ? match.teamA : match.teamB).joined(separator: " · ")
    }

    /// Formatted serving team and first player name.
    func serverDisplayText(separator: String = " · ") -> String {
        let server = match.whoServes
        let servingPlayers = server == .a ? match.teamA : match.teamB
        let detail = servingPlayers.first.map { "\(separator)\($0)" } ?? ""
        return "\(match.teamName(for: server))\(detail)"
    }
    
    /// Initialize match timer
    func startTimer(at date: Date = .now) {
        guard timerStartedAt == nil, !isFinished else { return }
        timerStartedAt = date
    }

    /// Pause match timer
    func pauseTimer(at date: Date = .now) {
        guard let startedAt = timerStartedAt else { return }
        match.activeDuration += max(0, date.timeIntervalSince(startedAt))
        timerStartedAt = nil
    }
    
    ///Formats the time to string
    func formattedElapsedTime(at date: Date) -> String {
        let runningDuration = timerStartedAt.map { max(0, date.timeIntervalSince($0)) } ?? 0
        let interval = match.activeDuration + runningDuration
        
        let seconds = max(0, Int(interval))
        return String(
            format: "%02d:%02d:%02d",
            seconds / 3600,
            (seconds % 3600) / 60,
            seconds % 60
        )
    }
    /// Returns the points scored by a given side
    ///
    /// - Parameter side: The side that scored.
    func points(for side: Side) -> Int {
        
        return side == .a ? match.score.pointA : match.score.pointB
    }
    
    ///Formats the points to a tennis scored
    func formattedPoints(for side: Side) -> String {
        let score = match.score
        let points = side == .a ? score.pointA : score.pointB
        let opponent = side == .a ? score.pointB : score.pointA
        switch points {
        case 0: return "0"
        case 1: return "15"
        case 2: return "30"
        default: return points >= 4 && points == opponent + 1 ? "AD" : "40"
        }
    }
    
    /// Returns the games won by a given side
    ///
    /// - Parameter side: The side that won the game.
    func games(for side: Side) -> Int {
        return side == .a ? match.score.gameA : match.score.gameB
    }
    
    /// Returns the sets won by a given side
    ///
    /// - Parameter side: The side that won the set.
    func sets(for side: Side) -> Int {
        return side == .a ? match.score.setA : match.score.setB
    }
    
    /// Records a point, unless the match is already over.
    ///
    /// - Parameter side: The side that won the point.
    @discardableResult
    func addPoint(_ side: Side) -> StageResult? {
        guard !isFinished else { return nil }
        match.history.record(side)
        return result(afterPointWonBy: side)
    }
    ///Cancel Match in in progress
    func cancel(using repository: MatchRepository) throws {
        guard !isFinished else { return }
        match.isCancelled = true
        do {
            try repository.save(match)
        } catch {
            match.isCancelled = false
            throw error
        }
    }
    ///Undo the match history
    func undo() {
        guard !match.isCancelled else { return }
        match.history.undo()
    }
    ///Redo the match history
    @discardableResult
    func redo() -> StageResult? {
        guard !match.isCancelled, let side = match.history.redo() else { return nil }
        return result(afterPointWonBy: side)
    }
    
    ///Return stage result of match
    private func result(afterPointWonBy side: Side) -> StageResult? {
        let score = match.score
        // A game-winning point resets both point counters, including in a tie-break.
        guard score.pointA == 0 && score.pointB == 0 else { return nil }

        let games = score.gameA + score.gameB
        if games > 0 {
            return StageResult(stage: .game(number: games), winner: side)
        }
        if max(score.setA, score.setB) == match.rules.bestOf.setsToWin {
            return StageResult(stage: .match, winner: side)
        }
        return StageResult(stage: .set(number: score.setA + score.setB), winner: side)
    }
}
