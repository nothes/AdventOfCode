//
//  day5.swift
//  AOC2026
//
//  Created by Rachael Worthington on 12/4/26.
//

import Foundation

func day5() {
    let buttonrow = readInput(forDay: 5)
    let buttons = buttonrow.split(separator: " ")


//    part51(buttonStrings: buttons.map({ substr in
//        String(substr)
//    }))

    part52(buttonStrings: buttons.map({ substr in
        String(substr)
    }))
}

func part51(buttonStrings: [String]) {
    var buttons: [Button] = []
    for button in buttonStrings {
        buttons.append(Button(buttonStr: button))
    }

    var possibleNumberSet: Set<Int> = Set(arrayLiteral: 0)// that's doign nothing, so we're gonna add it manually.
    // build a tree of all the button combos and figure out their totals
    let initialDisplay = "0"
    recursiveButtonPresses(display: initialDisplay, depth: 0, accumulator: &possibleNumberSet)

    var total = 0
    possibleNumberSet.forEach { number in
        total += number
    }

    print(total)
    func recursiveButtonPresses(display: String, depth: Int,  accumulator: inout Set<Int>) {
        if depth >= 3 {
            return
        }

        for button in buttons {
            let newDisplay = button.action(display)
            accumulator.insert(Int(newDisplay)!)
            recursiveButtonPresses(display: newDisplay, depth: depth + 1, accumulator: &accumulator)
        }
    }
}

func part52(buttonStrings: [String]) {
    var buttons: [Button] = []
    for button in buttonStrings {
        buttons.append(Button(buttonStr: button, digitLimit: true))
    }

    // ok, i'm looking for every # that can be reached with the 4-digit display limit. which is good, because otherwise we'd spiral into infinity. I think we're going to want a different but similar recursive method, where we recognize when a branch has already been fully explored.

    var possibleNumberSet: Set<Int> = Set(arrayLiteral: 0)// that's doign nothing, so we're gonna add it manually.

    let initialDisplay = "0"
    recursiveButtonPresses2(display: initialDisplay, accumulator: &possibleNumberSet)

    var total = 0
    possibleNumberSet.forEach { number in
        total += number
    }

    print(total)

    func recursiveButtonPresses2(display: String, accumulator: inout Set<Int>) {

        for button in buttons {
            let newDisplay = button.action(display)
            print("display \(display), hit \(button.label), result \(newDisplay)")
            if display == newDisplay { // this button did nothing so anything past this is otherwise covered already
                print("ending this path")
                continue
            }
            if accumulator.contains(Int(newDisplay)!) {
                continue
            }
            accumulator.insert(Int(newDisplay)!)
            recursiveButtonPresses2(display: newDisplay, accumulator: &accumulator)
        }
    }
}

// 151548 too low
// 15890552 too low

class Button {
    var action: (String) -> String = { _ in return "" }
    var value1: String = "0"
    var value2: String = "0" // only used for replacement
    var digitLimit: Bool = false
    let label: String

    init(buttonStr: String, digitLimit: Bool = false) {
        self.digitLimit = digitLimit
        self.label = buttonStr.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)
        switch label {
        case "[bksp]": // When pressed, removes the rightmost digit of the displayed value.
            action = { display in
                print("backspace from \(display)")
                if display.count == 1 {
                    return "0"
                } else {
                    return String(display[display.startIndex..<display.index(before: display.endIndex)])
                }
            }
        case "[oct]": // When pressed, replaces the displayed value with the digits of its octal representation.
            action = { display in
                print("octal from \(display)")
                let oct = String(Int(display) ?? 0, radix: 8)
                if oct.count > 4 && digitLimit {
                    return display
                } else {
                    return oct
                }
            }
        case let str where str.firstIndex(of: "-") != nil: // [A->B] When pressed, replaces all instances of A in the displayed value with B.
            let arrowIndex = str.firstIndex(of: "-")!
            value1 = String(str[str.index(after: str.startIndex)..<arrowIndex])
            value2 = String(str[str.index(arrowIndex, offsetBy:2)..<str.index(before:str.endIndex)])
            action = { display in
                print("replace \(self.value1) with \(self.value2) from \(display)")
                var newDisplay = display
                for index in newDisplay.indices {
                    if newDisplay[index..<newDisplay.index(after:index)] == self.value1 {
                        newDisplay.replaceSubrange(index..<newDisplay.index(after:index), with: self.value2)
                    }
                }
                return newDisplay
            }
        case let str where str.firstIndex(of: "/") != nil: // [/A] When pressed, divides the displayed value by A, rounded down
            var mutableStr = buttonStr
            mutableStr.removeFirst(2)
            mutableStr.removeLast()
            value1 = String(mutableStr)
            action = { display in
                print("divide by \(self.value1) from \(display)")
                let resultinfo = Int(display)?.quotientAndRemainder(dividingBy: Int(self.value1)!)
                return String(resultinfo!.quotient)
            }
        case let str where str.firstIndex(of: "*") != nil: //[*A]: When pressed, multiplies the displayed value by A.
            var mutableStr = buttonStr
            mutableStr.removeFirst(2)
            mutableStr.removeLast()
            value1 = String(mutableStr)
            action = { display in
                print("multiply by \(self.value1) from \(display)")
                let res = String(Int(display)! * Int(self.value1)!)
                if digitLimit && res.count > 4 {
                    return display
                } else {
                    return res
                }
            }
        default: //[A]: When pressed, appends A to the displayed value.
            var mutableStr = buttonStr
            mutableStr.removeFirst()
            mutableStr.removeLast()
            value1 = String(mutableStr)

            action = { display in
                print("type \(self.value1) from \(display)")
                if digitLimit && display.count == 4 {
                    return display
                }
                if display == "0" {
                    return self.value1
                } else {
                    return display + self.value1
                }
            }
        }
//        print("creating \(buttonStr), value1 \(value1), value2 \(value2)")
    }
}
