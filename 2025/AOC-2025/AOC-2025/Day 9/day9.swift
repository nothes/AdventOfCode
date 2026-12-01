//
//  day9.swift
//  AOC-2025
//
//  Created by Rachael Worthington on 12/8/25.
//

import Foundation

func day9() {
    let input = readInput(forDay: 9)
    let coords = input.split(separator: "\n")
    
    var tiles: [(x: Int, y: Int)] = []
    
    for coord in coords {
        let tileLoc = coord.split(separator: ",")
        tiles.append((x: Int(tileLoc[0])!, y: Int(tileLoc[1])!))
    }
    
    part2(tiles: tiles)
}

func part1(tiles: [(x: Int, y: Int)]) {
    //largest rect for any combination of these coords.
    var rectSizes: [Int:(Int, Int)] = [:]// size -> index of 1 rect, index of 2nd rect
    for tile1Index in 0..<tiles.count-1 {
        for tile2Index in tile1Index+1..<tiles.count {
            let tile1 = tiles[tile1Index]
            let tile2 = tiles[tile2Index]
            let xDimension = abs(tile1.x - tile2.x) + 1
            let yDimension = abs(tile1.y - tile2.y) + 1
            rectSizes[xDimension*yDimension] = (tile1Index, tile2Index)
//            print("1: (\(tile1.x), \(tile1.y)) 2: (\(tile2.x), \(tile2.y)), xDist = \(xDimension), yDist = \(yDimension), area = \(xDimension*yDimension)")
        }
    } 
    
    print("largest rect is \(rectSizes.keys.sorted().reversed().first!)")
}

func part2(tiles: [(x: Int, y: Int)]) {
    // so, what i need to do, is to figure out hte largest rect described by 2 red tiles, whose interior is also inside the overall shape drawn by the red tiles.
    
    var largestXValue = 0
    var largestYValue = 0
    //largest rect for any combination of these coords.
    var rectSizes: [Int:(Int, Int)] = [:]// size -> index of 1 rect, index of 2nd rect
    for tile1Index in 0..<tiles.count-1 {
        for tile2Index in tile1Index+1..<tiles.count {
            let tile1 = tiles[tile1Index]
            let tile2 = tiles[tile2Index]
            let xDimension = abs(tile1.x - tile2.x) + 1
            let yDimension = abs(tile1.y - tile2.y) + 1
            rectSizes[xDimension*yDimension] = (tile1Index, tile2Index)
//            print("1: (\(tile1.x), \(tile1.y)) 2: (\(tile2.x), \(tile2.y)), xDist = \(xDimension), yDist = \(yDimension), area = \(xDimension*yDimension)")
            largestXValue = max(largestXValue, tile1.x)
            largestXValue = max(largestXValue, tile2.x)
            largestYValue = max(largestYValue, tile1.y)
            largestYValue = max(largestYValue, tile2.y)
        }
    }
    
    // lets make a map
    var floor: [[Bool]] = []
    for _ in 0...largestYValue+1 {
        let floorRow = Array(repeating: false, count: largestXValue+1)
        floor.append(floorRow)
    }
    
    var lastTile = tiles.last!
    
    for tile in tiles {
        floor[tile.y][tile.x] = true 
        if tile.x == lastTile.x { // up and down connect
            // every tile between lastTile & tile, on the Y dimension, is valid
            for y in min(tile.y, lastTile.y)...max(tile.y, lastTile.y) {
                floor[y][tile.x] = true
            }
        } else { // left-right connect
            for x in min(tile.x, lastTile.x)...max(tile.x, lastTile.x) {
                floor[tile.y][x] = true
            }
        }
        lastTile = tile
    }
    
    var firstR: Int? = nil
    var lastR: Int? = nil
    
    for y in 0..<floor.count {
        let floorRow = floor[y]
        firstR = floorRow.firstIndex(of: true)
        lastR = floorRow.lastIndex(of: true)
        
        if let lastR, let firstR, lastR - firstR > 0 {
            for x in firstR...lastR {
                floor[y][x] = true
            }
        }
    }
    
//    printGrid(grid: floor)

//    ok, we have the floor fully described, lets check our rects from largest to smallest against it:
    let keys = rectSizes.keys.sorted().reversed().map({ size in
        Int(size)
    })
    
    for key in keys {
        var valid = true
        let corners = rectSizes[key]!
        let corner1 = tiles[corners.0]
        let corner2 = tiles[corners.1]
        
        for y in min(corner1.y, corner2.y)...max(corner1.y, corner2.y) {
            for x in min(corner1.x, corner2.x)...max(corner1.x, corner2.x) {
                if floor[y][x] != true {
                    valid = false
                }
            }
            if valid == false {
                break
            }
        }
        if valid {
            print("biggest rect: \(key)")
            return
        }      
    }
}
