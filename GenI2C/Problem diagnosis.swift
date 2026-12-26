//
//  Problem diagnosis.swift
//  GenI2C
//
//  Created by 梁怀宇 on 2019/6/28.
//  Copyright © 2019 梁怀宇. All rights reserved.
//

import Foundation
import IOKit

private func runCommand(_ launchPath: String, arguments: [String]) -> String {
    let task = Process()
    let pipe = Pipe()
    task.standardOutput = pipe
    task.standardError = Pipe()
    task.launchPath = launchPath
    task.arguments = arguments
    do {
        try task.run()
    } catch {
        return ""
    }
    let data = pipe.fileHandleForReading.readDataToEndOfFile()
    task.waitUntilExit()
    return String(data: data, encoding: .utf8) ?? ""
}

func DiagnosisCPU() -> Bool {
    let cpuString = runCommand("/usr/sbin/sysctl", arguments: ["-n", "machdep.cpu.brand_string"])
    if cpuString.contains("Intel") && cpuString.contains("Core") {
        let tokens = cpuString.components(separatedBy: CharacterSet(charactersIn: " -"))
        for token in tokens {
            let digits = token.prefix { $0.isNumber }
            if digits.count == 5, let gen = Int(digits.prefix(2)) {
                return gen >= 10 && gen <= 15
            } else if digits.count == 4, let gen = Int(digits.prefix(1)) {
                return gen >= 4
            }
        }
    }
    return false
}

func DiagnosisAppleIntel() -> (Bool, Bool) {
    let lpssI2C = runCommand("/usr/sbin/kextstat", arguments: ["-b", "com.apple.driver.AppleIntelLpssI2C"])
        .components(separatedBy: "\n").filter { !$0.isEmpty }
    let lpssController = runCommand("/usr/sbin/kextstat", arguments: ["-b", "com.apple.driver.AppleIntelLpssI2CController"])
        .components(separatedBy: "\n").filter { !$0.isEmpty }
    return (lpssI2C.count > 1, lpssController.count > 1)
}

func DiagnosisVoodooI2C() -> Bool {
    let out = runCommand("/usr/sbin/kextstat", arguments: ["-b", "com.alexandred.VoodooI2C"])
        .components(separatedBy: "\n").filter { !$0.isEmpty }
    return out.count > 1
}

func DiagnosisMT2() -> Bool {
    let out = runCommand("/usr/sbin/ioreg", arguments: ["-c", "AppleMultitouchDevice", "-r", "-d", "1"])
    if out.contains("AppleMultitouchDevice") || out.contains("MT2") {
        return true
    }
    let nubOut = runCommand("/usr/sbin/ioreg", arguments: ["-c", "VoodooI2CMT2ActuatorDevice", "-r", "-d", "1"])
    return nubOut.contains("VoodooI2CMT2ActuatorDevice")
}

func DiagnosisLog() -> (Bool, Bool, [String]) {
    let rawLog = runCommand("/usr/bin/log", arguments: [
        "show",
        "--predicate", "(eventMessage CONTAINS[c] \"VoodooI2C\") || (eventMessage CONTAINS[c] \"VoodooGPIO\")",
        "--last", "boot"
    ])
    let logLines = rawLog.components(separatedBy: "\n")
    var haveError = false
    var haveWarning = false
    var errors: [String] = []

    for line in logLines {
        if line.contains("Could not find GPIO controller") {
            haveError = true
            errors.append(NSLocalizedString("The GPIO controller enable patch has not been applied.", comment: ""))
        } else if line.contains("Pin cannot be used as IRQ") {
            haveError = true
            errors.append(NSLocalizedString("The GPIO pin for your device in the DSDT is likely wrong.", comment: ""))
        } else if line.contains("Could not get interrupt event source") {
            if line.contains("using polling instead") {
                haveWarning = true
                errors.append(NSLocalizedString("Device works in polling mode", comment: ""))
            } else {
                haveError = true
                errors.append(NSLocalizedString("Could not find either APIC or GPIO interrupts in your device's DSDT entry.", comment: ""))
            }
        } else if line.contains("Unknown Synopsys component type: 0xffffffff") {
            haveError = true
            errors.append(NSLocalizedString("The I2C controller patch has not been applied.", comment: ""))
        } else if line.contains("Found F12 but this protocol is not yet implemented") {
            haveError = true
            errors.append(NSLocalizedString("The Synaptics device implements F12 which is not yet supported by VoodooI2CSynaptics.", comment: ""))
        } else if line.contains("cannot be used as IRQ") {
            haveError = true
            errors.append(NSLocalizedString("GPIO Pin Out of range", comment: ""))
        } else if line.contains("slave address not acknowledged (7bit mode)") {
            haveError = true
            errors.append(NSLocalizedString("Slave Address Error", comment: ""))
        } else if line.contains("Could not get controller") {
            haveError = true
            errors.append(NSLocalizedString("Could not get controller", comment: ""))
        } else if line.contains("Warning: Error getting bus config, using defaults where necessary") {
            haveWarning = true
            errors.append(NSLocalizedString("Missing SSCN or FMCN bus speed config", comment: ""))
        }
    }

    var uniqueErrors: [String] = []
    for err in errors where !uniqueErrors.contains(err) {
        uniqueErrors.append(err)
    }
    return (haveError, haveWarning, uniqueErrors)
}
