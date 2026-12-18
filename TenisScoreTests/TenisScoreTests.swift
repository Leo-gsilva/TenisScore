//
//  TenisScoreTests.swift
//  TenisScoreTests
//
//  Created by João Duque Nardelli Wandermuren on 09/12/26.
//

import Foundation
import Testing
@testable import LoveTennis

@MainActor
@Suite("Scoring Tests")
struct ScoringTests {
    
    @Test("Either side can score a point", arguments: [Side.a, .b])
    func sideCanScorePoint(side: Side) {
        let match = NewMatchDraft().makeMatch()
        let viewModel = MatchViewModel(match: match)
        
        viewModel.addPoint(side)
        
        #expect(viewModel.points(for: side) == 1)
        #expect(viewModel.games(for: side) == 0)
        #expect(viewModel.sets(for: side) == 0)
    }

    @Test("Either side can win a game", arguments: [Side.a, .b])
    func sideCanWinGame(side: Side) {
        
        let match = NewMatchDraft().makeMatch()
        let viewModel = MatchViewModel(match: match)
        
        for _ in 1...4 {
            viewModel.addPoint(side)
        }
        
        #expect(viewModel.games(for: side) == 1)
        #expect(viewModel.sets(for: side) == 0)
        #expect(viewModel.points(for: side) == 0)
        
    }

    @Test("Either side can win a set", arguments: [Side.a, .b])
    func sideCanWinSet(side: Side) {
        
        let match = NewMatchDraft().makeMatch()
        let viewModel = MatchViewModel(match: match)
        
        // 4 points for game, 6 games for set
        for _ in 1...4 * 6 {
            viewModel.addPoint(side)
        }
    
        #expect(viewModel.sets(for: side) == 1)
        #expect(viewModel.games(for: side) == 0)
        #expect(viewModel.points(for: side) == 0)
        
    }

    @Test("Both sides can reach deuce")
    func gameCanReachDeuce() {
        
        let match = NewMatchDraft().makeMatch()
        let viewModel = MatchViewModel(match: match)
        
        // 4 points for game, 6 games for set
        for _ in 1...4 {
            viewModel.addPoint(.a)
            viewModel.addPoint(.b)
        }

        #expect(viewModel.points(for: .a) == 4)
        #expect(viewModel.points(for: .b) == 4)
        
        #expect(viewModel.games(for: .a) == 0)
        #expect(viewModel.sets(for: .a) == 0)
        
        #expect(viewModel.games(for: .b) == 0)
        #expect(viewModel.sets(for: .b) == 0)
        
    }

    @Test("The game stays open at advantage", arguments: [Side.a, .b])
    func gameStaysOpenAtAdvantage(side: Side) {
        
        let match = NewMatchDraft().makeMatch()
        let viewModel = MatchViewModel(match: match)
        
        // 4 points for game, 6 games for set
        for _ in 1...4 {
            viewModel.addPoint(.a)
            viewModel.addPoint(.b)
        }
        
        viewModel.addPoint(side)

        #expect(viewModel.points(for: side) == 5)
        #expect(viewModel.points(for: side.opponent) == 4)
        
        #expect(viewModel.games(for: side) == 0)
        #expect(viewModel.sets(for: side) == 0)
        
        #expect(viewModel.games(for: side.opponent) == 0)
        #expect(viewModel.sets(for: side.opponent) == 0)
        
    }

    @Test("Winning the next point at advantage closes the game", arguments: [Side.a, .b])
    func gameEndsAfterWinningPointAtAdvantage(side: Side) {
        
        let match = NewMatchDraft().makeMatch()
        let viewModel = MatchViewModel(match: match)
        
        // 4 points for game, 6 games for set
        for _ in 1...4 {
            viewModel.addPoint(.a)
            viewModel.addPoint(.b)
        }
        
        viewModel.addPoint(side)

        #expect(viewModel.points(for: side) == 5)
        #expect(viewModel.points(for: side.opponent) == 4)
        
        #expect(viewModel.games(for: side) == 0)
        #expect(viewModel.sets(for: side) == 0)
        
        #expect(viewModel.games(for: side.opponent) == 0)
        #expect(viewModel.sets(for: side.opponent) == 0)
        
        viewModel.addPoint(side)
        
        #expect(viewModel.points(for: side) == 0)
        #expect(viewModel.points(for: side.opponent) == 0)
        
        #expect(viewModel.games(for: side) == 1)
        #expect(viewModel.sets(for: side) == 0)
        
        #expect(viewModel.games(for: side.opponent) == 0)
        #expect(viewModel.sets(for: side.opponent) == 0)
        
    }

