//
//  PlayersGridView.swift
//  Blind
//
//  Created by Alex on 2/25/26.
//

import SwiftUI
import SwiftData

struct PlayersGridView: View {
    var tournamentModel: TournamentViewModel
    var tournament: Tournament { tournamentModel.tournament }

    init(_ tournamentModel: TournamentViewModel) {
        self.tournamentModel = tournamentModel
        tournamentModel.setupGrades()
    }
    
    var columns: [String] {
        (1...(tournament.playerScore.first?.score.count ?? 4)).map { "\($0)" } + ["Итог"]
    }
    var playerScoreSortedByName: [PlayerScore] { tournament.playerScoreSortedByName }
    
    var gridColumns: [GridItem] {
        // first column wider for name
        [GridItem(.flexible(), spacing: 0, alignment: .leading)] +
        Array(repeating: GridItem(.fixed(20), spacing: 0, alignment: .leading), count: columns.count - 1) +
        [GridItem(.fixed(80), spacing: 0, alignment: .leading)]
    }
    
    var strongGroup: [PlayerScore]? { tournament.isFirstMatchPlayed && tournament.plays.count > 0 ?
        Array(tournament.playerScoreSortedByTotal[0 ..< tournament.playerScore.count / 2]) : nil
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            GeometryReader { geo in
                let rowCount = playerScoreSortedByName.count + 1
                let rowHeight = CGFloat(Int(geo.size.height / CGFloat(rowCount))) - 1
                VStack(spacing: 0) {
                    ForEach(0..<rowCount, id: \.self) { row in
                        Color(row == 0 ? .gray.opacity(0.15) : row.isMultiple(of: 2) ? .blue.opacity(0.08) : .clear)
                            .frame(height: rowHeight)
                    }
                }
            }
            LazyVGrid(columns: gridColumns, spacing: 0) {
                headerCell("Игрок")
                ForEach(columns, id: \.self) { headerCell($0) }
                ForEach(playerScoreSortedByName) { playerScore in
                    let isStrong = strongGroup?.contains(playerScore) ?? false
                    cell(playerScore.player.name, bold: isStrong)
                    ForEach(Array(playerScore.score.enumerated()), id:\.offset) { index, score in
                        cell(String(score))
                            .id("\(playerScore.player.name)-\(index)")
                    }
                    totalCell(playerScore)
                }
            }
        }
    }

//    var body: some View {
//        Grid(horizontalSpacing: 0, verticalSpacing: 0) {
//            ForEach(Array(playerScoreSortedByName.enumerated()), id: \.offset) { rowIndex, playerScore in
//                GridRow {
//                    let isStrong = strongGroup?.contains(playerScore) ?? false
//                    cell(playerScore.player.name, bold: isStrong)
//                    ForEach(Array(playerScore.score.enumerated()), id:\.offset) { index, score in
//                        cell(String(score))
//                            .id("\(playerScore.player.name)-\(index)")
//                    }
//                    totalCell(playerScore)
//                }
//                .background(
//                    rowIndex.isMultiple(of: 2)
//                        ? Color.blue.opacity(0.1)
//                        : Color.white
//                )
//            }
//        }
//        .padding(.horizontal, 16)
//    }
    
    func headerCell(_ text: String) -> some View {
        Text(text)
            .fontWeight(.semibold)
            .padding(.trailing, 4)
            .padding(.vertical, 2)
            .frame(alignment: .leading)
//            .background(Color.gray.opacity(0.15))
    }
    
    func cell(_ text: String, bold: Bool = false) -> some View {
        return Text(text)
        //.font(.subheadline)
            .fontWeight(bold ? .semibold : .regular)
            .foregroundStyle(.primary)
            .padding(.trailing, 4)
            .padding(.vertical, 2)
            .frame(minWidth: 30, alignment: .leading)
    }
    
    func totalCell(_ playerScore: PlayerScore) -> some View {
        let grade = tournamentModel.playerGrade(playerScore)
        return HStack {
            Text("\(playerScore.total)")
                .fontWeight(.semibold)
                .foregroundStyle(.blue)
                .padding(.horizontal, 4)
                .padding(.vertical, 2)
                .frame(minWidth: grade != nil ? 20 : 50, alignment: .leading)
            if let grade {
                Spacer()
                Text(grade)
                    .fontWeight(.semibold)
                    .foregroundStyle(.red)
                    .padding(.horizontal, 4)
                    .padding(.vertical, 2)
                    .frame(alignment: .trailing)
            }
        }
    }
}

#Preview {
    PlayersGridView(mockTournament(playerCount: 12, modelContext: Blind.modelContainer(isStoredInMemoryOnly: true).mainContext))
}
