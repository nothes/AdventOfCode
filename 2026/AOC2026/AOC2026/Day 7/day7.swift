//
//  day7.swift
//  AOC2026
//
//  Created by Rachael Worthington on 12/6/26.
//

import Foundation

func day7() {
    let dirs = readInput(forDay: 7)

    let locations = dirs.split(separator: "\n").map { line in
        String(line)
    }
    part71(locations: locations)
//    part72(locations: locations)
}

func part71(locations: [String]) {
    var unparsableLocations: [String] = []
    var parsedLocations: [String: Location] = [:]

    for location in locations {
        // first pass gets the explicit locations out.
        if location.contains("is at") {
            let firstSpace = location.firstIndex(of: " ")!
            let name = String(location[location.startIndex..<firstSpace])
            let lastSpace = location.lastIndex(of: " ")!
            let coordstr = String(location[location.index(after: lastSpace)..<location.endIndex])
            let coords = coordstr.split(separator: ",")
            parsedLocations[name] = Location(name: name, xCoord: Int(coords[0])!, yCoord: Int(coords[1])!)
        } else {
            unparsableLocations.append(location)
        }
    }
    var locationsToParse = unparsableLocations
    var countAfterLastLoop = locationsToParse.count + 1
    while !locationsToParse.isEmpty && locationsToParse.count < countAfterLastLoop {
        countAfterLastLoop = locationsToParse.count
        var indexesToRemove: [Int] = []
        for index in 0..<locationsToParse.count {
            let potentialLocation = locationsToParse[index]
            if potentialLocation.contains("between") {// location relative to 2 points
                                                      // D is between E and B
                let firstSpace = potentialLocation.firstIndex(of: " ")!
                let name = String(potentialLocation[potentialLocation.startIndex..<firstSpace])

                let lastSpace = potentialLocation.lastIndex(of: " ")!
                let relLoc1Name = String(potentialLocation[potentialLocation.index(after: lastSpace)..<potentialLocation.endIndex])

                if let relLoc1 = parsedLocations[relLoc1Name] {
                    let secNameStart = potentialLocation.index(firstSpace, offsetBy: 12) // " is between "
                    let secNameEnd = potentialLocation.index(lastSpace , offsetBy: -4) // " and "
                    let relLoc2Name = String(potentialLocation[secNameStart..<secNameEnd])
                    if let relLoc2 = parsedLocations[relLoc2Name] {
                        let x = (relLoc2.xCoord + relLoc1.xCoord)/2
                        let y = (relLoc2.yCoord + relLoc1.yCoord)/2

                        parsedLocations[name] = Location(name: name, xCoord: x, yCoord: y)
                        indexesToRemove.insert(index, at: 0)
                    }
                }
            } else { // location relative to 1 other point
                     //B is +17,-161 from A
                let firstSpace = potentialLocation.firstIndex(of: " ")!
                let name = String(potentialLocation[potentialLocation.startIndex..<firstSpace])
                let lastSpace = potentialLocation.lastIndex(of: " ")!
                let relativeLocName = String(potentialLocation[potentialLocation.index(after: lastSpace)..<potentialLocation.endIndex])
                if let relativeLoc = parsedLocations[relativeLocName] {
                    // we can add this new guy
                    let coordStrStart = potentialLocation.index(firstSpace, offsetBy: 4)// " is "
                    let coordStrEnd = potentialLocation.index(lastSpace, offsetBy: -5) // " from "
                    let coordstr = String(potentialLocation[coordStrStart..<coordStrEnd])
                    let coords = coordstr.split(separator: ",")

                    parsedLocations[name] = Location(name: name, xCoord: relativeLoc.xCoord + Int(coords[0])!, yCoord: relativeLoc.yCoord + Int(coords[1])!)
                    indexesToRemove.insert(index, at: 0)
                }
            }
        }
        for idx in indexesToRemove {
            locationsToParse.remove(at: idx)
        }
    }
    print(parsedLocations["SHOVEL"] as Any)
}

