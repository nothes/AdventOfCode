//
//  Helpers.swift
//  AOC-2025
//
//  Created by Rachael Worthington on 12/3/25.
//

import Foundation

func printGrid(grid: [[String]]) {
    for y in 0 ..< grid.count {
        var displayString = ""
        for x in 0..<grid[0].count {
            displayString.append(grid[y][x])
        }
        print(displayString)
    }
}
