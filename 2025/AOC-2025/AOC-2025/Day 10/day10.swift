//
//  day10.swift
//  AOC-2025
//
//  Created by Rachael Worthington on 12/9/25.
//

import Foundation

struct Machine {
    let lights: [Bool]
    let buttons: [[Int]]
    let joltages: [Int]
} 

func day10() {
    let input = readInput(forDay: 10)
    let machinesInput = input.split(separator: "\n")
    
    var machines: [Machine] = []
    for machine in machinesInput {
        var parts = machine.split(separator: " ")
        // first section: lights
        let lights = parts.removeFirst() // open bracket is parts[0], close is parts.last, just want what's in the middle
        var light: [Bool] = []
        for char in lights[lights.index(after: lights.startIndex)..<lights.index(before: lights.endIndex)] {
            light.append(char == "." ? false : true)
        }
        
        // last section: joltages
        let joltageString = parts.removeLast()
        var joltages: [Int] = []
        
        let values = joltageString[joltageString.index(after: joltageString.startIndex)..<joltageString.index(before: joltageString.endIndex)].split(separator: ",")
        for val in values {
            joltages.append(Int(val)!)
        }
        
        // the rest
        var buttons: [[Int]] = []
        for button in parts {
            let butToggles = button[button.index(after: button.startIndex)..<button.index(button.endIndex, offsetBy: -1)].split(separator: ",")
            let butValues = butToggles.map { str in
                Int(str)!
            }
            buttons.append(butValues)
        }
        machines.append(Machine(lights: light, buttons: buttons, joltages: joltages))
    }
    
//    part1(machines: machines)
    part2(machines: machines)
}

func part1(machines: [Machine]) {
    var totals: [Int] = []//[[Bool]:Int] = [:] // machine indexed by light-goals 
    for machineIndex in 0..<machines.count {
        let machine = machines[machineIndex]
        let actualLights = Array(repeating: false, count: machine.lights.count)
        var buttonPushPatterns: [TreeNode] = []
        buttonPushPatterns.append(TreeNode(currentLights: actualLights, parentNode: nil, pushedButton: nil))
         // we're all set!
        
        var success = false
        print("GOAL: \(machine.lights)")
        while !success {
            var leafNodes: [TreeNode] = []
            for buttonPattern in buttonPushPatterns {
                var childNodes: [TreeNode] = []
                for button in machine.buttons {
                    let child = TreeNode(currentLights: buttonPattern.currentLights, parentNode: buttonPattern, pushedButton: button)
//                    print("child: \(child)")
                    if child.currentLights == machine.lights {
                        print("victory! \(child.buttonSequence())")
                        success = true
                        if totals.count == machineIndex {
                            totals.append(child.depth)
                        } else {
                            assert(totals[machineIndex] == child.depth)
                        }
                        break
                    }
                    childNodes.append(child)
                    if success {
                        break
                    }
                }
                buttonPattern.childNodes = childNodes
                leafNodes.append(contentsOf: childNodes)
            }
            buttonPushPatterns = leafNodes
        }
    }
    
    let total = totals.reduce(into: 0) { partialResult, value in
        partialResult += value
    }
    print("total lowest moves: \(total)")
}