    @Test("The server alternates after each completed game")
    func serverAlternatesAfterEachCompletedGame() {
        var draft = NewMatchDraft()
        draft.randomServe = false
        let match = draft.makeMatch()
        let viewModel = MatchViewModel(match: match)

        #expect(match.whoServes == .a)

        for _ in 0..<3 {
            viewModel.addPoint(.a)
        }
        #expect(match.whoServes == .a) // At 40–0, the game is still open.

        viewModel.addPoint(.a) // Side A wins the first game.
        #expect(match.whoServes == .b)

        for _ in 0..<4 {
            viewModel.addPoint(.a)
        }
        #expect(match.whoServes == .a) // Side A wins again, and serve rotates back.
    }

    @Test("Losing the next point at advantage returns the game to deuce", arguments: [Side.a, .b])
    func losingAdvantageReturnsToDeuce(side: Side) {
        
        let match = NewMatchDraft().makeMatch()
        let viewModel = MatchViewModel(match: match)
        
        // 4 points for game, 6 games for set
        for _ in 1...4 {
            viewModel.addPoint(.a)
            viewModel.addPoint(.b)
        }
        
        viewModel.addPoint(side)

        #expect(viewModel.points(for: side) == 5)
        
        #expect(viewModel.formattedPoints(for: side) == "AD")
        
        #expect(viewModel.points(for: side.opponent) == 4)
        
        #expect(viewModel.games(for: side) == 0)
        #expect(viewModel.sets(for: side) == 0)
        
        #expect(viewModel.games(for: side.opponent) == 0)
        #expect(viewModel.sets(for: side.opponent) == 0)
        
        viewModel.addPoint(side.opponent)
        
        #expect(viewModel.formattedPoints(for: side) == "40")
        
        #expect(viewModel.games(for: side) == 0)
        #expect(viewModel.sets(for: side) == 0)
        
        #expect(viewModel.games(for: side.opponent) == 0)
        #expect(viewModel.sets(for: side.opponent) == 0)
    
        
    }
    
    @Test("A completed match rejects more points")
    func completedMatchRejectsMorePoints() {
        
        let match = NewMatchDraft().makeMatch()
        let viewModel = MatchViewModel(match: match)
        
        // 4 points for game, 6 games for set
        for _ in 1...4 * 6 * 2 {
            viewModel.addPoint(.a)
//            viewModel.addPoint(.b)
        }
        
        #expect(viewModel.points(for: .a) == 0)
        #expect(viewModel.points(for: .b) == 0)
        
        #expect(viewModel.games(for: .a) == 0)
        #expect(viewModel.sets(for: .a) == 2)
        
        #expect(viewModel.games(for: .b) == 0)
        #expect(viewModel.sets(for: .b) == 0)
        
        #expect(viewModel.isFinished)
        
        #expect(viewModel.addPoint(.a) == nil)
        
    }
}

@MainActor
@Suite("Undo and Redo Tests")
struct UndoRedoTests {
    @Test("The last point can be undone")
    func lastPointCanBeUndone() {
        
        let match = NewMatchDraft().makeMatch()
        let viewModel = MatchViewModel(match: match)
        
        viewModel.addPoint(.a)
        
        #expect(viewModel.points(for: .a) == 1)
        #expect(viewModel.games(for: .a) == 0)
        #expect(viewModel.sets(for: .a) == 0)
        
        #expect(viewModel.points(for: .b) == 0)
        #expect(viewModel.games(for: .b) == 0)
        #expect(viewModel.sets(for: .b) == 0)
        
        viewModel.undo()
        
        #expect(viewModel.points(for: .a) == 0)
        #expect(viewModel.games(for: .a) == 0)
        #expect(viewModel.sets(for: .a) == 0)
        
        #expect(viewModel.points(for: .b) == 0)
        #expect(viewModel.games(for: .b) == 0)
        #expect(viewModel.sets(for: .b) == 0)
        
    }

    @Test("An undone point can be redone")
    func undonePointCanBeRedone() {
        let match = NewMatchDraft().makeMatch()
        let viewModel = MatchViewModel(match: match)
        
        viewModel.addPoint(.a)
        
        #expect(viewModel.points(for: .a) == 1)
        #expect(viewModel.games(for: .a) == 0)
        #expect(viewModel.sets(for: .a) == 0)
        
        #expect(viewModel.points(for: .b) == 0)
        #expect(viewModel.games(for: .b) == 0)
        #expect(viewModel.sets(for: .b) == 0)
        
        viewModel.undo()
        
        #expect(viewModel.points(for: .a) == 0)
        #expect(viewModel.games(for: .a) == 0)
        #expect(viewModel.sets(for: .a) == 0)
        
        #expect(viewModel.points(for: .b) == 0)
        #expect(viewModel.games(for: .b) == 0)
        #expect(viewModel.sets(for: .b) == 0)
        
        viewModel.redo()
        
        #expect(viewModel.points(for: .a) == 1)
        #expect(viewModel.games(for: .a) == 0)
        #expect(viewModel.sets(for: .a) == 0)
        
        #expect(viewModel.points(for: .b) == 0)
        #expect(viewModel.games(for: .b) == 0)
        #expect(viewModel.sets(for: .b) == 0)
    }

