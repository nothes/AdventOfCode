//
//  day9.swift
//  AOC2026
//
//  Created by Rachael Worthington on 12/12/26.
//

import Foundation

func day9() {
    let boardTxt = readInput(forDay: 9)
    var board: [[BoardSegment]] = []
    let boardRows = boardTxt.split(separator: "\n").map { line in
        String(line)
    }

    let yCount = boardRows.count

    for y in 0..<yCount {
        var boardRow: [BoardSegment] = []
        var x = 0
        for char in boardRows[y] {
            boardRow.append(BoardSegment(position: (x, y), trace: Trace(rawValue: String(char))!))
            x += 1
        }
        board.append(boardRow)
    }

//    part91(board: board)
    part92(board: board)
}

func part91(board: [[BoardSegment]]) {
    // step 1: figure out what else we can fill in.
    var currentUnknownTraces = 0
    let xCount = board.first!.count
    let yCount = board.count

    for y in 0..<yCount {
        for x in 0..<xCount {
            let segment = board[y][x]
            if segment.trace == .unknown {
                // we know this because info found in a prior pass may tell us more, so we have to know when we can stop looping the board.
                currentUnknownTraces += 1
            }
        }
    }

    var thisLoopUnknownTraces = currentUnknownTraces
    repeat {
        currentUnknownTraces = thisLoopUnknownTraces
        thisLoopUnknownTraces = 0
        for y in 0..<yCount {
            for x in 0..<xCount {
                let segment = board[y][x]

                if segment.trace != .unknown {
                    continue
                }
                var fixed = false
                var above: BoardSegment? = nil
                var below: BoardSegment? = nil
                var left: BoardSegment? = nil
                var right: BoardSegment? = nil

                if y - 1 >= 0 {
                    above = board[y-1][x]
                }
                if y + 1 < yCount {
                    below = board[y+1][x]
                }
                if x - 1 >= 0 {
                    left = board[y][x-1]
                }
                if x + 1 < xCount {
                    right = board[y][x+1]
                }

                // we know we can fill in any shape with only 2 open sides
                // a side is open if it has a trace pointing into it, or is unknown
                let leftOpen = left != nil && (left?.trace == .downRight || left?.trace == .upRight || left?.trace == .horizontal || left?.trace == .unknown)
                let rightOpen = right != nil && (right?.trace == .downLeft || right?.trace == .upLeft || right?.trace == .horizontal || right?.trace == .unknown)
                let belowOpen = below != nil && (below?.trace == .upLeft || below?.trace == .upRight || below?.trace == .vertical || below?.trace == .unknown)
                let aboveOpen = above != nil && (above?.trace == .downLeft || above?.trace == .downRight || above?.trace == .vertical || above?.trace == .unknown)

                switch (leftOpen, rightOpen, belowOpen, aboveOpen) {
                case (true, true, false, false):// left and right mean we're a dash
                    segment.trace = .horizontal
                    fixed = true
                case (true, false, true, false): // left and down mean 7
                    segment.trace = .downLeft
                    fixed = true
                case (true, false, false, true): //left and up mean J
                    segment.trace = .upLeft
                    fixed = true
                case (false, true, true, false): // F
                    segment.trace = .downRight
                    fixed = true
                case (false, true, false, true): // L
                    segment.trace = .upRight
                    fixed = true
                case (false, false, true, true): // |
                    segment.trace = .vertical
                    fixed = true
                default:
                    // can't figure it out from the info we have.
                    print("Still lookin'")
                }

                // however, we can also fill in any unknown that has 2 traces directed into a segment
                let traceFromLeft = left != nil && (left?.trace == .downRight || left?.trace == .upRight || left?.trace == .horizontal)
                let traceFromRight = right != nil && (right?.trace == .downLeft || right?.trace == .upLeft || right?.trace == .horizontal)
                let traceFromBelow = below != nil && (below?.trace == .upLeft || below?.trace == .upRight || below?.trace == .vertical)
                let traceFromAbove = above != nil && (above?.trace == .downLeft || above?.trace == .downRight || above?.trace == .vertical)

                switch (traceFromLeft, traceFromRight, traceFromBelow, traceFromAbove) {
                case (true, true, false, false):// left and right mean we're a dash
                    segment.trace = .horizontal
                    fixed = true
                case (true, false, true, false): // left and down mean 7
                    segment.trace = .downLeft
                    fixed = true
                case (true, false, false, true): //left and up mean J
                    segment.trace = .upLeft
                    fixed = true
                case (false, true, true, false): // F
                    segment.trace = .downRight
                    fixed = true
                case (false, true, false, true): // L
                    segment.trace = .upRight
                    fixed = true
                case (false, false, true, true): // |
                    segment.trace = .vertical
                    fixed = true
                default:
                    // can't figure it out from the info we have.
                    print("...")
                }
                if fixed != true {
                    thisLoopUnknownTraces += 1
                }

            }
        }
//        print(board)
//        print("currentUnknown: \(currentUnknownTraces)")
//        print("thisLoopUnknown: \(thisLoopUnknownTraces)")
    } while currentUnknownTraces != thisLoopUnknownTraces

    print("total time: \(boardPrintTime(board: board))")
}

