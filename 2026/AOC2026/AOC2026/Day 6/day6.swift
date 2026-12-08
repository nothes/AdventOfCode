//
//  day6.swift
//  AOC2026
//
//  Created by Rachael Worthington on 12/5/26.
//

import Foundation

func day6() {
    let manual = readInput(forDay: 6)
    let rows = manual.split(separator: "\n")
    var lights: [Int:Light] = [:]
    var mentionedLights: [Int] = []
    for row in rows {
        if !row.isEmpty {// damn endlines

            let idAndConnections = row.split(separator: "-")
            let id = Int(idAndConnections[0])!
            let connectedNodeIDs = idAndConnections[1].split(separator: ",").map { substr in
                Int(String(substr))!
            }
            for nodeID in connectedNodeIDs {
                mentionedLights.append(nodeID)
            }

            let light = Light(id: id, connectionIDs: connectedNodeIDs)
            lights[light.id] = light
        }
    }
    // any mentioned lights w/o rows in instructions need to exist, too

    for lightID in mentionedLights {
        if lights[lightID] == nil {
            lights[lightID] = Light(id: lightID, connectionIDs: [])
        }
    }

    part61(lights: lights)
}

func part61(lights: [Int:Light]) {
    for light in lights.values {
        light.buildConnections(with: lights)
    }

    // find my corners
    let sortedLights = lights.values.sorted()
    print(sortedLights)
    let corners = sortedLights.filter { light in
        light.connectionCount() == 2
    }

    // figure out length of the sides
    // there's 4, so i have to check 2 to make sure i have 2 adjacent ones

    // find another corner - that makes a side with a width
    var used: [Int] = [corners[0].id]
    let edge1 = recursiveFindEdge(from: corners[0], usedNodeIDs: &used) + [corners[0]]
    let edge2 = recursiveFindEdge(from: corners[0], usedNodeIDs: &used) + [corners[0]]
    var otherCorners = corners
    otherCorners.removeAll { element in
        element == edge1.first || element == edge1.last || element == edge2.first || element == edge2.last
    }
    assert(otherCorners.count == 1)
    used = [otherCorners[0].id]
    let edge3 = recursiveFindEdge(from: otherCorners[0], usedNodeIDs: &used)
    let edge4 = recursiveFindEdge(from: otherCorners[0], usedNodeIDs: &used)

    // find the centerNodes
    let center1Index = edge1.count.quotientAndRemainder(dividingBy: 2).quotient
    let center1 = edge1[center1Index]

    let center2Index = edge2.count.quotientAndRemainder(dividingBy: 2).quotient
    let center2 = edge2[center2Index]

    let center3Index = edge3.count.quotientAndRemainder(dividingBy: 2).quotient
    let center3 = edge3[center3Index]

    let center4Index = edge4.count.quotientAndRemainder(dividingBy: 2).quotient
    let center4 = edge4[center4Index]

    // find all the nodes from each center light, that are exactly centerIndex legs away
    let nodesXFarAway1 = recursiveDeepNodes(from: center1, currDepth: 0, targetDepth: center1Index)

    let nodesXFarAway2 = recursiveDeepNodes(from: center2, currDepth: 0, targetDepth: center2Index)

    let nodesXFarAway3 = recursiveDeepNodes(from: center3, currDepth: 0, targetDepth: center3Index)

    let nodesXFarAway4 = recursiveDeepNodes(from: center4, currDepth: 0, targetDepth: center4Index)

    // the answer is the one that appears in all 4 answers.
    var answer = nodesXFarAway1.intersection(nodesXFarAway2)
    answer = answer.intersection(nodesXFarAway3)
    answer = answer.intersection(nodesXFarAway4)
    assert(answer.count == 1)
    print(answer.first ?? "0")
}


func recursiveDeepNodes(from root: Light, currDepth: Int, targetDepth: Int) -> Set<Light> {
    if currDepth == targetDepth - 1 {
        return root.connectedNodes
    }
    var results: Set<Light> = Set()
    for light in root.connectedNodes {
        results = results.union(recursiveDeepNodes(from: light, currDepth: currDepth + 1, targetDepth: targetDepth))
    }
    return results
}

func recursiveFindEdge(from root: Light, usedNodeIDs: inout [Int]) -> [Light] {

    for light in root.connectedNodes {
        if usedNodeIDs.contains(light.id) {
            continue
        }
        if light.connectionCount() == 2 {
            // found a 2nd corner!
            usedNodeIDs.append(light.id)
            return [light]
        }
        if light.connectionCount() < 4 {
            usedNodeIDs.append(light.id)
            var result = recursiveFindEdge(from: light, usedNodeIDs: &usedNodeIDs)
            result.append(light)
            return result
        }
    }
    return []
}

class Light: Comparable, Hashable, CustomStringConvertible {
    var id: Int
    var connectedNodes: Set<Light>
    var connectedNodeIDs: [Int]

    init(id: Int, connectionIDs: [Int]) {
        self.id = id
        self.connectedNodeIDs = connectionIDs
        connectedNodes = Set()
    }

    func buildConnections(with availableLights: [Int:Light]) {
        for node in connectedNodeIDs {
            let nodeID = node
            let targetLight = availableLights[nodeID]!
            addConnection(with: targetLight)
            targetLight.addConnection(with: self)
        }
    }

    func addConnection(with light: Light) {
        connectedNodes.insert(light)
    }

    func connectionCount() -> Int {
        return connectedNodes.count
    }

    // Equatable
    static func == (lhs: Light, rhs: Light) -> Bool {
        return lhs.id == rhs.id
    }

    // Hashable
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    // Comparable
    static func < (lhs: Light, rhs: Light) -> Bool {
        return lhs.connectionCount() < rhs.connectionCount()
    }

    // String Convertable

    var description: String {
        return "\(id)"
    }
}
