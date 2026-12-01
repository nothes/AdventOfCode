//
//  File.swift
//  AOC2026
//
//  Created by Rachael Worthington on 11/30/26.
//

import Foundation

func day1() {
    part2()
}

func part1() {
    let input = readInput(forDay: 1)

    let ids = input.split(separator: "\n")
    var frequencyDict: Dictionary<Int,Int> = [:]
    for id in ids {
        let idVal = Int(String(id)) ?? 0
        frequencyDict[idVal] = (frequencyDict[idVal] ?? 0) + 1
    }
    print(frequencyDict)
    var sortedList = frequencyDict.map { (key: Int, value: Int) in
        return (key, value)
    }
    sortedList = sortedList.sorted {
        $0.1 > $1.1
    }
    print(sortedList[0])
    print(sortedList[1])
    print(sortedList[2])

    print("total: \(sortedList[0].0 * sortedList[1].0 * sortedList[2].0)")
}

func part2() {
    let input = readInput(forDay: 1)

    let ids = input.split(separator: "\n")
    var frequencyDict: Dictionary<Int,Int> = [:]
    for id in ids {
        let idVal = Int(String(id)) ?? 0
        frequencyDict[idVal] = (frequencyDict[idVal] ?? 0) + 1
    }
    print(frequencyDict)
    var sortedList = frequencyDict.map { (key: Int, value: Int) in
        return (key, value)
    }
    sortedList = sortedList.sorted {
        $0.1 < $1.1
    }
    print(sortedList[0])
    print(sortedList[1])
    print(sortedList[2])

    print("total: \(sortedList[0].0 * sortedList[1].0 * sortedList[2].0)")
}
