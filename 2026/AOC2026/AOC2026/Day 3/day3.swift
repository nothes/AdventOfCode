//
//  day3.swift
//  AOC2026
//
//  Created by Rachael Worthington on 12/2/26.
//

import Foundation

func day3() {
    var forest: [[Bool]] = []
    let mapString = readInput(forDay: 3).split(separator: "\n")
    for inputRow in mapString {
        var row: [Bool] = []
        for char in inputRow {
            if char == "." {
                row.append(false)
            } else {
                row.append(true)
            }
        }
        forest.append(row)
    }

//    print(forest)
//    part31(forest)
    part32(forest)
}

func part31(_ map: [[Bool]]) { // find the squares
                               // for each tree, check the rest of the trees in the row,
                               // and confirm if there's a tree that distance  below and diagonal,
    var total = 0
    let yCount = map.count
    let xCount = map[0].count

    for x in 0..<xCount {
        for y in 0..<yCount {
            if map[y][x] {
                // check for another further down the row
                if x+1 < xCount {
                    for xprime in x+1..<xCount {
                        if map[y][xprime] {
                            // what's the distance?
                            let dist = xprime - x
                            let yprime = y + dist
                            if yprime < yCount {
                                // other 2 present?
                                if map[yprime][x] && map[yprime][xprime] {
                                    // SQUARE!!
                                    total += 1
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    print(total)
}

func part32(_ map: [[Bool]]) { // find the potentially rotated squares
                               // lets be optimistic about performance...

    // now, instead of using just trees in the same row to be a 2nd possible corner.. any tree to the right, or any below value, can be a possible 2nd corner

    var total = 0
    let yCount = map.count
    let xCount = map[0].count

    for x in 0..<xCount {
        for y in 0..<yCount {
            if map[y][x] {
                // check for another further down the row
                if x+1 < xCount {
                    for xprime in x+1..<xCount {
                        if map[y][xprime] {
                            // what's the distance?
                            let dist = xprime - x
                            let yprime = y + dist
                            if yprime < yCount {
                                // other 2 present?
                                if map[yprime][x] && map[yprime][xprime] {
                                    // SQUARE!!
//                                    print("square of (\(x),\(y)), (\(xprime),\(y)), (\(x),\(yprime)), (\(xprime),\(yprime))")
                                    total += 1
                                }
                            }
                        }
                    }
                    // check for 2nd corners  below.
                    if y+1 < yCount { // only rows below
                        for xbelow in x+1..<xCount { // any x is possible, but if we don't exclude going backwards, we end up with double-counted squares
                            for ybelow in y+1..<yCount {
                                if ybelow == y || xbelow == x {
                                    continue
                                }
                                if map[ybelow][xbelow] {
                                    // what's the distance
                                    let xDelta = xbelow - x
                                    let yDelta = ybelow - y

                                    let xdprime = xbelow + yDelta
                                    let ydprime = ybelow - xDelta
                                    let xtprime = xdprime - xDelta
                                    let ytprime = ydprime - yDelta
                                    if (xdprime < xCount && xtprime < xCount && ydprime < yCount && ytprime < yCount
                                    && xdprime >= 0 && xtprime >= 0 && ydprime >= 0 && ytprime >= 0) {
                                        if map[ydprime][xdprime] && map[ytprime][xtprime] {
                                            // square!
//                                            print("Diag square of (\(x),\(y)), (\(xbelow),\(ybelow)), (\(xdprime),\(ydprime)), (\(xtprime),\(ytprime))")

                                            total += 1
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    print(total)
}
