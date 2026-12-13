//
//  day8.swift
//  AOC2026
//
//  Created by Rachael Worthington on 12/7/26.
//

import Foundation

func day8() {
    let dirs = readInput(forDay: 8)

    let info = dirs.split(separator: "\n").map { line in
        String(line)
    }
    // first line is seed:
    let seedLine = info[0]
    let seed = String(seedLine[seedLine.index(seedLine.startIndex, offsetBy: 6)..<seedLine.endIndex])// "Seed: "
    let startLine = info[1]
    let start = Int(startLine[startLine.index(startLine.startIndex, offsetBy: 16)..<startLine.endIndex])! // "Password start: "
    let lengthLine = info[2]
    let length = Int(lengthLine[lengthLine.index(lengthLine.startIndex, offsetBy: 17)..<lengthLine.endIndex])! // "Password length: "
    part81(seed: seed, start: start, length: length)
//    You need to add  to the "Password start" value.
    // ow my stack
//    part82(seed: seed, start: 100000000000000 + start, length: length)


}

func part81(seed: String, start: Int, length: Int) {
    var passwordBed: String = seed
    var n = 1
    var copyIndex = passwordBed.startIndex
    
    //On each step N (starting with N=1), find the N letters that start from the Nth letter in the string, and copy those letters in the reverse order to the end of the string. So, step 1 would use just the first letter of the string, step 2 would use the 2 letters starting with the 2nd letter in the string, step 3 would use the 3 letters starting with the 3rd letter in the string, and so on.

    while passwordBed.count <= start + length { // poss off-by-1 error here?
        let newBedFodder = String(passwordBed[copyIndex..<passwordBed.index(copyIndex, offsetBy: n)]).reversed()
        passwordBed.append(contentsOf: newBedFodder)
        copyIndex = passwordBed.index(after: copyIndex)
        n += 1
        print(passwordBed)

    }

    let password = passwordBed[passwordBed.index(passwordBed.startIndex, offsetBy: start-1)..<passwordBed.index(passwordBed.startIndex, offsetBy: start+length-1)]
    print(password)
}

func part82(seed: String, start: Int, length: Int) {
    var passwordBed: String = seed
    var n = 1
    var copyIndex = passwordBed.startIndex
    var discardedCount = 0
    //On each step N (starting with N=1), find the N letters that start from the Nth letter in the string, and copy those letters in the reverse order to the end of the string. So, step 1 would use just the first letter of the string, step 2 would use the 2 letters starting with the 2nd letter in the string, step 3 would use the 3 letters starting with the 3rd letter in the string, and so on.

    while passwordBed.count + discardedCount <= start + length { // poss off-by-1 error here?
        let newBedFodder = String(passwordBed[copyIndex..<passwordBed.index(copyIndex, offsetBy: n)]).reversed()
        passwordBed.append(contentsOf: newBedFodder)

        if let endOfDiscardedSectionIndex = passwordBed.index(copyIndex, offsetBy: -1, limitedBy: passwordBed.startIndex) {
            discardedCount += passwordBed[passwordBed.startIndex..<endOfDiscardedSectionIndex].count
            passwordBed = String(passwordBed[copyIndex..<passwordBed.endIndex]) // we don't need to keep the front, it's bulky. but we have to do somre more logix here because now n
        } else {
            discardedCount += 0
        }
        n += 1
        copyIndex = passwordBed.index(passwordBed.startIndex, offsetBy: n - discardedCount)
    }

    let passwordStartIndex = passwordBed.index(passwordBed.startIndex, offsetBy: start-1 - discardedCount)
    let password = passwordBed[passwordStartIndex..<passwordBed.index(passwordStartIndex, offsetBy: start+length-1)]
    print(password)
}
