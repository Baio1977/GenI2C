import Foundation
import IOKit

struct ACPIRenamePatch {
    let comment: String
    let base: String
    let findHex: String
    let replaceHex: String
    let findBase64: String
    let replaceBase64: String
}

class ACPIRename {
    static var loadedAMLData: Data? = nil
    static var originalDSDTPath: String = ""

    static func extractLiveDSDT() -> String? {
        let entry = IORegistryEntryFromPath(kIOMasterPortDefault, "IOService:/AppleACPIPlatformExpert")
        guard entry != 0 else { return nil }
        defer { IOObjectRelease(entry) }
        guard let tables = IORegistryEntryCreateCFProperty(entry, "ACPI Tables" as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue() as? [String: Data],
              let dsdtData = tables["DSDT"], dsdtData.count > 36 else { return nil }
        let tempAML = NSTemporaryDirectory() + "GenI2C_Live_DSDT.aml"
        let tempDSL = NSTemporaryDirectory() + "GenI2C_Live_DSDT.dsl"
        try? FileManager.default.removeItem(atPath: tempAML)
        try? FileManager.default.removeItem(atPath: tempDSL)
        do {
            try dsdtData.write(to: URL(fileURLWithPath: tempAML))
        } catch {
            return nil
        }
        loadedAMLData = dsdtData
        originalDSDTPath = tempAML
        if let iaslPath = Bundle.main.path(forResource: "iasl", ofType: nil) {
            let task = Process()
            task.launchPath = iaslPath
            task.arguments = ["-p", tempDSL, "-d", tempAML]
            task.launch()
            task.waitUntilExit()
        }
        return FileManager.default.fileExists(atPath: tempDSL) ? tempDSL : nil
    }

    static func registerInputFile(path: String) -> String {
        originalDSDTPath = path
        let url = URL(fileURLWithPath: path)
        if url.pathExtension.lowercased() == "aml" {
            loadedAMLData = try? Data(contentsOf: url)
            let tempDSL = NSTemporaryDirectory() + "GenI2C_input_DSDT.dsl"
            try? FileManager.default.removeItem(atPath: tempDSL)
            if let iaslPath = Bundle.main.path(forResource: "iasl", ofType: nil) {
                let task = Process()
                task.launchPath = iaslPath
                task.arguments = ["-p", tempDSL, "-d", path]
                task.launch()
                task.waitUntilExit()
            }
            return FileManager.default.fileExists(atPath: tempDSL) ? tempDSL : path
        } else {
            loadedAMLData = nil
            return path
        }
    }

    static func compileDSLIfNeeded(dslPath: String) -> Data? {
        if let cached = loadedAMLData, cached.count > 36 { return cached }
        for candidateBase in [originalDSDTPath, dslPath] where !candidateBase.isEmpty {
            let baseNoExt = URL(fileURLWithPath: candidateBase).deletingPathExtension().path
            for ext in ["aml", "AML"] {
                let candidate = baseNoExt + "." + ext
                if FileManager.default.fileExists(atPath: candidate),
                   let data = try? Data(contentsOf: URL(fileURLWithPath: candidate)),
                   data.count > 36 {
                    loadedAMLData = data
                    return data
                }
            }
        }
        return nil
    }

    static func generateUniqueRename(dsdtData: Data, target: String, replacement: String, deviceHint: String = "", acpiBasePath: String = "", isNameOp: Bool = false) -> ACPIRenamePatch? {
        guard target.count == 4, replacement.count == 4,
              let targetBytes = target.data(using: .ascii),
              let replaceBytes = replacement.data(using: .ascii) else { return nil }

        let cleanDev = String(deviceHint.trimmingCharacters(in: .whitespacesAndNewlines).suffix(4))

        // 1. Trova TUTTE le occorrenze di targetBytes (es. "_CRS") nel DSDT binario
        var allTargetOffsets: [Int] = []
        var range = dsdtData.startIndex..<dsdtData.endIndex
        while let found = dsdtData.range(of: targetBytes, options: [], in: range) {
            let off = found.lowerBound
            let prev = off > dsdtData.startIndex ? dsdtData[off - 1] : 0x00
            if prev != 0x2E && prev != 0x5E && prev != 0x5C && prev != 0x2F {
                allTargetOffsets.append(off)
            }
            range = found.upperBound..<dsdtData.endIndex
        }

        guard !allTargetOffsets.isEmpty else { return nil }

        // 2. Individua l'occorrenza di targetBytes subito dopo cleanDev (es. "TPD0")
        var chosenDevOffset: Int? = nil
        var chosenTargetOffset: Int? = nil
        if cleanDev.count == 4, let devBytes = cleanDev.data(using: .ascii) {
            var devRange = dsdtData.startIndex..<dsdtData.endIndex
            while let dFound = dsdtData.range(of: devBytes, options: [], in: devRange) {
                let dOff = dFound.lowerBound
                if let nextTarget = allTargetOffsets.first(where: { $0 > dOff }) {
                    chosenDevOffset = dOff
                    chosenTargetOffset = nextTarget
                    break
                }
                devRange = dFound.upperBound..<dsdtData.endIndex
            }
        }

        let targetOffset = chosenTargetOffset ?? allTargetOffsets[0]
        let prefix = cleanDev.isEmpty ? "" : "\(cleanDev): "

        // 3. Prima prova a cercare un pattern globalmente univoco corto (<= 32 byte) senza Base
        var leftPad = 0
        var rightPad = 0
        var expandLeft = true

        while (leftPad + 4 + rightPad) <= 32 {
            let start = max(dsdtData.startIndex, targetOffset - leftPad)
            let end = min(dsdtData.endIndex, targetOffset + 4 + rightPad)
            let slice = dsdtData[start..<end]

            if countOccurrences(of: slice, in: dsdtData) == 1 {
                var replaceData = Data(slice)
                let relOffset = targetOffset - start
                replaceData.replaceSubrange(relOffset..<(relOffset + 4), with: replaceBytes)

                return ACPIRenamePatch(
                    comment: "\(prefix)Change \(target) to \(replacement)",
                    base: "",
                    findHex: slice.map { String(format: "%02X", $0) }.joined(separator: " "),
                    replaceHex: replaceData.map { String(format: "%02X", $0) }.joined(separator: " "),
                    findBase64: Data(slice).base64EncodedString(),
                    replaceBase64: replaceData.base64EncodedString()
                )
            }

            if expandLeft && targetOffset - leftPad > dsdtData.startIndex {
                leftPad += 1
            } else if targetOffset + 4 + rightPad < dsdtData.endIndex {
                rightPad += 1
            } else {
                break
            }
            expandLeft.toggle()
        }

        // 4. Se il metodo è duplicato su dispositivi gemelli (es. TPD0 vs TPD1, dove anche corpnewt/ACPIRename fallisce),
        //    usa OpenCore `Base` (es. \_SB.PCI0.I2C1.TPD0) e calcola la firma corta univoca dentro quel dispositivo!
        let scopeStart = chosenDevOffset ?? max(dsdtData.startIndex, targetOffset - 16)
        let scopeEnd = min(dsdtData.endIndex, targetOffset + 256)
        let localScope = dsdtData[scopeStart..<scopeEnd]

        var lPad = isNameOp ? 1 : 3 // Include MethodOp (0x14 + PkgLength) o NameOp (0x08)
        var rPad = 1
        while (lPad + 4 + rPad) <= 24 {
            let s = max(scopeStart, targetOffset - lPad)
            let e = min(scopeEnd, targetOffset + 4 + rPad)
            let slice = dsdtData[s..<e]
            if countOccurrences(of: slice, in: localScope) == 1 {
                var replaceData = Data(slice)
                let relOffset = targetOffset - s
                replaceData.replaceSubrange(relOffset..<(relOffset + 4), with: replaceBytes)

                return ACPIRenamePatch(
                    comment: "\(prefix)Change \(target) to \(replacement)",
                    base: acpiBasePath,
                    findHex: slice.map { String(format: "%02X", $0) }.joined(separator: " "),
                    replaceHex: replaceData.map { String(format: "%02X", $0) }.joined(separator: " "),
                    findBase64: Data(slice).base64EncodedString(),
                    replaceBase64: replaceData.base64EncodedString()
                )
            }
            rPad += 1
        }
        return nil
    }

    private static func countOccurrences(of pattern: Data, in data: Data) -> Int {
        var count = 0
        var range = data.startIndex..<data.endIndex
        while let found = data.range(of: pattern, options: [], in: range) {
            count += 1
            if count > 1 { return count }
            range = found.upperBound..<data.endIndex
        }
        return count
    }
}