func part2(machines: [Machine]) {
    var totals: [Int] = []
    for machineIndex in 0..<machines.count {
        let machine = machines[machineIndex]
        let actualJoltage = Array(repeating: 0, count: machine.joltages.count)
        var possibleSolutions: [TreeNode2] = []
        possibleSolutions.append(TreeNode2(currentJoltage: actualJoltage, parentNode: nil, pushedButton: nil))
         // we're all set!
        
        var success = false
        print("GOAL: \(machine.joltages)")
        
        var orderForSolving: [(Int, Int)] = []
        // (index, voltageNeeded), so we can figure out what order to do things in
        for counter in 0..<machine.joltages.count {
            orderForSolving.append((counter, machine.joltages[counter])) 
        }
        orderForSolving.sort { lhs, rhs in
            lhs.1 < rhs.1
        }
        
        // now we're gonna build potential solutions based on which buttons we push to solve each one from least to most.
        for counterTuple in orderForSolving {
            let targetValue = machine.joltages[counterTuple.0] // what it needs to read
            let targetCounterIndex = counterTuple.0 // which button we're workign on
            var availButtons: [[Int]] = []
            for button in machine.buttons {
                if button.contains(targetCounterIndex) {
                    availButtons.append(button)
                }
            }
            
            for possibleSolution in possibleSolutions {
                var childNodes: [TreeNode2] = []
//                while 
                for button in availButtons {
                    let child = TreeNode2(currentJoltage: possibleSolution.currentJoltage, parentNode: possibleSolution, pushedButton: button)
                    print("child: \(child), chain = \(child.buttonSequence())")
                    if child.currentJoltage[counterTuple.0] < targetValue {
                        // continue on searching
                        childNodes.append(child)
                    } else if child.currentJoltage[counterTuple.0] > targetValue {
                        // throw it out
                    } else if child.currentJoltage == machine.joltages {
                        // victory entirely
                        success = true
                        if totals.count == machineIndex {
                            totals.append(child.depth)
                        } else {
                            assert(totals[machineIndex] == child.depth)
                        }
                        break
                    } else {
                        // victory for this digit
                        print("found a way to the smallest digit, lets see if it's viable for the rest")
                        var viable = true
                        for jIndex in 0..<child.currentJoltage.count {
                            if child.currentJoltage[jIndex] > machine.joltages[jIndex] {
                                viable = false
                            } 
                        }
                        if viable {
                            childNodes.append(child)
                        }
                        break
                    }
                }
                
                if success {
                    break
                } else {
                    possibleSolution.childNodes = childNodes
                    possibleSolutions.remove(at: possibleSolutions.firstIndex(of: possibleSolution)!)
                    possibleSolutions.append(contentsOf: childNodes)
                }
            }
            
            
            
            
            
            
                    
                    
//                if child.currentJoltage == machine.joltages {
//                    print("victory! \(child.buttonSequence())")
//                    success = true
//                    if totals.count == machineIndex {
//                        totals.append(child.depth)
//                    } else {
//                        assert(totals[machineIndex] == child.depth)
//                    }
//                    break
//                }
//                var canContinue = true
//                for joltIndex in 0..<child.currentJoltage.count {
//                    if child.currentJoltage[joltIndex] > machine.joltages[joltIndex] {
//                        canContinue = false
//                    }
//                }
//                if canContinue {
//                    childNodes.append(child)
//                } else {
//                    print("can't win: \(child)")
//                }
                
                if success {
                    break
                }
            }
        }
        
        
        
        
        
        
        
        
//        while !success {
//            var leafNodes: [TreeNode2] = []
//            for buttonPattern in buttonPushPatterns {
//                var childNodes: [TreeNode2] = []
//                for button in machine.buttons {
//                    let child = TreeNode2(currentJoltage: buttonPattern.currentJoltage, parentNode: buttonPattern, pushedButton: button)
////                    print("child: \(child)")
//                    if child.currentJoltage == machine.joltages {
//                        print("victory! \(child.buttonSequence())")
//                        success = true
//                        if totals.count == machineIndex {
//                            totals.append(child.depth)
//                        } else {
//                            assert(totals[machineIndex] == child.depth)
//                        }
//                        break
//                    }
//                    var canContinue = true
//                    for joltIndex in 0..<child.currentJoltage.count {
//                        if child.currentJoltage[joltIndex] > machine.joltages[joltIndex] {
//                            canContinue = false
//                        }
//                    }
//                    if canContinue {
//                        childNodes.append(child)
//                    } else {
//                        print("can't win: \(child)")
//                    }
//                    
//                    if success {
//                        break
//                    }
//                }
//                //  [7, 5, 12, 7, 2]
//
//                assert(!childNodes.isEmpty || success)
//                buttonPattern.childNodes = childNodes
//                leafNodes.append(contentsOf: childNodes)
//            }
//            buttonPushPatterns = leafNodes
//        }
//    }
    // work smarter -- do the smallest button pushes first, since they'll eliminate possible buttons to hit.
    
    let total = totals.reduce(into: 0) { partialResult, value in
        partialResult += value
    }
    print("total lowest moves: \(total)")
}

