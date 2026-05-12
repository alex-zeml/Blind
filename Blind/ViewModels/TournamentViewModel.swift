//
//  TournamentViewModel.swift
//  Blind
//
//  Created by Alex on 3/13/26.
//

import Foundation
import SwiftData
internal import Combine
import SwiftUI

@MainActor
class TournamentViewModel: ObservableObject, Equatable, Hashable {
    private let modelContext: ModelContext

    let tournament: Tournament
    
    // Navigation callbacks
    var onEditPlay: ((Play) -> Void)?
    
    init(_ tournament: Tournament, _ modelContext: ModelContext) {
        self.tournament = tournament
        self.modelContext = modelContext
    }
    
    func addPlayers(players: Set<Player>) {
        players.forEach { tournament.playerScore.append(PlayerScore(player: $0)) }
        SignPoster(logger: .data).measure(try? modelContext.save(), name: "Adding players")
    }

    func addPlay() {
        let playersSorted = (
            tournament.plays.count == 0 || tournament.combineDoubles == .byRating ?
                tournament.playerScoreSortedByRating :
                tournament.playerScoreSortedByTotal
        ).map { $0.player }
        let strongGroup = playersSorted[0 ..< playersSorted.count / 2]
        var weakGroup = Array(playersSorted[playersSorted.count / 2 ..< playersSorted.count])
        
        var teams: [Team] = []
        strongGroup.forEach { strongPlayer in
            let i = Int.random(in: 0..<weakGroup.count)
            let weakPlayer = weakGroup.remove(at: i)
            var team = Team(players: [strongPlayer, weakPlayer])
            
            //check prev teams
            let prevTeams = tournament.plays.flatMap { $0.courts.flatMap { $0.teams } }
            if weakGroup.count > 0, let _ = prevTeams.first(where: { Set($0.players) == Set(team.players) }) {
                let i = Int.random(in: 0..<weakGroup.count)
                let weakPlayer2 = weakGroup.remove(at: i)
                weakGroup.append(weakPlayer)
                team = Team(players: [strongPlayer, weakPlayer2])
            }
            
            teams.append(team)
        }
        var courts: [Court] = []
        let teams1 = teams[0..<teams.count / 2]
        var teams2 = Array(teams[teams.count / 2 ..< teams.count])
        teams1.forEach { team1 in
            let i = Int.random(in: 0..<teams2.count)
            let team2 = teams2.remove(at: i)
            let court = Court(teams: [team1, team2])
            courts.append(court)
        }
        let play = Play(courts: courts)
        tournament.plays.append(play)
        
        if (tournament.plays.count > 4) {
            tournament.playerScore.forEach({ $0.score.append(0) })
        }

        SignPoster(logger: .data).measure(try? modelContext.save(), name: "Adding play")
    }
    
    func deletePlay(_ playNum: Int) {
        let play = tournament.plays[playNum]
        
        for playerScore in tournament.playerScore {
            playerScore.score[playNum] = 0
        }
        
        if tournament.plays.count > 4 {
            for playerScore in tournament.playerScore {
                playerScore.score.remove(at: playNum)
            }
        }
        
        modelContext.delete(play)

        SignPoster(logger: .data).measure(try? modelContext.save(), name: "Deleting play")
    }
    
    private var gold: Int?
    private var silver: Int?
    private var bronze: Int?
    private var goldCount: Int?
    private var silverCount: Int?
    private var bronzeCount: Int?

    func setupGrades() {
        guard tournament.plays.count >= 3,
              tournament.playerScore.filter({ $0.score[tournament.plays.count - 1] == 0 }).count != tournament.playerScore.count else {
            gold = nil
            goldCount = nil
            silver = nil
            silverCount = nil
            bronze = nil
            bronzeCount = nil
            return
        }
        gold = tournament.playerScoreSortedByTotal.first?.total
        goldCount = tournament.playerScore.filter() { $0.total == gold }.count
        guard let gold, goldCount ?? 0 < 3 else {
            silver = nil
            silverCount = nil
            bronze = nil
            bronzeCount = nil
            return
        }
        silver = tournament.playerScoreSortedByTotal.filter({ $0.total < gold }).first?.total
        silverCount = tournament.playerScore.filter() { $0.total == silver }.count
        guard let silver, (goldCount ?? 0) + (silverCount ?? 0) < 3 else {
            bronze = nil
            bronzeCount = nil
            return
        }
        bronze = tournament.playerScoreSortedByTotal.filter({ $0.total < silver }).first?.total
        bronzeCount = tournament.playerScore.filter() { $0.total == bronze }.count
    }
    
    func playerGrade(_ playerScore: PlayerScore) -> String? {
        switch playerScore.total {
        case gold:
            switch goldCount {
            case 1: return "1"
            default: return "1-\(goldCount ?? 0)"
        }
        case silver:
            let silverAdjusted = 2 + ((goldCount ?? 0) - 1)
            switch silverCount {
            case 1: return "\(silverAdjusted)"
            default: return "\(silverAdjusted)-\((goldCount ?? 0) + (silverCount ?? 0))"
            }
        case bronze:
            switch bronzeCount {
            case 1: return "3"
            default: return "3-\((goldCount ?? 0) + (silverCount ?? 0) + 2)"
            }
        default: return nil
        }
    }
    
    // MARK: - Equatable
    static func == (lhs: TournamentViewModel, rhs: TournamentViewModel) -> Bool {
        lhs.tournament.persistentModelID == rhs.tournament.persistentModelID
    }
    
    // MARK: - Hashable
    func hash(into hasher: inout Hasher) {
        hasher.combine(tournament.persistentModelID)
    }
}
