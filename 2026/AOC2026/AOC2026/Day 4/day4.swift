//
//  day4.swift
//  AOC2026
//
//  Created by Rachael Worthington on 12/3/26.
//

import Foundation

func day4() {
    let codeBrick = readInput(forDay: 4)

    let codes = codeBrick.split(separator: "\n")
    let barcodes: [String] = codes.map { substr in
        return String(substr)
    }
//    part41(codes: barcodes)
    part42(code: codeBrick)
}

func part41(codes: [String]) {
    var total = 0

    for code in codes {
        let missing = code.count { char in
            char == "?"
        }
        let present = code.count - missing
        if present == 0 {
            // any fully random code caxn be satisfied with 1 color
            total += 1
            print("code \(code) adding 1, total \(total)")
        } else if present == 1 {
            // a random code matching the single color works
            total += 1
            print("code \(code) adding 1, total \(total)")
        } else {
            // check for the range between the first & last chars in thestring, is that it? - potentially too long
            // check if a smaller string will fit over it by setting in the colors it would overlap over the ?'s
            // o??v???y
            // grab substring o??v, then try to repeat that, but v lands on y, so no
            // what about v???y ? that will need 2 chars scooted to the end to match where the string starts, so
            // ??yv?
            // the first char would have to be 'o', so lets replace that
            // o?yv?, repeated, hits all our chars
            var shortestSuccessfulLength = code.count

            for index in code.indices {
                // this may be the char that starts the loop
                let char = code[index]
                if char == "?" {
                    continue
                }

                // check for 1 repeating char
                if fuzzyStringCompare(code, String(repeating: char, count: code.count), repeatLength: 1) {
                    shortestSuccessfulLength = 1
                    break
                }


                var attemptedStrings: Set<String> = Set()
                var possNextCharIndex = code.index(after: index)
//                let nextCharIndex = possNextCharIndex
                while possNextCharIndex < code.endIndex {
                    let endIndex = code.index(after: possNextCharIndex)
                    var searchStr = String(code[index..<endIndex])
                    if searchStr.count > shortestSuccessfulLength || attemptedStrings.contains(searchStr) {
                        possNextCharIndex = code.index(after: possNextCharIndex)
                        continue
                    }
                    // normalize it to start at the right index
//                    print("searchingFor \(searchStr)")

                    let lengthBeforePattern = code[code.startIndex..<index].count
                    let charsToSwap = lengthBeforePattern.quotientAndRemainder(dividingBy: searchStr.count)
                    let countToMove = searchStr.count - charsToSwap.remainder
                    let removedStr = searchStr[searchStr.startIndex..<searchStr.index(searchStr.startIndex, offsetBy: countToMove)]
                    searchStr.removeFirst(countToMove)
                    let normalizedSearchStr = String(searchStr).appending(removedStr)
//                    print("normalized \(normalizedSearchStr)")

                    // make my new str:
                    let repeatInfo = code.count.quotientAndRemainder(dividingBy: normalizedSearchStr.count)
                    var possibleMatch = String(repeating: normalizedSearchStr, count: repeatInfo.quotient + (repeatInfo.remainder == 0 ? 0 : 1))
                    if repeatInfo.remainder > 0 {
                        possibleMatch.removeLast(normalizedSearchStr.count - repeatInfo.remainder)
                    }
//                    print("possible match? \(possibleMatch)")

                    if fuzzyStringCompare(code, possibleMatch, repeatLength: normalizedSearchStr.count) {
                        if normalizedSearchStr.count < shortestSuccessfulLength {
                            shortestSuccessfulLength = normalizedSearchStr.count
//                            print("possibly accepting \(normalizedSearchStr)")
                        }
                        break
                    } else {
//                        print("fail")
                        possNextCharIndex = code.index(after: possNextCharIndex)
                    }
                    attemptedStrings.insert(searchStr)
                    attemptedStrings.insert(normalizedSearchStr)
                }
            }
            total += shortestSuccessfulLength
            print("code \(code) adding \(shortestSuccessfulLength), total \(total)")
        }
    }
    print("grand total: \(total)")

    func fuzzyStringCompare(_ firstStr: String, _ secondStr: String, repeatLength: Int) -> Bool {

        if firstStr.count != secondStr.count {
            return false
        }
//        print("comparing:")
//        print("\t\(firstStr)")
//        print("\t\(secondStr)")
        // we will need to update secondStr to cope w/ ? reqs
        var str1Index = firstStr.startIndex
        var str2Index = secondStr.startIndex
        while str1Index < firstStr.endIndex && str2Index < secondStr.endIndex {
            let firstChar = firstStr[str1Index]
            let secondChar = secondStr[str2Index]
//            print("first: \(firstChar)")
//            print("second: \(secondChar)")
            if secondChar == "?" && firstChar != "?" {
                var newSecondStr = secondStr
                newSecondStr.replaceSubrange(str2Index..<secondStr.index(after: str2Index), with: String(firstChar))
                var mutableSubIndex: String.Index? = newSecondStr.index(str2Index, offsetBy: repeatLength, limitedBy: secondStr.endIndex)
                while let subIndex = mutableSubIndex, subIndex < newSecondStr.endIndex {
                    newSecondStr.replaceSubrange(subIndex..<secondStr.index(after: subIndex), with: String(firstChar))
                    mutableSubIndex = secondStr.index(subIndex, offsetBy: repeatLength, limitedBy: secondStr.endIndex)
                }
                return fuzzyStringCompare(firstStr, newSecondStr, repeatLength: repeatLength)
            }
            if firstChar != secondChar && !(firstChar == "?" || secondChar == "?") {
                return false
            }
            str1Index = firstStr.index(after: str1Index)
            str2Index = secondStr.index(after: str2Index)
        }
//        print("they match! \(firstStr) and \(secondStr)")
        return true
    }
}

func part42(code: String) {
    var singleCode = code
    singleCode.removeAll { char in
        char == "\n"
    }

    part41(codes: [singleCode])
}
