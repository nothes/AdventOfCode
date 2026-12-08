//
//  main.swift
//  AOC2026
//
//  Created by Rachael Worthington on 11/30/26.
//

import Foundation

day7()

func readInput(forDay day: Int) -> String {
    let path = "/Users/rachael/Documents/AoC-remote/2026/AOC2026/AOC2026/Day \(day)/input.txt"
    do {
        let text = try String(contentsOfFile: path, encoding: .utf8)
        return text
    } catch {
        print(error.localizedDescription)
    }
    return ""
}

