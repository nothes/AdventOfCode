//
//  day2.swift
//  AOC2026
//
//  Created by Rachael Worthington on 12/1/26.
//

import Foundation

func day2() {
//    part21()
    part22()
}

//day 2, part 1
func part21() {
    let program = readInput(forDay: 2)
    var total = 0
    var distances: Array<Array<Int>> = Array(repeating: Array(repeating: 0, count: 6), count: 6)
    // the print is ROYGBV, we always start at R.
    for start in 0..<6 {
        for end in 0..<6 {
            if end == start {
                distances[start][end] = 6
            } else if end > start {
                distances[start][end] = end - start
            } else {
                distances[start][end] = 6 + (end - start)
            }
        }
    }
    var start = 0
    var end = 0
    for char in program {
        switch char {
        case "r":
            end = 0
        case "o":
            end = 1
        case "y":
            end = 2
        case "g":
            end = 3
        case "b":
            end = 4
        case "v":
            end = 5
        default:
            print(total)
            return
        }

        print("start: \(start), end: \(end), distance \(distances[start][end])")
        total += distances[start][end]
        start = end
    }
}

func part22() {
    let program = readInput(forDay: 2)
    var total = 0
    var distances: Array<Array<Int>> = Array(repeating: Array(repeating: 0, count: 6), count: 6)
    // the print is ROYGBV, we always start at R.
    for start in 0..<6 {
        for end in 0..<6 {
            if end == start {
                distances[start][end] = 6
            } else if end > start {
                distances[start][end] = end - start
            } else {
                distances[start][end] = 6 + (end - start)
            }
        }
    }

    //find frequency of each color
    var colorCounts: Dictionary<Int,Int> = [:]
    for char in program {
        switch char {
        case "r":
            colorCounts[0] = (colorCounts[0] ?? 0) + 1
        case "o":
            colorCounts[1] = (colorCounts[1] ?? 0) + 1
        case "y":
            colorCounts[2] = (colorCounts[2] ?? 0) + 1
        case "g":
            colorCounts[3] = (colorCounts[3] ?? 0) + 1
        case "b":
            colorCounts[4] = (colorCounts[4] ?? 0) + 1
        case "v":
            colorCounts[5] = (colorCounts[5] ?? 0) + 1
        default:
            print(colorCounts)
        }
    }
    var start = 0
    var end = 0

    let order = [0,5,4,3,2,1] // go through the colors backwards, consume them all
    // work
    for color in order {
        end = color
        if let _ = colorCounts[end] {
            while colorCounts[end]! > 0 {
                print("start: \(start), end: \(end), distance \(distances[start][end])")
                total += distances[start][end]
                colorCounts[end]! -= 1
                print("colorCount[\(end)] = \(colorCounts[end]!)")
                      start = end
            }
            start = end
        }
    }
    print(total)
}
