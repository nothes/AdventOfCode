//
//  day11.swift
//  AOC-2025
//
//  Created by Rachael Worthington on 12/10/25.
//

import Foundation

func day11() {
    let input = readInput(forDay: 11)
    
    let deviceInput = input.split(separator: "\n")
    var devices: [String: (Device,[String])] = [:]
    for line in deviceInput {
        let colonIndex = line.firstIndex(of: ":")!
        let name = line[..<colonIndex]
        let outputText = line[line.index(after: colonIndex)...]
        let outputs = outputText.split(separator: " ").map { str in
            String(str)
        }
        devices[String(name)] = (Device(name: String(name)), outputs)
    }
    devices["out"] = (Device(name: "out"), [])
    for device in devices.keys {
        let devTuple = devices[device]
        var outputs: [Device] = []
        for output in devTuple!.1 {
            outputs.append(devices[output]!.0)
            let originDevice: Device = devices[device]!.0
            originDevice.inputs.append(devTuple!.0)
        }
        devTuple!.0.outputs = outputs
    }
    
//    part1(devices: devices)
    part2(devices: devices)
}

func part1(devices: [String: (Device,[String])]) {
    let start = devices["you"]!.0
    let end = devices["out"]!.0
   
    var paths: [[Device]] = []
    var finalPaths: [[Device]] = []
    
    paths.append([start])
    
    while !paths.isEmpty {
        var currentPath: [Device] = paths.removeFirst()
        let currentNode = currentPath.last!
        
        for output in currentNode.outputs {
            currentPath.append(output)
            if output == end {
                finalPaths.append(currentPath)
            } else {
                paths.insert(currentPath, at: 0)
            }
        }
    }
    
    print("total paths = \(finalPaths.count)")
} 

func part2(devices: [String: (Device,[String])]) {
    let start = devices["svr"]!.0
    let end = devices["out"]!.0
    let dac = devices["dac"]!.0
    let fft = devices["fft"]!.0

    var paths: [[Device]] = []
    var finalPaths: [[Device]] = []
    
    paths.append([end])
    // paths: start -> dac -> fft -> end
    // paths: start -> fft -> dac -> end
//    
    while !paths.isEmpty {
        var currentPath: [Device] = paths.removeFirst()
        let currentNode = currentPath.first!
        
        for output in currentNode.outputs {
            currentPath.insert(output, at: 0)
            if output == dac {
                finalPaths.append(currentPath)
            } else {
                paths.insert(currentPath, at: 0)
            }
        }
    }
//    
//    paths = finalPaths
//    finalPaths = []
//    
//    while !paths.isEmpty {
//        var currentPath: [Device] = paths.removeFirst()
//        let currentNode = currentPath.last!
//        
//        for output in currentNode.outputs {
//            currentPath.append(output)
//            if output == fft {
//                finalPaths.append(currentPath)
//            } else {
//                paths.insert(currentPath, at: 0)
//            }
//        }
//    }
//    
//    paths = finalPaths
//    finalPaths = []
//    
//    while !paths.isEmpty {
//        var currentPath: [Device] = paths.removeFirst()
//        let currentNode = currentPath.last!
//        
//        for output in currentNode.outputs {
//            currentPath.append(output)
//            if output == end {
//                finalPaths.append(currentPath)
//            } else {
//                paths.insert(currentPath, at: 0)
//            }
//        }
//    }
    
//    finalPaths.removeAll { path in
//        path.firstIndex(of: dac) == nil || path.firstIndex(of: fft) == nil
//    }
    
    print("paths: \(finalPaths.count)")
}

class Device: Equatable, Hashable, CustomDebugStringConvertible {
    static func == (lhs: Device, rhs: Device) -> Bool {
        return lhs.name == rhs.name
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(name)
    }
    
    var name: String = ""
    var outputs: [Device] = []
    var inputs: [Device] = []
    var distance: Int = -1
    
    init(name: String, outputs: [Device] = []) {
        self.name = name
        self.outputs = outputs
    }
    
    var debugDescription: String {
        return "\(name) - inputs: \(inputs.map({ dev in dev.name})) outputs: \(outputs.map({ dev in dev.name}))"
    }
}