//func part72(locations: [String]) {
//    // ok new approach. lets build a tree and see what that looks like.
//    class TreeNode {
//        let name: String
//        var relativeTo: [TreeNode] = []
//        var between: [(TreeNode, TreeNode)] = [:]
//        var xCoord: Int? = nil
//        var yCoord: Int? = nil
//    }
//
//    // find the node that starts with "X"
//    let X = locations.filter { loc in
//        loc.hasPrefix("X ") // this is the only time X is mentioned, so this is sufficient
//    }
//
//    let rootNode = TreeNode(name: "X")
//
//    var parsedNodes: [String: TreeNode] = [:]
//
//    func recursiveTreeBuilder(location: String) -> TreeNode {
//
//        let firstSpace = location.firstIndex(of: " ")!
//        let name = String(location[location.startIndex..<firstSpace])
//
//        var node: TreeNode
//        var newNode: Bool = false
//        if let knownNode = parsedNodes[name] {
//            node = knownNode
//        } else {
//            node = TreeNode(name: name)
//            newNode = true
//        }
//
//        let lastSpace = location.lastIndex(of: " ")!
//
//        if location.contains("is at") { // these cannot fail to resolve so no need to check.
//            let coordstr = String(location[location.index(after: lastSpace)..<location.endIndex])
//            let coords = coordstr.split(separator: ",")
//            node.xCoord = Int(coords[0])!
//            node.yCoord = Int(coords[1])!
//        } else if location.contains("between") {
//            // location relative to 2 points
//             // D is between E and B
//                let relLoc1Name = String(location[location.index(after: lastSpace)..<location.endIndex])
//                let secNameStart = location.index(firstSpace, offsetBy: 12) // " is between "
//                let secNameEnd = location.index(lastSpace , offsetBy: -4) // " and "
//                let relLoc2Name = String(location[secNameStart..<secNameEnd])
//
//                let relLoc1 = parsedNodes[relLoc1Name] ?? TreeNode(name: relLoc1Name)
//                let relLoc2 = parsedNodes[relLoc2Name] ?? TreeNode(name: relLoc2Name)
//
//                if newNode { // if our node is new, we need to know the other 2 to fully use up the info here.
//                    if let x1 = relLoc1.xCoord, let x2 = relLoc2.xCoord, let y1 = relLoc1.yCoord, let y2 = relLoc2.yCoord {
//                        let x = (x2 + x1)/2
//                        let y = (y2 + y1)/2
//                        node.xCoord = x
//                        node.yCoord = y
//                        node.between = (relLoc1, relLoc2)
//                        indexesToRemove.insert(index, at: 0)
//                    }
//                } else if let x1 = relLoc1.xCoord, let xnode = node.xCoord, let y1 = relLoc1.yCoord, let ynode = node.yCoord {
//                    // in these cases, if we have "A is between B and C", b -- a -- c, and we know the coords of A and C, we can figure out B (or C for the last one)
//                    //xb + xc / 2 = xa, so 2xa = xb + xc, so xb = 2xa - xc
//                    let x = 2 * xnode - x1
//                    let y = 2 * ynode - y1
//
//                    relLoc2.xCoord = x
//                    relLoc2.yCoord = y
//                    relLoc2.relativeTo = (relLoc1, node)
//                    indexesToRemove.insert(index, at: 0)
//                } else if let x2 = relLoc2.xCoord, let xnode = node.xCoord, let y2 = relLoc2.yCoord, let ynode = node.yCoord {
//                    let x = 2 * xnode - x2
//                    let y = 2 * ynode - y2
//                    relLoc1.xCoord = x
//                    relLoc1.yCoord = y
//                    relLoc1.relativeTo = (relLoc2, node)
//                    indexesToRemove.insert(index, at: 0)
//                }
//        } else { // location relative to 1 other point
//                 //B is +17,-161 from A
//
//            let relativeLocName = String(potentialLocation[potentialLocation.index(after: lastSpace)..<potentialLocation.endIndex])
//            if let relativeLoc = parsedLocations[relativeLocName] {
//                // we can add this new guy
//                let coordStrStart = potentialLocation.index(firstSpace, offsetBy: 4)// " is "
//                let coordStrEnd = potentialLocation.index(lastSpace, offsetBy: -5) // " from "
//                let coordstr = String(potentialLocation[coordStrStart..<coordStrEnd])
//                let coords = coordstr.split(separator: ",")
//
//
//                parsedLocations[name] = Location(name: name, xCoord: relativeLoc.xCoord + Int(coords[0])!, yCoord: relativeLoc.yCoord + Int(coords[1])!)
//
//                indexesToRemove.insert(index, at: 0)
//            } else if let thisLoc = parsedLocations[name] {
//                let coordStrStart = potentialLocation.index(firstSpace, offsetBy: 4)// " is "
//                let coordStrEnd = potentialLocation.index(lastSpace, offsetBy: -5) // " from "
//                let coordstr = String(potentialLocation[coordStrStart..<coordStrEnd])
//                let coords = coordstr.split(separator: ",")
//
//                parsedLocations[relativeLocName] = Location(name: relativeLocName, xCoord: thisLoc.xCoord - Int(coords[0])!, yCoord: thisLoc.yCoord - thisLoc.yCoord + Int(coords[1])!)
//
//            }
//            for otherLoc in locations {
//                if otherLoc.hasPrefix(potentialLocation[potentialLocation.startIndex..<lastSpace]) {
//                    if relativeLocName != name {
//                        equalities.append((name, relativeLocName))
//                    }
//                }
//            }
//        }
//    }
//}