    @Test("Undo reopens a completed game and redo closes it again")
    func undoAndRedoGameWinningPoint() {
        
        let match = NewMatchDraft().makeMatch()
        let viewModel = MatchViewModel(match: match)
        
        for _ in 1...4 {
            viewModel.addPoint(.a)
        }
        
        #expect(viewModel.points(for: .a) == 0)
        #expect(viewModel.games(for: .a) == 1)
        #expect(viewModel.sets(for: .a) == 0)
        
        #expect(viewModel.points(for: .b) == 0)
        #expect(viewModel.games(for: .b) == 0)
        #expect(viewModel.sets(for: .b) == 0)
        
        viewModel.undo()
        
        #expect(viewModel.points(for: .a) == 3)
        #expect(viewModel.games(for: .a) == 0)
        #expect(viewModel.sets(for: .a) == 0)
        
        #expect(viewModel.points(for: .b) == 0)
        #expect(viewModel.games(for: .b) == 0)
        #expect(viewModel.sets(for: .b) == 0)
        
        viewModel.redo()
        
        #expect(viewModel.points(for: .a) == 0)
        #expect(viewModel.games(for: .a) == 1)
        #expect(viewModel.sets(for: .a) == 0)
        
        #expect(viewModel.points(for: .b) == 0)
        #expect(viewModel.games(for: .b) == 0)
        #expect(viewModel.sets(for: .b) == 0)
        
    }

    @Test("Undo reopens a completed set and redo closes it again")
    func undoAndRedoSetWinningPoint() {
        
        let match = NewMatchDraft().makeMatch()
        let viewModel = MatchViewModel(match: match)
        
        for _ in 1...4 * 6 {
            viewModel.addPoint(.a)
        }
        
        #expect(viewModel.points(for: .a) == 0)
        #expect(viewModel.games(for: .a) == 0)
        #expect(viewModel.sets(for: .a) == 1)
        
        #expect(viewModel.points(for: .b) == 0)
        #expect(viewModel.games(for: .b) == 0)
        #expect(viewModel.sets(for: .b) == 0)
        
        viewModel.undo()
        
        #expect(viewModel.points(for: .a) == 3)
        #expect(viewModel.games(for: .a) == 5)
        #expect(viewModel.sets(for: .a) == 0)
        
        #expect(viewModel.points(for: .b) == 0)
        #expect(viewModel.games(for: .b) == 0)
        #expect(viewModel.sets(for: .b) == 0)
        
        viewModel.redo()
        
        #expect(viewModel.points(for: .a) == 0)
        #expect(viewModel.games(for: .a) == 0)
        #expect(viewModel.sets(for: .a) == 1)
        
        #expect(viewModel.points(for: .b) == 0)
        #expect(viewModel.games(for: .b) == 0)
        #expect(viewModel.sets(for: .b) == 0)
        
    }

    @Test("Scoring a new point after undo clears redo")
    func scoringAfterUndoClearsRedo() {
        
        let match = NewMatchDraft().makeMatch()
        let viewModel = MatchViewModel(match: match)
        
        viewModel.addPoint(.a)
        
        #expect(viewModel.points(for: .a) == 1)
        #expect(viewModel.games(for: .a) == 0)
        #expect(viewModel.sets(for: .a) == 0)
        
        #expect(viewModel.points(for: .b) == 0)
        #expect(viewModel.games(for: .b) == 0)
        #expect(viewModel.sets(for: .b) == 0)
        
        viewModel.undo()
        
        #expect(viewModel.points(for: .a) == 0)
        #expect(viewModel.games(for: .a) == 0)
        #expect(viewModel.sets(for: .a) == 0)
        
        #expect(viewModel.points(for: .b) == 0)
        #expect(viewModel.games(for: .b) == 0)
        #expect(viewModel.sets(for: .b) == 0)
        
        viewModel.addPoint(.a)
        
        #expect(viewModel.points(for: .a) == 1)
        #expect(viewModel.games(for: .a) == 0)
        #expect(viewModel.sets(for: .a) == 0)
        
        #expect(viewModel.points(for: .b) == 0)
        #expect(viewModel.games(for: .b) == 0)
        #expect(viewModel.sets(for: .b) == 0)
        
        viewModel.redo()
        
        #expect(viewModel.points(for: .a) == 1)
        #expect(viewModel.games(for: .a) == 0)
        #expect(viewModel.sets(for: .a) == 0)
        
        #expect(viewModel.points(for: .b) == 0)
        #expect(viewModel.games(for: .b) == 0)
        #expect(viewModel.sets(for: .b) == 0)
        
    }
}
