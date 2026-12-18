//
//  TestAppRouter.swift
//  TenisScore
//
//  Created by Igor Carrasco on 09/12/26.
//

import Testing
import SwiftUI
@testable import LoveTennis

struct TestAppRouter {
    
    @Test("Router starts with empty navigation state")
    func testRouterInitialState() {
        let router = AppRouter()

        #expect(router.path.count == 0)
        #expect(router.currentSheet == nil)
    }

    @Test("Add new route to path")
    func testPushNewRouteToPath() {
        let router = AppRouter()
        #expect(router.path.count == 0)
        let route: Route = .homeScreen
        router.push(route)
        #expect(router.path.count == 1)
    }
    
    //@MainActor
    @Test("Remove last route from path")
    func testPopLastRoute() {
        
        let match = Match(teamA: ["play1", "play2"], teamB: ["play3", "play4"], rules: MatchRules(bestOf: .three, usesTieBreak: true, firstServer: .a))
        
        let router = AppRouter()
        router.push(.endStageView(match: match, result: StageResult(stage: .match, winner: .a)))
        router.push(.homeScreen)
        router.push(.endStageView(match: match, result: StageResult(stage: .match, winner: .a)))
        router.pop()
        #expect(router.path.last == .homeScreen)
    }
    
    @Test("Clean path routes")
    func testPopAll() throws {
        
        let match = Match(teamA: ["play1", "play2"], teamB: ["play3", "play4"], rules: MatchRules(bestOf: .three, usesTieBreak: true, firstServer: .a))
        
        let router = AppRouter()
        router.push(.homeScreen)
        router.push(.endStageView(match: match, result: StageResult(stage: .match, winner: .a)))
        router.push(.newMatchView)
        router.push(.matchView(match: match))
        
        router.popAll()
        
        #expect(router.path.count == 0)
    }
    
    @MainActor
    @Test("Show sheet")
    func testShowSheet() {
        let router = AppRouter()
        router.showSheet(.newMatchView)
        #expect(router.currentSheet == .newMatchView)
    }
    
    @Test("Close sheet")
    func testCloseSheet() {
        let router = AppRouter()
        router.showSheet(.newMatchView)
        
        router.closeSheet()
        #expect(router.currentSheet == nil)
    }
}