func part72x(locations: [String]) {
    var unparsableLocations: [String] = []
    var parsedLocations: [String: Location] = [:]
    var equalities: [(String, String)] = []

    for location in locations {
        // first pass gets the explicit locations out.
        let firstSpace = location.firstIndex(of: " ")!
        let name = String(location[location.startIndex..<firstSpace])
        let lastSpace = location.lastIndex(of: " ")!

        if location.contains("is at") {
            let coordstr = String(location[location.index(after: lastSpace)..<location.endIndex])
            let coords = coordstr.split(separator: ",")
            parsedLocations[name] = Location(name: name, xCoord: Int(coords[0])!, yCoord: Int(coords[1])!)
        } else {
            unparsableLocations.append(location)
        }

        for otherLoc in locations {
            if otherLoc.hasSuffix(location[location.index(location.startIndex, offsetBy: name.count)..<location.endIndex]) {
                let firstSpace = otherLoc.firstIndex(of: " ")!
                let otherName = String(otherLoc[otherLoc.startIndex..<firstSpace])

                if otherName != name {
                    equalities.append((name, otherName))
                }
            }
        }
    }
    var locationsToParse = unparsableLocations
    var countAfterLastLoop = locationsToParse.count + 1

    while !locationsToParse.isEmpty && locationsToParse.count < countAfterLastLoop {
        print("looping before equality")
        countAfterLastLoop = locationsToParse.count
        var indexesToRemove: [Int] = []
        for index in 0..<locationsToParse.count {
            let potentialLocation = locationsToParse[index]
            if potentialLocation.contains("between") {// location relative to 2 points
                                                      // D is between E and B
                let firstSpace = potentialLocation.firstIndex(of: " ")!
                let name = String(potentialLocation[potentialLocation.startIndex..<firstSpace])

                let lastSpace = potentialLocation.lastIndex(of: " ")!
                let relLoc1Name = String(potentialLocation[potentialLocation.index(after: lastSpace)..<potentialLocation.endIndex])
                let secNameStart = potentialLocation.index(firstSpace, offsetBy: 12) // " is between "
                let secNameEnd = potentialLocation.index(lastSpace , offsetBy: -4) // " and "
                let relLoc2Name = String(potentialLocation[secNameStart..<secNameEnd])

                if let relLoc1 = parsedLocations[relLoc1Name], let relLoc2 = parsedLocations[relLoc2Name] {
                    let x = (relLoc2.xCoord + relLoc1.xCoord)/2
                    let y = (relLoc2.yCoord + relLoc1.yCoord)/2
                    parsedLocations[name] = Location(name: name, xCoord: x, yCoord: y)

                    indexesToRemove.insert(index, at: 0)
                } else if let thisLoc = parsedLocations[name] {
                    if let relLoc1 = parsedLocations[relLoc1Name] {
                        // in these cases, if we have "A is between B and C", b -- a -- c, and we know the coords of A and C, we can figure out B (or C for the last one)
                        //xb + xc / 2 = xa, so 2xa = xb + xc, so xb = 2xa - xc
                        let x = 2 * thisLoc.xCoord - relLoc1.xCoord
                        let y = 2 * thisLoc.yCoord - relLoc1.yCoord
                        parsedLocations[relLoc2Name] = Location(name: relLoc2Name, xCoord: x, yCoord: y)
                        indexesToRemove.insert(index, at: 0)
                    } else if let relLoc2 = parsedLocations[relLoc2Name] {
                        let x = 2 * thisLoc.xCoord - relLoc2.xCoord
                        let y = 2 * thisLoc.yCoord - relLoc2.yCoord
                        parsedLocations[relLoc1Name] = Location(name: relLoc1Name, xCoord: x, yCoord: y)
                        indexesToRemove.insert(index, at: 0)
                    }
                }

                
            } else { // location relative to 1 other point
                     //B is +17,-161 from A
                let firstSpace = potentialLocation.firstIndex(of: " ")!
                let name = String(potentialLocation[potentialLocation.startIndex..<firstSpace])
                let lastSpace = potentialLocation.lastIndex(of: " ")!
                let relativeLocName = String(potentialLocation[potentialLocation.index(after: lastSpace)..<potentialLocation.endIndex])
                if let relativeLoc = parsedLocations[relativeLocName] {
                    // we can add this new guy
                    let coordStrStart = potentialLocation.index(firstSpace, offsetBy: 4)// " is "
                    let coordStrEnd = potentialLocation.index(lastSpace, offsetBy: -5) // " from "
                    let coordstr = String(potentialLocation[coordStrStart..<coordStrEnd])
                    let coords = coordstr.split(separator: ",")


                    parsedLocations[name] = Location(name: name, xCoord: relativeLoc.xCoord + Int(coords[0])!, yCoord: relativeLoc.yCoord + Int(coords[1])!)

                    indexesToRemove.insert(index, at: 0)
                } else if let thisLoc = parsedLocations[name] {
                    let coordStrStart = potentialLocation.index(firstSpace, offsetBy: 4)// " is "
                    let coordStrEnd = potentialLocation.index(lastSpace, offsetBy: -5) // " from "
                    let coordstr = String(potentialLocation[coordStrStart..<coordStrEnd])
                    let coords = coordstr.split(separator: ",")

                    parsedLocations[relativeLocName] = Location(name: relativeLocName, xCoord: thisLoc.xCoord - Int(coords[0])!, yCoord: thisLoc.yCoord - thisLoc.yCoord + Int(coords[1])!)

                }
                for otherLoc in locations {
                    if otherLoc.hasPrefix(potentialLocation[potentialLocation.startIndex..<lastSpace]) {
                        if relativeLocName != name {
                            equalities.append((name, relativeLocName))
                        }
                    }
                }
            }
        }
        for idx in indexesToRemove {
            locationsToParse.remove(at: idx)
        }
    }

    for equality in equalities {
        let location1 = parsedLocations[equality.0]
        let location2 = parsedLocations[equality.1]
        if location1 == nil && location2 != nil {
            parsedLocations[equality.0] = Location(name: equality.0, xCoord: location2!.xCoord, yCoord: location2!.yCoord)
        } else if location1 != nil && location2 == nil {
            parsedLocations[equality.1] = Location(name: equality.1, xCoord: location1!.xCoord, yCoord: location1!.yCoord)
        }
    }

    countAfterLastLoop = locationsToParse.count + 1
    while !locationsToParse.isEmpty && locationsToParse.count < countAfterLastLoop {
        print("looping after equality")
        countAfterLastLoop = locationsToParse.count
        var indexesToRemove: [Int] = []
        for index in 0..<locationsToParse.count {
            let potentialLocation = locationsToParse[index]
            if potentialLocation.contains("between") {// location relative to 2 points
                                                      // D is between E and B
                let firstSpace = potentialLocation.firstIndex(of: " ")!
                let name = String(potentialLocation[potentialLocation.startIndex..<firstSpace])

                let lastSpace = potentialLocation.lastIndex(of: " ")!
                let relLoc1Name = String(potentialLocation[potentialLocation.index(after: lastSpace)..<potentialLocation.endIndex])
                let secNameStart = potentialLocation.index(firstSpace, offsetBy: 12) // " is between "
                let secNameEnd = potentialLocation.index(lastSpace , offsetBy: -4) // " and "
                let relLoc2Name = String(potentialLocation[secNameStart..<secNameEnd])

                if let relLoc1 = parsedLocations[relLoc1Name], let relLoc2 = parsedLocations[relLoc2Name] {
                    let x = (relLoc2.xCoord + relLoc1.xCoord)/2
                    let y = (relLoc2.yCoord + relLoc1.yCoord)/2
                    parsedLocations[name] = Location(name: name, xCoord: x, yCoord: y)

                    indexesToRemove.insert(index, at: 0)
                } else if let thisLoc = parsedLocations[name] {
                    if let relLoc1 = parsedLocations[relLoc1Name] {
                        // in these cases, if we have "A is between B and C", b -- a -- c, and we know the coords of A and C, we can figure out B (or C for the last one)
                        //xb + xc / 2 = xa, so 2xa = xb + xc, so xb = 2xa - xc
                        let x = 2 * thisLoc.xCoord - relLoc1.xCoord
                        let y = 2 * thisLoc.yCoord - relLoc1.yCoord
                        parsedLocations[relLoc2Name] = Location(name: relLoc2Name, xCoord: x, yCoord: y)
                        indexesToRemove.insert(index, at: 0)
                    } else if let relLoc2 = parsedLocations[relLoc2Name] {
                        let x = 2 * thisLoc.xCoord - relLoc2.xCoord
                        let y = 2 * thisLoc.yCoord - relLoc2.yCoord
                        parsedLocations[relLoc1Name] = Location(name: relLoc1Name, xCoord: x, yCoord: y)
                        indexesToRemove.insert(index, at: 0)
                    }
                }


            } else { // location relative to 1 other point
                     //B is +17,-161 from A
                let firstSpace = potentialLocation.firstIndex(of: " ")!
                let name = String(potentialLocation[potentialLocation.startIndex..<firstSpace])
                let lastSpace = potentialLocation.lastIndex(of: " ")!
                let relativeLocName = String(potentialLocation[potentialLocation.index(after: lastSpace)..<potentialLocation.endIndex])
                if let relativeLoc = parsedLocations[relativeLocName] {
                    // we can add this new guy
                    let coordStrStart = potentialLocation.index(firstSpace, offsetBy: 4)// " is "
                    let coordStrEnd = potentialLocation.index(lastSpace, offsetBy: -5) // " from "
                    let coordstr = String(potentialLocation[coordStrStart..<coordStrEnd])
                    let coords = coordstr.split(separator: ",")


                    parsedLocations[name] = Location(name: name, xCoord: relativeLoc.xCoord + Int(coords[0])!, yCoord: relativeLoc.yCoord + Int(coords[1])!)

                    indexesToRemove.insert(index, at: 0)
                } else if let thisLoc = parsedLocations[name] {
                    let coordStrStart = potentialLocation.index(firstSpace, offsetBy: 4)// " is "
                    let coordStrEnd = potentialLocation.index(lastSpace, offsetBy: -5) // " from "
                    let coordstr = String(potentialLocation[coordStrStart..<coordStrEnd])
                    let coords = coordstr.split(separator: ",")

                    parsedLocations[relativeLocName] = Location(name: relativeLocName, xCoord: thisLoc.xCoord - Int(coords[0])!, yCoord: thisLoc.yCoord - thisLoc.yCoord + Int(coords[1])!)

                }
                for otherLoc in locations {
                    if otherLoc.hasPrefix(potentialLocation[potentialLocation.startIndex..<lastSpace]) {
                        if relativeLocName != name {
                            equalities.append((name, relativeLocName))
                        }
                    }
                }
            }
        }
        for idx in indexesToRemove {
            locationsToParse.remove(at: idx)
        }
    }

//    for potentialLocation in locationsToParse {
//        if potentialLocation.contains("between") {// location relative to 2 points
//                                                  // D is between E and B
//            let firstSpace = potentialLocation.firstIndex(of: " ")!
//            let name = String(potentialLocation[potentialLocation.startIndex..<firstSpace])
//
//            let lastSpace = potentialLocation.lastIndex(of: " ")!
//            let relLoc1Name = String(potentialLocation[potentialLocation.index(after: lastSpace)..<potentialLocation.endIndex])
//            let secNameStart = potentialLocation.index(firstSpace, offsetBy: 12) // " is between "
//            let secNameEnd = potentialLocation.index(lastSpace , offsetBy: -4) // " and "
//            let relLoc2Name = String(potentialLocation[secNameStart..<secNameEnd])
//
//            print("\(parsedLocations[name]) is between \(parsedLocations[relLoc1Name]) and \(parsedLocations[relLoc2Name])")
//        } else {
//            let firstSpace = potentialLocation.firstIndex(of: " ")!
//            let name = String(potentialLocation[potentialLocation.startIndex..<firstSpace])
//            let lastSpace = potentialLocation.lastIndex(of: " ")!
//            let relativeLocName = String(potentialLocation[potentialLocation.index(after: lastSpace)..<potentialLocation.endIndex])
//            print("\(parsedLocations[name]) is near to \(parsedLocations[relativeLocName])")
//
//        }
//    }



    print(parsedLocations["X"] ?? "no clue")
}

class Location: CustomStringConvertible {
    let name: String
    var xCoord: Int
    var yCoord: Int
    var relativeTo: Location?
    var alsoRelativeTo: Location?
    var validCoords: Bool

    init(name: String, xCoord: Int = 0, yCoord: Int = 0, relativeTo: Location? = nil, alsoRelativeTo: Location? = nil, validCoords: Bool = false) {
        self.name = name
        self.xCoord = xCoord
        self.yCoord = yCoord
        self.relativeTo = relativeTo
        self.alsoRelativeTo = alsoRelativeTo
        self.validCoords = validCoords
    }

    var description: String {
        return "\(name): (\(xCoord),\(yCoord))"
    }
}
