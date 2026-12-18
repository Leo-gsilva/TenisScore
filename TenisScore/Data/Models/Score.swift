//
//  Score.swift
//  TenisScore
//
//  Created by João Duque Nardelli Wandermuren on 03/12/26.
//

import Foundation

/// The scoreboard of a tennis match: points, games and sets of both sides.
///
/// A `Score` starts at zero and is built by adding points one at a time ``add(_:)``.
/// Each point may close a game, and each closed game may close a set.
///
/// ``Match`` does not store a score. It stores a ``PointHistory`` and replays it
/// into a new `Score` whenever the scoreboard is needed.
///
/// ## Counting rules
///
/// - **Game:** at least 4 points and a lead of 2.
/// - **Tie-break:** at least 7 points and a lead of 2.
/// - **Set:** at least 6 games and a lead of 2, or winning the tie-break.
///
/// Points are stored as plain counts (0, 1, 2, 3...), not as the tennis calls
/// (0, 15, 30, 40, advantage). Converting them is a job for whoever displays the score.
///
/// - Note: `Score` does not know when the match is over and keeps counting any point
///  it receives. ``Match/winner`` is what decides the match.
nonisolated class Score {
    /// Games won by each side in a completed set.
    struct SetScore: Equatable {
        let a: Int
        let b: Int

        func games(for side: Side) -> Int {
            side == .a ? a : b
        }
    }

    /// Points of side A and side B in the current game or tie-break.
    private(set) var pointA = 0, pointB = 0

    /// Games won by side A and side B in the current set.
    private(set) var gameA = 0, gameB = 0
    
    /// Sets won by side A and side B.
    private(set) var setA = 0, setB = 0

    /// Games won by each side in each completed set, in order.
    private(set) var completedSets: [SetScore] = []
    
    /// Whether sets are decided by a tie-break at 6-6.
    private let usesTieBreak: Bool

    /// Whether the current game is a tie-break.
    var isTieBreak: Bool { usesTieBreak && gameA == 6 && gameB == 6 }
    
    /// The number of games finished in the whole match, across all sets.
    ///
    /// A tie-break counts as one game.
    private(set) var gamesPlayed = 0

    /// Creates an empty scoreboard.
    ///
    /// - Parameter usesTieBReak: Whether a set tied at 6-6 goes to a tie-break.
    ///     See ``MatchRules/usesTieBreak``.
    init(usesTieBreak: Bool = true) {
        self.usesTieBreak = usesTieBreak
    }

    /// Gives one point to a side and updates games and sets accordingly.
    ///
    /// - Parameter side: The side that won the point.
    func add(_ side: Side) {
        if side == .a { pointA += 1 } else { pointB += 1 }
        gameWon()
    }

    /// Closes the current game if one side has won it.
    ///
    /// A regular game needs 4 points and a tie-breaks needs 7, both with a lead of 2.
    /// When the game closes, the points reset and the set is checked.
    private func gameWon() {
        let wasTieBreak = isTieBreak
        let minimum = wasTieBreak ? 7 : 4
        
        // `max`picks the leader`s points; `abs`gives the lead regardless of who is ahead.
        guard max(pointA, pointB) >= minimum, abs(pointA - pointB) >= 2 else { return }
        if pointA > pointB { gameA += 1 } else { gameB += 1 }
        gamesPlayed += 1
        pointA = 0
        pointB = 0
        setWon(byTieBreak: wasTieBreak)
    }

    /// Closes the current set if one side has won it.
    ///
    /// When the set closes, the games of both sides reset.
    ///
    /// - Parameter byTueBReak: Wheter the game just finished was a tie-break,
    /// which wins the set 7-6 without the usual lead of 2 games.
    private func setWon(byTieBreak: Bool) {
        guard byTieBreak || (max(gameA, gameB) >= 6 && abs(gameA - gameB) >= 2) else { return }
        completedSets.append(SetScore(a: gameA, b: gameB))
        if gameA > gameB { setA += 1 } else { setB += 1 }
        gameA = 0
        gameB = 0
    }
}