func part92(board: [[BoardSegment]]) {
    // step 1: figure out what else we can fill in.
    var currentUnknownTraces = 0
    let xCount = board.first!.count
    let yCount = board.count

    for y in 0..<yCount {
        for x in 0..<xCount {
            let segment = board[y][x]
            if segment.trace == .unknown {
                // we know this because info found in a prior pass may tell us more, so we have to know when we can stop looping the board.
                currentUnknownTraces += 1
            }
        }
    }

    var thisLoopUnknownTraces = currentUnknownTraces
    repeat {
        currentUnknownTraces = thisLoopUnknownTraces
        thisLoopUnknownTraces = 0
        for y in 0..<yCount {
            for x in 0..<xCount {
                let segment = board[y][x]

                if segment.trace != .unknown {
                    continue
                }
                var fixed = false
                var above: BoardSegment? = nil
                var below: BoardSegment? = nil
                var left: BoardSegment? = nil
                var right: BoardSegment? = nil

                if y - 1 >= 0 {
                    above = board[y-1][x]
                } else {
                    segment.impossibleTraces.formUnion([Trace.upLeft, .upRight, .vertical])
                }
                if y + 1 < yCount {
                    below = board[y+1][x]
                } else {
                    segment.impossibleTraces.formUnion([Trace.downLeft, .downRight, .vertical])
                }
                if x - 1 >= 0 {
                    left = board[y][x-1]
                } else {
                    segment.impossibleTraces.formUnion([.upLeft, .downLeft, .horizontal])
                }
                if x + 1 < xCount {
                    right = board[y][x+1]
                } else {
                    segment.impossibleTraces.formUnion([.downRight, .upRight, .horizontal])
                }

                // we know we can fill in any shape with only 2 open sides
                // a side is open if it has a trace pointing into it, or is unknown
                let leftOpen = left != nil && (left?.trace == .downRight || left?.trace == .upRight || left?.trace == .horizontal || left?.trace == .unknown)
                let rightOpen = right != nil && (right?.trace == .downLeft || right?.trace == .upLeft || right?.trace == .horizontal || right?.trace == .unknown)
                let belowOpen = below != nil && (below?.trace == .upLeft || below?.trace == .upRight || below?.trace == .vertical || below?.trace == .unknown)
                let aboveOpen = above != nil && (above?.trace == .downLeft || above?.trace == .downRight || above?.trace == .vertical || above?.trace == .unknown)

                switch (leftOpen, rightOpen, belowOpen, aboveOpen) {
                case (true, true, false, false):// left and right mean we're a dash
                    segment.trace = .horizontal
                    fixed = true
                case (true, false, true, false): // left and down mean 7
                    segment.trace = .downLeft
                    fixed = true
                case (true, false, false, true): //left and up mean J
                    segment.trace = .upLeft
                    fixed = true
                case (false, true, true, false): // F
                    segment.trace = .downRight
                    fixed = true
                case (false, true, false, true): // L
                    segment.trace = .upRight
                    fixed = true
                case (false, false, true, true): // |
                    segment.trace = .vertical
                    fixed = true
                default:
                    // can't figure it out from the info we have.
                    print("Still lookin'")
                }

                // however, we can also fill in any unknown that has 2 traces directed into a segment
                let traceFromLeft = left != nil && (left?.trace == .downRight || left?.trace == .upRight || left?.trace == .horizontal)
                let traceFromRight = right != nil && (right?.trace == .downLeft || right?.trace == .upLeft || right?.trace == .horizontal)
                let traceFromBelow = below != nil && (below?.trace == .upLeft || below?.trace == .upRight || below?.trace == .vertical)
                let traceFromAbove = above != nil && (above?.trace == .downLeft || above?.trace == .downRight || above?.trace == .vertical)

                switch (traceFromLeft, traceFromRight, traceFromBelow, traceFromAbove) {
                case (true, true, false, false):// left and right mean we're a dash
                    segment.trace = .horizontal
                    fixed = true
                case (true, false, true, false): // left and down mean 7
                    segment.trace = .downLeft
                    fixed = true
                case (true, false, false, true): //left and up mean J
                    segment.trace = .upLeft
                    fixed = true
                case (false, true, true, false): // F
                    segment.trace = .downRight
                    fixed = true
                case (false, true, false, true): // L
                    segment.trace = .upRight
                    fixed = true
                case (false, false, true, true): // |
                    segment.trace = .vertical
                    fixed = true
                default:
                    // can't figure it out from the info we have.
                    print("...")
                }

                // lets eliminate any neighbors who already have traces that aren't us
                if let left {
                    if left.trace == .vertical || left.trace == .upLeft || left.trace == .downLeft { // if my leftmost neighbor can't connext to it's right (my left), we xan't connext there
                        segment.impossibleTraces.formUnion([.upLeft, .downLeft, .horizontal])
                    }
                }
                if let right {
                    if right.trace == .vertical || right.trace == .upRight || right.trace == .downRight {
                        segment.impossibleTraces.formUnion([.upRight, .downRight, .horizontal])
                    }
                }
                if let above {
                    if above.trace == .horizontal || above.trace == .upRight || above.trace == .upLeft {
                        segment.impossibleTraces.formUnion([.upLeft, .upRight, .vertical])
                    }
                }
                if let below {
                    if below.trace == .horizontal || below.trace == .downRight || below.trace == .downLeft {
                        segment.impossibleTraces.formUnion([.downLeft, .downRight, .vertical])
                    }
                }

                print("\(segment.position) cannot be \(segment.impossibleTraces)")
                if segment.impossibleTraces.count == 5 {
                    segment.trace = Trace.all().subtracting(segment.impossibleTraces).first!
                    fixed = true
                }
                if fixed != true {
                    thisLoopUnknownTraces += 1
                }
            }
        }
    } while currentUnknownTraces != thisLoopUnknownTraces
    print(board)

    // time to start guessing!
    // make an external function & do a tree-wise walk on potential answers, till you find a successful board?
    print("total time: \(boardPrintTime(board: board))")
}

