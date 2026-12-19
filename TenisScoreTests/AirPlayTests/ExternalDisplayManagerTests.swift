//
//  ExternalDisplayManagerTests.swift
//  TenisScore
//
//  Created by Leonardo Gonçalves da Silva on 18/12/26.
//
import Testing
@testable import LoveTennis
import Foundation

@MainActor
struct ExternalDisplayManagerTests {
    let sut = ExternalDisplayManager()

    private func makeFixture() -> (match: Match, viewModel: MatchViewModel) {
        let rules = MatchRules(bestOf: .three, usesTieBreak: true, firstServer: .a)
        let match = Match(teamA: ["Leonardo"], teamB: ["Julio"], rules: rules)
        let viewModel = MatchViewModel(match: match)
        return (match, viewModel)
    }

    @Test("It should set the correct view model")
    func registerViewModel() {
        let (match, viewModel) = makeFixture()

        sut.registerMatchViewModel(viewModel)
        sut.sync(with: .matchView(match: match))

        if case .match(let matchViewModel) = sut.screen {
            #expect(matchViewModel === viewModel)
        } else {
            Issue.record("expected match, but got \(sut.screen)")
        }
    }

    @Test("It should update screen on register view model")
    func updatingScreen() {
        let (match, viewModel) = makeFixture()

        sut.sync(with: .matchView(match: match))
        guard case .waiting = sut.screen else {
            Issue.record("expected waiting before registering viewModel, but got \(sut.screen)")
            return
        }

        sut.registerMatchViewModel(viewModel)

        if case .match(let matchViewModel) = sut.screen {
            #expect(matchViewModel === viewModel)
        } else {
            Issue.record("expected match, but got \(sut.screen)")
        }
    }
    
    @Test("The initial screen should be the waiting screen")
    func initialScreen() {
        guard case .waiting = sut.screen else {
            Issue.record("expected initial screen to be waiting, but got \(sut.screen)")
            return
        }
        #expect(sut.isCustomDisplayEnabled == true)
    }

    @Test("It should show endStage reusing active view model when a game or set ends",
          arguments: [StageResult.Stage.game(number: 1), .set(number: 1)])
    func endStageReusesActiveViewModel(stage: StageResult.Stage) {
        let (match, viewModel) = makeFixture()
        let expectedResult = StageResult(stage: stage, winner: .a)
        sut.registerMatchViewModel(viewModel)
        sut.sync(with: .endStageView(match: match, result: expectedResult))
        
        if case .endStage(let vm, let result) = sut.screen {
            #expect(vm === viewModel)
            #expect(result == expectedResult)
        } else {
            Issue.record("expected endStage, but got \(sut.screen)")
        }
    }

    @Test("It should show matchFinished when the match ends")
    func matchFinishedOnMatchEnd() {
        let (match, viewModel) = makeFixture()
        let expectedResult = StageResult(stage: .match, winner: .a)
        sut.registerMatchViewModel(viewModel)
        sut.sync(with: .endStageView(match: match, result: expectedResult))
        
        if case .matchFinished(let vm, let result) = sut.screen {
            #expect(vm === viewModel)
            #expect(result == expectedResult)
        } else {
            Issue.record("expected matchFinished, but got \(sut.screen)")
        }
        
    }

    @Test("It should create a fallback view model on endStage when none is registered")
    func endStageCreatesFallbackViewModel() {
        let (match, _) = makeFixture()
        let expectedResult = StageResult(stage: .set(number: 1), winner: .a)
        sut.sync(with: .endStageView(match: match, result: expectedResult))
        if case .endStage(let vm, let result) = sut.screen {
            #expect(vm.match === match)
            #expect(result == expectedResult)
        } else {
            Issue.record("expected endStage, but got \(sut.screen)")
        }
        
    }

    @Test("It should stay waiting when syncing a cancelled match")
    func cancelledMatchStaysWaiting() {
        let (match, viewModel) = makeFixture()
        sut.registerMatchViewModel(viewModel)
        match.isCancelled = true
        sut.sync(with: .matchView(match: match))
        guard case .waiting = sut.screen else {
            Issue.record("expected waiting, but got \(sut.screen)")
            return
        }
    }

    @Test("It should return to waiting and clear active view model when leaving match route")
    func leavingMatchClearsActiveViewModel() {
        let (match, viewModel) = makeFixture()
        sut.registerMatchViewModel(viewModel)
        sut.sync(with: .matchView(match: match))
        guard case .waiting = sut.screen else {
            Issue.record("expected waiting, but got \(sut.screen)")
            return
        }
        
        sut.sync(with: .homeScreen)
        
        sut.sync(with: .matchView(match: match))
        guard case .waiting = sut.screen else {
            Issue.record("expected waiting, but got \(sut.screen)")
            return
        }
    }

    @Test("It should stay waiting when syncing a different match than the registered view model")
    func differentMatchStaysWaiting() {
        let (_, viewModelA) = makeFixture()
        let (matchB, _) = makeFixture()
        
        sut.registerMatchViewModel(viewModelA)
        sut.sync(with: .matchView(match: matchB))
        guard case .waiting = sut.screen else {
            Issue.record("expected waiting, but got \(sut.screen)")
            return
        }
    }
}
