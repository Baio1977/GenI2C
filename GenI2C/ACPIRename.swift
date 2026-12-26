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
    static var snippetCache: [String: Data] = [:]
    static var loadedAMLTables: [String: Data] = [:]
    static var originalDSDTPath: String = ""

    static func extractLiveDSDT() -> String? {
        let entry = IORegistryEntryFromPath(kIOMasterPortDefault, "IOService:/AppleACPIPlatformExpert")
        guard entry != 0 else { return nil }
        defer { IOObjectRelease(entry) }
        guard let tables = IORegistryEntryCreateCFProperty(entry, "ACPI Tables" as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue() as? [String: Data],
              let dsdtData = tables["DSDT"], dsdtData.count > 36 else { return nil }

        loadedAMLData = dsdtData
        loadedAMLTables.removeAll()

        let tempDir = NSTemporaryDirectory() + "GenI2C_Live_ACPI"
        try? FileManager.default.removeItem(atPath: tempDir)
        try? FileManager.default.createDirectory(atPath: tempDir, withIntermediateDirectories: true, attributes: nil)

        let mergedDSL = NSTemporaryDirectory() + "GenI2C_Live_DSDT.dsl"
        try? FileManager.default.removeItem(atPath: mergedDSL)
        originalDSDTPath = tempDir + "/DSDT.aml"

        var combinedDSL = ""
        let sortedKeys = tables.keys.sorted { a, b in
            if a == "DSDT" { return true }
            if b == "DSDT" { return false }
            return a < b
        }

        let iaslPath = Bundle.main.path(forResource: "iasl", ofType: nil)

        for key in sortedKeys {
            guard let tData = tables[key], tData.count > 36 else { continue }
            loadedAMLTables[key] = tData

            let safeName = key.replacingOccurrences(of: "/", with: "_")
            let amlPath = "\(tempDir)/\(safeName).aml"
            let dslPath = "\(tempDir)/\(safeName).dsl"
            try? tData.write(to: URL(fileURLWithPath: amlPath))

            if let iasl = iaslPath {
                let task = Process()
                task.launchPath = iasl
                task.arguments = ["-p", dslPath, "-d", amlPath]
                task.launch()
                task.waitUntilExit()
            }

            if let dslText = try? String(contentsOfFile: dslPath, encoding: .utf8) {
                combinedDSL += "\n// === ACPI_TABLE: \(key) ===\n" + dslText + "\n"
            }
        }

        guard !combinedDSL.isEmpty else { return nil }
        do {
            try combinedDSL.write(toFile: mergedDSL, atomically: true, encoding: .utf8)
            return mergedDSL
        } catch {
            return nil
        }
    }

    static func registerInputFile(path: String) -> String {
        return registerInputPaths(paths: [path]) ?? path
    }

    static func registerInputPaths(paths: [String]) -> String? {
        guard !paths.isEmpty else { return nil }
        loadedAMLData = nil
        snippetCache.removeAll()
        loadedAMLTables.removeAll()
        originalDSDTPath = paths[0]

        var allFiles: [URL] = []
        let fm = FileManager.default
        for p in paths {
            var isDir: ObjCBool = false
            if fm.fileExists(atPath: p, isDirectory: &isDir) {
                if isDir.boolValue {
                    if let items = try? fm.contentsOfDirectory(at: URL(fileURLWithPath: p), includingPropertiesForKeys: nil, options: [.skipsHiddenFiles]) {
                        allFiles.append(contentsOf: items)
                    }
                } else {
                    allFiles.append(URL(fileURLWithPath: p))
                }
            }
        }

        let acpiFiles = allFiles.filter { ["aml", "dsl", "asl"].contains($0.pathExtension.lowercased()) }
            .sorted { a, b in
                let aIsDSDT = a.lastPathComponent.uppercased().hasPrefix("DSDT")
                let bIsDSDT = b.lastPathComponent.uppercased().hasPrefix("DSDT")
                if aIsDSDT != bIsDSDT { return aIsDSDT }
                return a.lastPathComponent < b.lastPathComponent
            }

        guard !acpiFiles.isEmpty else { return paths[0] }

        // Caso singolo file .dsl / .asl (retrocompatibilità diretta)
        if acpiFiles.count == 1 && ["dsl", "asl"].contains(acpiFiles[0].pathExtension.lowercased()) {
            let singleURL = acpiFiles[0]
            originalDSDTPath = singleURL.path
            let baseNoExt = singleURL.deletingPathExtension().path
            for ext in ["aml", "AML"] {
                let candidate = baseNoExt + "." + ext
                if let data = try? Data(contentsOf: URL(fileURLWithPath: candidate)), data.count > 36 {
                    loadedAMLData = data
                    loadedAMLTables[singleURL.deletingPathExtension().lastPathComponent] = data
                    break
                }
            }
            return singleURL.path
        }

        let tempDir = NSTemporaryDirectory() + "GenI2C_Input_ACPI"
        try? fm.removeItem(atPath: tempDir)
        try? fm.createDirectory(atPath: tempDir, withIntermediateDirectories: true, attributes: nil)

        let mergedDSL = NSTemporaryDirectory() + "GenI2C_input_DSDT.dsl"
        try? fm.removeItem(atPath: mergedDSL)

        let iaslPath = Bundle.main.path(forResource: "iasl", ofType: nil)
        var combinedDSL = ""
        var processedBases = Set<String>()

        for fileURL in acpiFiles {
            let baseName = fileURL.deletingPathExtension().lastPathComponent
            let ext = fileURL.pathExtension.lowercased()

            if ext == "aml" {
                if let data = try? Data(contentsOf: fileURL), data.count > 36 {
                    loadedAMLTables[baseName] = data
                    if baseName.uppercased().hasPrefix("DSDT") || loadedAMLData == nil {
                        loadedAMLData = data
                        originalDSDTPath = fileURL.path
                    }
                    let dslOut = "\(tempDir)/\(baseName).dsl"
                    if let iasl = iaslPath {
                        let task = Process()
                        task.launchPath = iasl
                        task.arguments = ["-p", dslOut, "-d", fileURL.path]
                        task.launch()
                        task.waitUntilExit()
                    }
                    if let text = try? String(contentsOfFile: dslOut, encoding: .utf8) {
                        combinedDSL += "\n// === ACPI_TABLE: \(baseName) ===\n" + text + "\n"
                        processedBases.insert(baseName)
                    }
                }
            } else if (ext == "dsl" || ext == "asl") && !processedBases.contains(baseName) {
                // Cerca eventuale .aml affiancato nella stessa cartella
                let siblingAML = fileURL.deletingPathExtension().appendingPathExtension("aml")
                if let data = try? Data(contentsOf: siblingAML), data.count > 36 {
                    loadedAMLTables[baseName] = data
                    if baseName.uppercased().hasPrefix("DSDT") || loadedAMLData == nil {
                        loadedAMLData = data
                    }
                }
                if let text = try? String(contentsOf: fileURL, encoding: .utf8) {
                    combinedDSL += "\n// === ACPI_TABLE: \(baseName) ===\n" + text + "\n"
                    processedBases.insert(baseName)
                }
            }
        }

        if combinedDSL.isEmpty {
            return acpiFiles[0].path
        }
        try? combinedDSL.write(toFile: mergedDSL, atomically: true, encoding: .utf8)
        return mergedDSL
    }

    static func compileDSLIfNeeded(dslPath: String, deviceHint: String = "") -> Data? {
        if let cached = loadedAMLData, cached.count > 36 { return cached }
        let cacheKey = deviceHint.isEmpty ? "__DEFAULT__" : deviceHint
        if let snip = snippetCache[cacheKey], snip.count > 36 { return snip }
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
        // Estrae e compila SOLO il blocco Device (TPD0) in <10ms per evitare blocchi su DSDT OEM grandi
        let targetDSL = !originalDSDTPath.isEmpty ? originalDSDTPath : dslPath
        if !targetDSL.isEmpty,
           let dslText = try? String(contentsOfFile: targetDSL, encoding: .utf8),
           let iaslPath = Bundle.main.path(forResource: "iasl", ofType: nil) {
            let lines = dslText.components(separatedBy: "\n")
            var snippetLines: [String] = []
            var capturing = false
            var braceBalance = 0
            let cleanHint = String(deviceHint.trimmingCharacters(in: .whitespacesAndNewlines).suffix(4))
            let devPattern = cleanHint.isEmpty
                ? #"Device\s*\(\s*(TPD|TPL|TPA|TPN|ETP|TCP|STP|PTP|ELA|SYN|ALP|ATM|FTE|SHU)[0-9A-Z]\s*\)"#
                : "Device\\s*\\(\\s*" + NSRegularExpression.escapedPattern(for: cleanHint) + "\\s*\\)"
            for l in lines {
                if !capturing && l.range(of: devPattern, options: .regularExpression) != nil {
                    capturing = true
                }
                if capturing {
                    snippetLines.append(l)
                    braceBalance += l.filter { $0 == "{" }.count
                    braceBalance -= l.filter { $0 == "}" }.count
                    if braceBalance <= 0 && snippetLines.count > 2 {
                        break
                    }
                }
            }
            if !snippetLines.isEmpty {
                let miniDSL = "DefinitionBlock(\"\", \"SSDT\", 2, \"HACK\", \"TMP\", 0)\n{\n" + snippetLines.joined(separator: "\n") + "\n}\n"
                let tempDSL = NSTemporaryDirectory() + "GenI2C_mini_dev.dsl"
                let tempAML = NSTemporaryDirectory() + "GenI2C_mini_dev.aml"
                try? FileManager.default.removeItem(atPath: tempDSL)
                try? FileManager.default.removeItem(atPath: tempAML)
                try? miniDSL.write(toFile: tempDSL, atomically: true, encoding: .utf8)
                let task = Process()
                task.launchPath = iaslPath
                task.arguments = ["-f", "-p", tempAML, tempDSL]
                task.standardOutput = Pipe()
                task.standardError = Pipe()
                task.launch()
                task.waitUntilExit()
                if FileManager.default.fileExists(atPath: tempAML),
                   let data = try? Data(contentsOf: URL(fileURLWithPath: tempAML)),
                   data.count > 36 {
                    snippetCache[cacheKey] = data
                    return data
                }
            }
        }
        return nil
    }

    static func generateUniqueRename(dsdtData: Data, target: String, replacement: String, deviceHint: String = "", acpiBasePath: String = "", isNameOp: Bool = false) -> ACPIRenamePatch? {
        let cleanDev = String(deviceHint.trimmingCharacters(in: .whitespacesAndNewlines).suffix(4))

        // Se abbiamo più tabelle AML (DSDT + SSDT), cerca prima nella tabella che contiene il deviceHint (es. TPD0)
        if !loadedAMLTables.isEmpty {
            if cleanDev.count == 4, let devBytes = cleanDev.data(using: .ascii) {
                let sortedTables = loadedAMLTables.sorted { a, b in
                    if a.key == "DSDT" { return true }
                    if b.key == "DSDT" { return false }
                    return a.key < b.key
                }
                for (_, tableData) in sortedTables {
                    if tableData.range(of: devBytes) != nil {
                        if let patch = generateRenameInSingleTable(tableData: tableData, target: target, replacement: replacement, deviceHint: deviceHint, acpiBasePath: acpiBasePath, isNameOp: isNameOp) {
                            return patch
                        }
                    }
                }
            }
        }

        return generateRenameInSingleTable(tableData: dsdtData, target: target, replacement: replacement, deviceHint: deviceHint, acpiBasePath: acpiBasePath, isNameOp: isNameOp)
    }

    private static func generateRenameInSingleTable(tableData: Data, target: String, replacement: String, deviceHint: String = "", acpiBasePath: String = "", isNameOp: Bool = false) -> ACPIRenamePatch? {
        guard target.count == 4, replacement.count == 4,
              let targetBytes = target.data(using: .ascii),
              let replaceBytes = replacement.data(using: .ascii) else { return nil }

        let cleanDev = String(deviceHint.trimmingCharacters(in: .whitespacesAndNewlines).suffix(4))

        var allTargetOffsets: [Int] = []
        var range = tableData.startIndex..<tableData.endIndex
        while let found = tableData.range(of: targetBytes, options: [], in: range) {
            let off = found.lowerBound
            let prev = off > tableData.startIndex ? tableData[off - 1] : 0x00
            if prev != 0x2E && prev != 0x5E && prev != 0x5C && prev != 0x2F {
                if isNameOp {
                    if prev == 0x08 { allTargetOffsets.append(off) }
                } else {
                    let p2 = off >= tableData.startIndex + 2 ? tableData[off - 2] : 0x00
                    let p3 = off >= tableData.startIndex + 3 ? tableData[off - 3] : 0x00
                    if p2 == 0x14 || p3 == 0x14 {
                        allTargetOffsets.append(off)
                    }
                }
            }
            range = found.upperBound..<tableData.endIndex
        }

        guard !allTargetOffsets.isEmpty else { return nil }

        var chosenDevOffset: Int? = nil
        var chosenTargetOffset: Int? = nil
        if cleanDev.count == 4, let devBytes = cleanDev.data(using: .ascii) {
            var devRange = tableData.startIndex..<tableData.endIndex
            while let dFound = tableData.range(of: devBytes, options: [], in: devRange) {
                let dOff = dFound.lowerBound
                if let nextTarget = allTargetOffsets.first(where: { $0 > dOff }) {
                    chosenDevOffset = dOff
                    chosenTargetOffset = nextTarget
                    break
                }
                devRange = dFound.upperBound..<tableData.endIndex
            }
        }

        // Se abbiamo cercato un dispositivo specifico (es. TPD0) ma non esiste in questa tabella, evita di prendere un _CRS a caso
        if cleanDev.count == 4 && chosenTargetOffset == nil {
            return nil
        }

        let targetOffset = chosenTargetOffset ?? allTargetOffsets[0]
        let prefix = cleanDev.isEmpty ? "" : "\(cleanDev): "

        var leftPad = isNameOp ? 1 : 3
        var rightPad = isNameOp ? 1 : 4
        var expandLeft = true

        while (leftPad + 4 + rightPad) <= 32 {
            let start = max(tableData.startIndex, targetOffset - leftPad)
            let end = min(tableData.endIndex, targetOffset + 4 + rightPad)
            let slice = tableData[start..<end]

            // Verifica che la slice sia univoca non solo nella tabella corrente, ma su tutte le tabelle ACPI caricate!
            let totalMatches = loadedAMLTables.isEmpty
                ? countOccurrences(of: slice, in: tableData)
                : loadedAMLTables.values.reduce(0) { $0 + countOccurrences(of: slice, in: $1) }

            if totalMatches == 1 {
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

            if expandLeft && targetOffset - leftPad > tableData.startIndex {
                leftPad += 1
            } else if targetOffset + 4 + rightPad < tableData.endIndex {
                rightPad += 1
            } else {
                break
            }
            expandLeft.toggle()
        }

        let scopeStart = chosenDevOffset ?? max(tableData.startIndex, targetOffset - 16)
        let scopeEnd = min(tableData.endIndex, targetOffset + 256)
        let localScope = tableData[scopeStart..<scopeEnd]

        var lPad = isNameOp ? 1 : 3
        var rPad = 1
        while (lPad + 4 + rPad) <= 24 {
            let s = max(scopeStart, targetOffset - lPad)
            let e = min(scopeEnd, targetOffset + 4 + rPad)
            let slice = tableData[s..<e]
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


struct DetectedI2CDevice: Equatable {
    let name: String
    let bus: String
    let source: String
    let kind: String
}

extension ACPIRename {
    static func scanLiveIOACPIPlane() -> [DetectedI2CDevice] {
        var foundDevices: [DetectedI2CDevice] = []
        var iterator: io_iterator_t = 0
        guard IORegistryCreateIterator(kIOMasterPortDefault, "IOACPIPlane", IOOptionBits(kIORegistryIterateRecursively), &iterator) == KERN_SUCCESS else {
            return []
        }
        defer { IOObjectRelease(iterator) }

        var entry = IOIteratorNext(iterator)
        while entry != 0 {
            defer {
                IOObjectRelease(entry)
                entry = IOIteratorNext(iterator)
            }
            var nameBuffer = [CChar](repeating: 0, count: 128)
            guard IORegistryEntryGetName(entry, &nameBuffer) == KERN_SUCCESS else { continue }
            let rawName = String(cString: nameBuffer)
            let cleanName = rawName.components(separatedBy: "@").first?.trimmingCharacters(in: .whitespacesAndNewlines) ?? rawName

            if cleanName.count == 4, cleanName.hasPrefix("I2C"), let busChar = cleanName.last, "01234567".contains(busChar) {
                let busIdx = String(busChar)
                var childIter: io_iterator_t = 0
                if IORegistryEntryGetChildIterator(entry, "IOACPIPlane", &childIter) == KERN_SUCCESS {
                    defer { IOObjectRelease(childIter) }
                    var child = IOIteratorNext(childIter)
                    while child != 0 {
                        defer {
                            IOObjectRelease(child)
                            child = IOIteratorNext(childIter)
                        }
                        var childBuf = [CChar](repeating: 0, count: 128)
                        if IORegistryEntryGetName(child, &childBuf) == KERN_SUCCESS {
                            let childRaw = String(cString: childBuf)
                            let childClean = childRaw.components(separatedBy: "@").first?.trimmingCharacters(in: .whitespacesAndNewlines) ?? childRaw
                            if childClean.count == 4,
                               !childClean.hasPrefix("I2C"),
                               !childClean.hasPrefix("UCM"),
                               childClean.range(of: #"^[A-Z0-9]{4}$"#, options: .regularExpression) != nil {
                                let kind = classifyDeviceKind(name: childClean, snippet: "")
                                let dev = DetectedI2CDevice(name: childClean, bus: busIdx, source: "IOACPIPlane", kind: kind)
                                if !foundDevices.contains(dev) {
                                    foundDevices.append(dev)
                                }
                            }
                        }
                    }
                }
            }
        }
        return foundDevices
    }

    static func scanDSDTDevices(dslText: String) -> [DetectedI2CDevice] {
        var results: [DetectedI2CDevice] = []
        let lines = dslText.components(separatedBy: "\n")
        var currentBus = ""
        var i = 0
        while i < lines.count {
            let line = lines[i]
            for b in ["0", "1", "2", "3", "4", "5", "6", "7"] {
                if line.contains("I2C\(b)") && (line.contains("Scope (") || line.contains("Device (")) {
                    currentBus = b
                }
            }
            if let devRange = line.range(of: #"Device\s*\(\s*([A-Z0-9]{4})\s*\)"#, options: .regularExpression) {
                let matchedStr = String(line[devRange])
                let devName = matchedStr.replacingOccurrences(of: #"Device\s*\(\s*|\s*\)"#, with: "", options: .regularExpression)
                if !devName.hasPrefix("I2C") && devName != "PCI0" && devName != "PC00" && devName != "GPI0" {
                    var block: [String] = [line]
                    var j = i + 1
                    var braceBalance = line.filter { $0 == "{" }.count - line.filter { $0 == "}" }.count
                    var started = braceBalance > 0
                    while j < lines.count {
                        let l = lines[j]
                        block.append(l)
                        let opens = l.filter { $0 == "{" }.count
                        let closes = l.filter { $0 == "}" }.count
                        if opens > 0 { started = true }
                        braceBalance += opens - closes
                        j += 1
                        if started && braceBalance <= 0 { break }
                    }
                    let body = block.joined(separator: "\n")
                    let isI2CHID = body.contains("PNP0C50") || body.lowercased().contains("3cdff6f7-4267-4555-ad05-b30a3d8938de")
                    let isHardDisabled = body.range(of: #"Method\s*\(\s*_STA[\s\S]{0,80}\{\s*Return\s*\(\s*Zero\s*\)\s*\}"#, options: .regularExpression) != nil
                    if isI2CHID && !isHardDisabled {
                        var detectedBus = currentBus
                        if let busMatch = body.range(of: #"_SB_?\.(?:PCI0|PC00)\.I2C([0-7])"#, options: .regularExpression) {
                            let s = String(body[busMatch])
                            if let last = s.last { detectedBus = String(last) }
                        }
                        let kind = classifyDeviceKind(name: devName, snippet: body)
                        let dev = DetectedI2CDevice(name: devName, bus: detectedBus.isEmpty ? "?" : detectedBus, source: "DSDT", kind: kind)
                        if !results.contains(dev) {
                            results.append(dev)
                        }
                    }
                    i = j
                    continue
                }
            }
            i += 1
        }
        return results
    }

    private static func classifyDeviceKind(name: String, snippet: String) -> String {
        if name.hasPrefix("TPL") || name == "TPNL" || snippet.contains("TouchScreen") || snippet.contains("Digitizer") {
            return "Touchscreen / Pen"
        }
        if name == "SHUB" {
            return "Sensor Hub"
        }
        return "Touchpad"
    }
}