class TreeNode: CustomDebugStringConvertible, Hashable, Equatable {
    static func == (lhs: TreeNode, rhs: TreeNode) -> Bool {
        return lhs.currentLights == rhs.currentLights && lhs.depth == rhs.depth && lhs.pushedButton == rhs.pushedButton
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(currentLights)
        hasher.combine(depth)
        hasher.combine(pushedButton)
    }
    
    var debugDescription: String {
        return "currentLights: \(currentLights), after pushing \(pushedButton ?? []), depth: \(depth)"
    }
    
    var childNodes: [TreeNode] // next step
    var currentLights: [Bool]
    let parentNode: TreeNode?
    let depth: Int
    let pushedButton: [Int]?
    
    init(childNodes: [TreeNode] = [], currentLights: [Bool], parentNode: TreeNode?, pushedButton: [Int]?) {
        self.childNodes = []
        self.currentLights = []
        self.parentNode = parentNode
        self.depth = pushedButton == nil ? 0 : 1 + (parentNode?.depth ?? 0)
        self.pushedButton = pushedButton
        // push that button!
        self.calculateLights(startLights: currentLights)
    }
    
    func calculateLights(startLights: [Bool]) {
        var newLights: [Bool] = startLights
        if let pushedButton {
            for light in pushedButton {
                newLights[light].toggle()
            }
            currentLights = newLights
        } else {
            currentLights = startLights
        }
    }
    
    func buttonSequence() -> String {
        if let parentNode, let buttonPush = pushedButton {
            return parentNode.buttonSequence() + " \(buttonPush)"
        } else {
            return ""
        }
    }
}

//pt 1 465 too high
// 402 is too low

class TreeNode2: CustomDebugStringConvertible, Hashable, Equatable {
    static func == (lhs: TreeNode2, rhs: TreeNode2) -> Bool {
        return lhs.currentJoltage == rhs.currentJoltage && lhs.depth == rhs.depth && lhs.pushedButton == rhs.pushedButton
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(currentJoltage)
        hasher.combine(depth)
        hasher.combine(pushedButton)
    }
    
    var debugDescription: String {
        return "curentJoltage: \(currentJoltage), after pushing \(pushedButton ?? []), depth: \(depth)"
    }
    
    var childNodes: [TreeNode2] // next step
    var currentJoltage: [Int]
    let parentNode: TreeNode2?
    let depth: Int
    let pushedButton: [Int]?
    
    init(childNodes: [TreeNode2] = [], currentJoltage: [Int], parentNode: TreeNode2?, pushedButton: [Int]?) {
        self.childNodes = []
        self.currentJoltage = []
        self.parentNode = parentNode
        self.depth = pushedButton == nil ? 0 : 1 + (parentNode?.depth ?? 0)
        self.pushedButton = pushedButton
        // push that button!
        self.calculateJolts(startJoltage: currentJoltage)
    }
    
    func calculateJolts(startJoltage: [Int]) {
        var newJolts: [Int] = startJoltage
        if let pushedButton {
            for index in pushedButton {
                newJolts[index] += 1
            }
            currentJoltage = newJolts
        } else {
            currentJoltage = startJoltage
        }
    }
    
    func buttonSequence() -> String {
        if let parentNode, let buttonPush = pushedButton {
            return parentNode.buttonSequence() + " \(buttonPush)"
        } else {
            return ""
        }
    }
}