enum Trace: String {
    case vertical = "|"
    case horizontal = "-"
    case upLeft = "J"
    case upRight = "L"
    case downLeft = "7"
    case downRight = "F"
    case blockage = "#"
    case unknown = "."

    func printTime() -> Int {
        switch self {
        case .vertical:
            return 2
        case .horizontal:
            return 3
        case .upLeft:
            return 13
        case .upRight:
            return 11
        case .downLeft:
            return 7
        case .downRight:
            return 5
        case .unknown, .blockage:
            return 0
        }
    }

    static func all() -> Set<Trace> {
        Set([.vertical, .horizontal, .upLeft, .upRight, .downLeft, .downRight])
    }
}

class BoardSegment: CustomStringConvertible {
    let position: (x: Int, y: Int)
    var trace: Trace
    var impossibleTraces: Set<Trace>
    var guess: Bool

    init(position: (Int, Int), trace: Trace) {
        self.position = position
        self.trace = trace
        self.impossibleTraces = Set() // 6 total, if 5 are full we know our answer!
        self.guess = false
    }

    func printTime() -> Int {
        let xFactor = 1000
        let yFactor = 1

        var baseFactor = 1
        baseFactor += yFactor * position.y
        baseFactor += xFactor * position.x

        return baseFactor * trace.printTime()
    }

    var description: String {
        return trace.rawValue
    }

}

func boardPrintTime(board: [[BoardSegment]]) -> Int {
    var total = 0
    for row in board {
        for segment in row {
            total += segment.printTime()
        }
    }
    return total
}
