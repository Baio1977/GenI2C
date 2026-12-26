//
//  AppDelegate.swift
//  GenI2C
//
//  Created by 梁怀宇 on 2019/5/26.
//  Copyright © 2019 梁怀宇. All rights reserved.
//

import Cocoa

var CPUInfo:String = "", NativeDeviceName:String = "", NativePin = "", isVooLoaded:Bool = false, isNameFound:Bool = false, isPinFound:Bool = false
var PCIRoot:String = "PCI0", GPI0Path:String = "\\_SB.PCI0.GPI0"
var HasGNUMInINI:Bool = false, GPI0NeedsXSTA:Bool = false, GPI0HasGPEN:Bool = true, GPI0HasGPHD:Bool = true, GPI0ExtraOneVars: [String] = []
var NeedsSkylakeI2CPowerFix:Bool = false, SkylakeSB1Var:String = "", SkylakeHelperScope:String = "\\_SB.PCI0" 
var AutoDetectedDevices: [DetectedI2CDevice] = []
var IsAutoFlowActive: Bool = false
var TPAD:String = "", Device:String = "", DSDTFile:String = "", Paranthesesopen:String = "", Paranthesesclose:String = "", DSDTLine:String = "", scope:String = "", Spacing:String = "", APICNAME:String = "", SLAVName:String = "", GPIONAME:String = "", APICPin:String = "", HexTPAD:String = "", BlockBus:String = "", HexBlockBus:String = "", FolderPath:String = "\(NSHomeDirectory())/Desktop/GenI2C-Interrupt", BlockSSDT = [String](repeating: "", count: 16), GPI0SSDT = [String](repeating: "", count: 16), ScopeSelect:String = "", RenameFile:String = "", HexI2C:String = "", HexI2X:String = ""
var ManualGPIO = [String](repeating: "", count: 9), ManualAPIC = [String](repeating: "", count: 7),  ManualSPED = [String](repeating: "", count: 2), CRSInfo = [String](), OrigCRSInfo = [String](), CNL_H_SPED = [String](repeating: "", count: 48), Code = [String](), lines = [String](), IfLLess = [String](repeating: "", count: 6), IfLEqual = [String](repeating: "", count: 6), If2Brackets = [String](repeating: "", count: 6), MultiScope = [String](repeating: "", count: 6)
var Matched:Bool = false, CRSPatched:Bool = false, ExUSTP:Bool = false, ExSSCN:Bool = false, ExFMCN:Bool = false, ExAPIC:Bool = false, ExSLAV:Bool = false, ExGPIO:Bool = false, CatchSpacing:Bool = false, APICNameLineFound:Bool = false, SLAVNameLineFound:Bool = false, GPIONameLineFound:Bool = false, InterruptEnabled:Bool = false, PollingEnabled:Bool = false, Hetero:Bool = false, BlockI2C:Bool = false, ExI2CM:Bool = false, ExBADR:Bool = false, ExADR0:Bool = false,ExHID2:Bool = false, ExTPID:Bool = false, ExTPLF:Bool = false, ExTPDF:Bool = false, LLess:Bool = false, LEqual:Bool = false, If2BracketsBool:Bool = false, MultiTPAD:Bool = false, MultiScopeBool:Bool = false
var line:Int = 0, i:Int = 0, n:Int = 0, total:Int = 0, APICPinLine:Int = 0, GPIOPinLine:Int = 0, APICPIN:Int = 0, GPIOPIN:Int = 0, GPIOPIN2:Int = 0, GPIOPIN3:Int = 0, APICNameLine:Int = 0, SLAVNameLine:Int = 0, GPIONAMELine:Int = 0, CheckConbLine:Int = 0, Choice:Int = -1, preChoice:Int = -1, ScopeLine:Int = 0, count:Int = 0, CRSLocation:Int = 0, CheckSLAVLocation:Int = 0, CPUChoice:Int = -1, MultiScopeCount:Int = 0, MultiTPADLineCount = [Int](repeating: 0, count: 6), MultiTPADLineCountIndex:Int = 0, MultiTPADUSRSelect:Int = 0, TargetTPAD:Int = 0

@NSApplicationMain
class AppDelegate: NSObject, NSApplicationDelegate, NSTextFieldDelegate {

    @IBOutlet weak var mainWindow: NSWindow!
    @IBOutlet weak var VerboseWindow: NSWindow!
    @IBOutlet weak var window: NSWindow!
    @IBOutlet weak var DSDTPath: NSTextField!
    @IBOutlet weak var TabView: NSTabView!
    @IBOutlet weak var Next1: NSButton!
    @IBOutlet weak var Next2: NSButton!
    @IBOutlet weak var Next3: NSButton!
    @IBOutlet weak var Next4: NSButton!
    @IBOutlet weak var DeviceName: NSTextField!
    @IBOutlet weak var Verbose: NSScrollView!
    @IBOutlet weak var InputAPICPin: NSView!
    @IBOutlet weak var APICPinText: NSTextField!
    @IBOutlet weak var Warning: NSTextField!
    @IBOutlet var VerboseTextView: NSTextView!
    @IBOutlet var RenameLabel: NSTextView!
    @IBOutlet weak var StateLabel: NSTextField!
    @IBOutlet weak var VersionLabel: NSTextField!
    @IBOutlet weak var IONameLabel: NSTextField!
    @IBOutlet weak var ModeLabel: NSTextField!
    @IBOutlet weak var PinLabel: NSTextField!
    @IBOutlet weak var DeviceNameLabel: NSTextField!
    @IBOutlet weak var CPUModelLabel: NSTextField!
    @IBOutlet weak var SatelliteLabel: NSTextField!
    @IBOutlet weak var SelectDeviceView: NSView!
    @IBOutlet weak var ScopeRadio0: NSButton!
    @IBOutlet weak var ScopeRadio1: NSButton!
    @IBOutlet weak var ScopeRadio2: NSButton!
    @IBOutlet weak var ScopeRadio3: NSButton!
    @IBOutlet weak var AMLPath: NSTextField!
    @IBOutlet weak var Decomplie: NSButton!
    @IBOutlet var DisassemblerVerbose: NSTextView!
    @IBOutlet weak var MainTab: NSTabView!
    @IBOutlet weak var Information: NSTabViewItem!
    @IBOutlet weak var GenSSDTTab: NSTabViewItem!
    @IBOutlet weak var Disassembler: NSTabViewItem!
    @IBOutlet weak var About: NSTabViewItem!
    @IBOutlet weak var Gen4ThisComputer: NSButton!
    @IBOutlet weak var IssueLabel: NSTextFieldCell!
    @IBOutlet weak var GenStep2: NSTabViewItem!
    @IBOutlet weak var GenStep4: NSTabViewItem!
    @IBOutlet weak var Diagnosis: NSTabViewItem!
    @IBOutlet weak var Indicator1: NSProgressIndicator!
    @IBOutlet weak var Indicator2: NSProgressIndicator!
    @IBOutlet weak var Indicator3: NSProgressIndicator!
    @IBOutlet weak var Indicator4: NSProgressIndicator!
    @IBOutlet weak var Indicator5: NSProgressIndicator!
    @IBOutlet weak var Indicator6: NSProgressIndicator!
    @IBOutlet weak var State1: NSImageView!
    @IBOutlet weak var State2: NSImageView!
    @IBOutlet weak var State3: NSImageView!
    @IBOutlet weak var State4: NSImageView!
    @IBOutlet weak var State5: NSImageView!
    @IBOutlet weak var State6: NSImageView!
    @IBOutlet var ErrorLabel: NSTextView!
    @IBOutlet weak var DiagnosisScrollView: NSScrollView!
    @IBOutlet weak var Version: NSTextField!
    
    let SelectDevice = NSAlert()
    var alert = NSAlert()
    
    @IBAction func InformationClick(_ sender: Any) {
        MainTab.selectTabViewItem(Information)
    }
    
    @IBAction func GenSSDTClick(_ sender: Any) {
        MainTab.selectTabViewItem(GenSSDTTab)
    }
    
    @IBAction func DiagnosisClick(_ sender: Any) {
        MainTab.selectTabViewItem(Diagnosis)
    }
    
    @IBAction func DisassemblerClick(_ sender: Any) {
        MainTab.selectTabViewItem(Disassembler)
    }
    
    @IBAction func SelectMode(_ sender: Any) {
        Choice = (sender as! NSButton).tag
        Next4.isEnabled = true
    }
    
    @IBAction func AboutClick(_ sender: Any) {
        MainTab.selectTabViewItem(About)
    }
    
    @IBAction func SelectDevice(_ sender: Any) {
        MultiTPADUSRSelect = (sender as! NSButton).tag
        scope = MultiScope[MultiTPADUSRSelect]
        SelectDevice.buttons[0].isEnabled = true
        verbose(text: "Choice : \((sender as! NSButton).tag)")
    }
    
        @IBAction func SelectPresetDevice(_ sender: NSPopUpButton) {
        if let title = sender.selectedItem?.title {
            let cleanTitle = title.replacingOccurrences(of: "★ ", with: "")
            if cleanTitle.count >= 4 {
                let code = String(cleanTitle.prefix(4))
                DeviceName.stringValue = code
                TPAD = code
                Device = "Device (\(TPAD))"
                Next2.isEnabled = true
            }
        }
    }

    @IBAction func SelectCPU(_ sender: Any) {
        CPUChoice = (sender as! NSButton).tag
        Next3.isEnabled = true
    }
    
    @IBAction func InputAPICPin(_ sender: Any) {
        if APICPinText.stringValue.count >= 2 {
            let index = APICPinText.stringValue.index(APICPinText.stringValue.startIndex, offsetBy: 2)
            if String(APICPinText.stringValue[..<index]) == "0x" && APICPinText.stringValue.count == 4  {
                if Int(strtoul(APICPinText.stringValue, nil, 16)) >= 24 && Int(strtoul(APICPinText.stringValue, nil, 16)) <= 119 {
                    alert.buttons[0].isEnabled = true
                    Warning.stringValue = ""
                    APICPin = APICPinText.stringValue
                    APICPIN = Int(strtoul(APICPin, nil, 16))
                    verbose(text: "APIC Pin you input is \(APICPin)\n")
                } else {
                    alert.buttons[0].isEnabled = false
                    Warning.stringValue = NSLocalizedString("APIC Pin should be between 0x18 and 0x77", comment: "")
                }
            } else {
                alert.buttons[0].isEnabled = false
            }
        } else {
            alert.buttons[0].isEnabled = false
        }
    }
    
    @IBAction func SelectDSDTButtom(_ sender: Any) {
        let openPanel:NSOpenPanel = NSOpenPanel()
        openPanel.canChooseDirectories = true
        openPanel.canChooseFiles = true
        openPanel.allowedFileTypes = ["aml", "dsl", "asl"]
        openPanel.allowsMultipleSelection = true
        openPanel.orderFrontRegardless()
        openPanel.beginSheetModal(for: window, completionHandler: {result in
            if (result == NSApplication.ModalResponse.OK)
            {
                let paths = openPanel.urls.map { $0.path }
                openPanel.close()
                if let registered = ACPIRename.registerInputPaths(paths: paths) {
                    DSDTFile = registered
                    self.DSDTPath.stringValue = paths.count == 1 ? paths[0] : "\(paths.count) ACPI files selected"
                    self.verbose(text: "Loaded ACPI input: \(registered)\n")
                    self.Next1.isEnabled = true
                }
            }
        })
    }

    @IBAction func Gen4ThisComputerAction(_ sender: NSButton) {
        if sender.state == .on {
            if DSDTFile.isEmpty || DSDTPath.stringValue.hasPrefix("Live BIOS DSDT") {
                if let liveDSL = ACPIRename.extractLiveDSDT() {
                    DSDTFile = liveDSL
                    DSDTPath.stringValue = "Live BIOS DSDT (\(NativeDeviceName))"
                    Next1.isEnabled = true
                    verbose(text: "Extracted Live BIOS DSDT: \(liveDSL)\n")
                } else {
                    sender.state = .off
                    Pop_up(messageText: NSLocalizedString("Warning", comment: ""), informativeText: "Unable to extract Live BIOS DSDT. Please select a DSDT file manually.")
                }
            } else {
                Next1.isEnabled = true
            }
        } else {
            if DSDTPath.stringValue.hasPrefix("Live BIOS DSDT") {
                DSDTFile = ""
                DSDTPath.stringValue = ""
                ACPIRename.loadedAMLData = nil
                ACPIRename.originalDSDTPath = ""
                Next1.isEnabled = false
            }
        }
    }

    func detectCPUChoiceAutomatically(dsdtText: String) -> Int {
        let cleanCPU = CPUInfo.trimmingCharacters(in: .whitespacesAndNewlines)
        var CPUModel = ""
        if let range = cleanCPU.range(of: #"i[3579]-([0-9]{4,5}[A-Z0-9]*)"#, options: .regularExpression) {
            let token = String(cleanCPU[range])
            if let dash = token.firstIndex(of: "-") {
                CPUModel = String(token[token.index(after: dash)...])
            }
        }
        if Gen4ThisComputer.state.rawValue == 1 && !CPUModel.isEmpty {
            if CPUModel.hasPrefix("4") || CPUModel.hasPrefix("5") { return 3 }
            if CPUModel.hasPrefix("6") { return 0 }
            if CPUModel.hasPrefix("7") { return 1 }
            if CPUModel.hasPrefix("8") {
                if CPUModel.hasSuffix("H") { return 1 }
                if CPUModel.hasPrefix("8130") || CPUModel.hasPrefix("8250") || CPUModel.hasPrefix("8350") || CPUModel.hasPrefix("8550") || CPUModel.hasPrefix("8650") {
                    return 1
                }
                if CPUModel.hasSuffix("U") { return 2 }
            }
            if CPUModel.hasPrefix("9") { return 1 }
            if CPUModel.count >= 5, let gen = Int(CPUModel.prefix(2)), gen >= 10 && gen <= 15 {
                if CPUModel.hasSuffix("U") || CPUModel.hasSuffix("P") || CPUModel.contains("G") { return 2 }
                return 1
            }
        }
        let hasPC00 = dsdtText.range(of: #"Device\s*\(\s*PC00\b"#, options: .regularExpression) != nil
        if hasPC00 { return 2 }
        if dsdtText.contains("0x9D60") || dsdtText.contains("0xA160") { return 0 }
        if dsdtText.contains("0xA368") || dsdtText.contains("0x02E8") || dsdtText.contains("0x06E8") || dsdtText.contains("0x9DC5") { return 2 }
        return -1
    }

    func populateDetectedDevicesInDropdown(_ devices: [DetectedI2CDevice], hideGenericPresets: Bool) {
        guard let step2View = GenStep2.view else { return }
        func findPopUp(in view: NSView) -> NSPopUpButton? {
            if let pop = view as? NSPopUpButton { return pop }
            for sub in view.subviews {
                if let found = findPopUp(in: sub) { return found }
            }
            return nil
        }
        guard let popUp = findPopUp(in: step2View), let menu = popUp.menu else { return }
        for item in menu.items where item.tag == 999 {
            menu.removeItem(item)
        }
        for item in menu.items where item.tag != 999 && item != menu.items.first {
            item.isHidden = hideGenericPresets && !devices.isEmpty
        }
        guard !devices.isEmpty else {
            if let first = menu.items.first { popUp.select(first) }
            return
        }
        var firstItem: NSMenuItem? = nil
        for (idx, dev) in devices.enumerated() {
            let item = NSMenuItem(
                title: "★ \(dev.name) (\(dev.source == "IOACPIPlane" ? "Active" : "DSDT") on I2C\(dev.bus) - \(dev.kind))",
                action: #selector(SelectPresetDevice(_:)),
                keyEquivalent: ""
            )
            item.target = self
            item.tag = 999
            item.toolTip = "Detected via \(dev.source) on bus I2C\(dev.bus)"
            menu.insertItem(item, at: 1 + idx)
            if idx == 0 { firstItem = item }
        }
        if let first = firstItem, let firstDev = devices.first {
            popUp.select(first)
            DeviceName.stringValue = firstDev.name
            TPAD = firstDev.name
            Device = "Device (\(firstDev.name))"
            Next2.isEnabled = true
        }
    }

    func updateAutoDetectSummaryInStep4() {
        let cpuNames = [
            0: "6th Gen Skylake",
            1: "7th Gen Kaby Lake / 8th Gen Kaby Lake-R & H/S/K",
            2: "8th-14th Gen U/P/G/H (Whiskey/Comet/Tiger/Alder/Raptor Lake)",
            3: "Manual / Custom"
        ]
        let cpuDesc = cpuNames[CPUChoice] ?? "Unknown"
        let busDesc = scope.isEmpty ? (AutoDetectedDevices.first(where: { $0.name == TPAD })?.bus ?? "Auto") : scope
        let srcDesc = (Gen4ThisComputer.state.rawValue == 1) ? "Live BIOS + IOACPIPlane" : "DSDT.dsl"

        var summary = "======================================\n"
        summary += "  AUTO-DETECTED CONFIGURATION\n"
        summary += "======================================\n"
        summary += "  • Target Device:  \(TPAD) (Bus I2C\(busDesc))\n"
        summary += "  • PCI Root Bus:   \(PCIRoot)\n"
        summary += "  • CPU Profile:    \(cpuDesc)\n"
        summary += "  • Detection Mode: \(srcDesc)\n\n"
        summary += "Choose Interrupt or Polling above and click Generate.\n"
        summary += "(Click 'Back' to select a different device or CPU manually)"
        RenameLabel.string = summary
    }

    @IBAction func Next1(_ sender: Any) {
        IsAutoFlowActive = false
        AutoDetectedDevices.removeAll()

        if Gen4ThisComputer.state.rawValue == 1 && DSDTFile.isEmpty {
            if let liveDSL = ACPIRename.extractLiveDSDT() {
                DSDTFile = liveDSL
                DSDTPath.stringValue = "Live BIOS DSDT (\(NativeDeviceName))"
            }
        }

        let dsdtText = (try? String(contentsOfFile: DSDTFile, encoding: .utf8)) ?? ""
        var detected: [DetectedI2CDevice] = []
        if Gen4ThisComputer.state.rawValue == 1 {
            detected = ACPIRename.scanLiveIOACPIPlane()
            if detected.isEmpty && !dsdtText.isEmpty {
                detected = ACPIRename.scanDSDTDevices(dslText: dsdtText)
            }
        } else if !dsdtText.isEmpty {
            detected = ACPIRename.scanDSDTDevices(dslText: dsdtText)
        }
        detected.sort { a, b in
            if a.kind != b.kind { return a.kind == "Touchpad" }
            return a.name < b.name
        }
        AutoDetectedDevices = detected

        let autoCPU = detectCPUChoiceAutomatically(dsdtText: dsdtText)
        if autoCPU != -1 {
            CPUChoice = autoCPU
            Next3.isEnabled = true
            if TabView.tabViewItems.count > 2, let cpuView = TabView.tabViewItems[2].view {
                func syncCPURadios(in view: NSView) {
                    if let btn = view as? NSButton, btn.action == #selector(SelectCPU(_:)) {
                        btn.state = (btn.tag == autoCPU) ? .on : .off
                    }
                    for sub in view.subviews { syncCPURadios(in: sub) }
                }
                syncCPURadios(in: cpuView)
            }
        }

        if Gen4ThisComputer.state.rawValue == 1 {
            if detected.count == 1 {
                let onlyDev = detected[0]
                TPAD = onlyDev.name
                Device = "Device (\(TPAD))"
                HexTPAD = Data(TPAD.utf8).map { String(format: "%02x", $0) }.joined()
                IsAutoFlowActive = true
                if CPUChoice != -1 {
                    Countline()
                } else {
                    TabView.selectTabViewItem(GenStep2)
                }
            } else {
                IsAutoFlowActive = true
                populateDetectedDevicesInDropdown(detected, hideGenericPresets: true)
                TabView.selectTabViewItem(GenStep2)
            }
        } else {
            IsAutoFlowActive = false
            populateDetectedDevicesInDropdown(detected, hideGenericPresets: false)
            TabView.selectTabViewItem(GenStep2)
        }
    }

    @IBAction func Next3(_ sender: Any) {
        guard CPUChoice != -1 else { return }
        TabView.selectNextTabViewItem(Any?.self)
    }
    
    @IBAction func Next2(_ sender: Any) {
        guard !TPAD.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        verbose(text: "\nDevice: \(TPAD)\n")
        HexTPAD = Data(TPAD.utf8).map{String(format: "%02x", $0)}.joined()
        verbose(text: "\(HexTPAD)\n")
        Countline()
    }
    
    @IBAction func Next4(_ sender: Any) {
        guard Choice == 0 || Choice == 1 else { return }
        TabView.selectNextTabViewItem(Any?.self)
        if Choice == 0 {
            FolderPath = "\(NSHomeDirectory())/Desktop/GenI2C-Interrupt"
            verbose(text: "Selection: Interrupt (APIC or GPIO)\n")
        } else {
            FolderPath = "\(NSHomeDirectory())/Desktop/GenI2C-Polling"
            verbose(text: "Selection: Polling\n")
        }
        preChoice = Choice
        CRSPatched = false
        Analysis2()
    }
    @IBAction func Back2(_ sender: Any) {
        TabView.selectPreviousTabViewItem(Any?.self)
    }
    @IBAction func Back3(_ sender: Any) {
        TabView.selectPreviousTabViewItem(Any?.self)
    }
    @IBAction func Back4(_ sender: Any) {
        if IsAutoFlowActive {
            IsAutoFlowActive = false
            populateDetectedDevicesInDropdown(AutoDetectedDevices, hideGenericPresets: false)
            TabView.selectTabViewItem(GenStep2)
        } else {
            TabView.selectPreviousTabViewItem(Any?.self)
        }
    }
    
    func Countline() {
        print("Countline()")
        verbose(text: "Start func : Countline()")
        let readHandler =  FileHandle(forReadingAtPath: DSDTFile)
        let data = readHandler?.readDataToEndOfFile()
        let readString = String(data: data!, encoding: String.Encoding.utf8)
        Matched = false
        MultiTPAD = false
        MultiScopeBool = false
        MultiScopeCount = 0
        MultiScope = [String](repeating: "", count: 6)
        MultiTPADLineCountIndex = 0
        MultiTPADLineCount = [Int](repeating: 0, count: 6)
        line = 0
        lines = (readString?.components(separatedBy: "\n"))!
        count = lines.count
        ExUSTP = false
        ExSSCN = false
        ExFMCN = false
        Paranthesesopen = ""
        Paranthesesclose = ""
        total = 0
        if ACPIRename.loadedAMLTables.isEmpty && !ACPIRename.originalDSDTPath.lowercased().hasSuffix(".aml") {
            ACPIRename.loadedAMLData = nil
        }
        PCIRoot = (readString!.range(of: #"Device\s*\(\s*PC00\s*\)"#, options: .regularExpression) != nil) ? "PC00" : "PCI0"
        if readString!.contains("Scope (_SB)\n    {\n        Device (GPI0)") || readString!.contains("Scope (\\_SB)\n    {\n        Device (GPI0)") || readString!.contains("Scope (_SB.GPI0)") || readString!.contains("Scope (\\_SB.GPI0)") {
            GPI0Path = "\\_SB.GPI0"
        } else {
            GPI0Path = "\\_SB.\(PCIRoot).GPI0"
        }
        ExAPIC = false
        ExSLAV = false
        ExGPIO = false
        ExI2CM = false
        CRSPatched = false
        Hetero = false
        APICNameLineFound = false
        SLAVNameLineFound = false
        GPIONameLineFound = false
        CatchSpacing = false
        scope = ""
        TargetTPAD = 0
        APICPIN = 0
        GPIOPIN = 0
        OrigCRSInfo = []
        HasGNUMInINI = false
        GPI0HasGPEN = true
        GPI0HasGPHD = true
        GPI0NeedsXSTA = false
        GPI0ExtraOneVars = []
        if let gpi0Range = readString!.range(of: #"Device\s*\(\s*GPI0\s*\)\s*\{[\s\S]{0,1500}"#, options: .regularExpression) {
            let gpi0Snippet = String(readString![gpi0Range])
            GPI0HasGPEN = gpi0Snippet.contains("GPEN")
            GPI0HasGPHD = gpi0Snippet.contains("GPHD")
            for candidateVar in ["SBRG", "GPDI"] where gpi0Snippet.contains(candidateVar) {
                if !GPI0ExtraOneVars.contains(candidateVar) {
                    GPI0ExtraOneVars.append(candidateVar)
                }
            }
            if !GPI0HasGPEN && !GPI0HasGPHD && GPI0ExtraOneVars.isEmpty {
                GPI0HasGPEN = true
                GPI0HasGPHD = true
            }
        }
        var currentParentI2C:String = ""
        while line < count
        {
            DSDTLine = lines[line]
            line += 1
            for busIdx in ["0", "1", "2", "3", "4", "5"] {
                if DSDTLine.contains("I2C\(busIdx)") && (DSDTLine.contains("Scope (") || DSDTLine.contains("Device (")) {
                    currentParentI2C = busIdx
                }
            }
            if DSDTLine.contains("If (USTP)"){
                verbose(text: "Found for USTP in DSDT at line \(line)\n")
                ExUSTP = true
            }
            if DSDTLine.contains("SSCN"){
                verbose(text: "Found for SSCN in DSDT at line \(line)\n")
                ExSSCN = true
            }
            if DSDTLine.contains("FMCN"){
                verbose(text: "Found for FMCN in DSDT at line \(line)\n")
                ExFMCN = true
            }
            var spaceopen, spaceclose, startline:Int
            if DSDTLine.contains(Device){
                if Matched {
                    MultiTPAD = true
                    MultiScopeBool = false
                    total = 0
                }
                verbose(text: "Found for \(Device) in DSDT at line \(line)\n")
                startline = line
                Paranthesesopen = lines[line]
                line += 1
                spaceopen = Paranthesesopen.positionOf(sub: "{")
                repeat{
                    Paranthesesclose = lines[line]
                    line += 1
                    spaceclose = Paranthesesclose.positionOf(sub: "}")
                    let i2cTag = "_SB.\(PCIRoot).I2C"
                    if Paranthesesclose.contains(i2cTag) {
                        let detectedBus = String(Paranthesesclose[Paranthesesclose.index(Paranthesesclose.startIndex ,offsetBy: Paranthesesclose.positionOf(sub: i2cTag) + i2cTag.count)])
                        if MultiScopeBool {
                            if MultiScope[MultiScopeCount - 1] != detectedBus {
                                MultiScope[MultiScopeCount] = detectedBus
                                MultiScopeCount += 1
                            }
                        } else {
                            MultiScope[MultiScopeCount] = detectedBus
                            MultiScopeCount += 1
                            MultiScopeBool = true
                        }
                    }
                } while spaceclose != spaceopen
                if total == 0 {
                    total += (line - startline)
                }
                else{
                    total += (line - startline) + 1
                }
                if MultiScopeBool == false && currentParentI2C != "" {
                    MultiScope[MultiScopeCount] = currentParentI2C
                    MultiScopeCount += 1
                }
                Matched = true
                MultiTPADLineCount[MultiTPADLineCountIndex] = total
                MultiTPADLineCountIndex += 1
            }
        }
        if Matched == false{
            TabView.selectTabViewItem(GenStep2)
            verbose(text: "No Device Found\n")
            let noDevice = NSAlert()
            noDevice.messageText = NSLocalizedString("No Device Found", comment: "")
            noDevice.informativeText = NSLocalizedString("There is no ", comment: "") + TPAD + NSLocalizedString(" in your DSDT. Please input again or exit", comment: "")
            noDevice.alertStyle = .informational
            noDevice.addButton(withTitle: NSLocalizedString("Input again", comment: ""))
            noDevice.addButton(withTitle: NSLocalizedString("Exit", comment: ""))
            verbose(text: "Pop-up to ask if input again")
            noDevice.beginSheetModal(for: self.window, completionHandler: {response -> Void in
                if response.rawValue == 1001 {
                    self.verbose(text: "Exit")
                    exit(0)
                } else {
                    self.TabView.selectTabViewItem(self.GenStep2)
                }
            })
        } else {
            if Gen4ThisComputer.state.rawValue == 1 && CPUChoice != -1 {
                TabView.selectTabViewItem(GenStep4)
                updateAutoDetectSummaryInStep4()
            } else {
                TabView.selectTabViewItem(at: 2)
            }
            preAnalysis()
        }
    }
    
    func detectSkylakeEmptyI2CPowerBug(dslText: String) {
        NeedsSkylakeI2CPowerFix = false
        SkylakeSB1Var = ""
        SkylakeHelperScope = "\\_SB.\(PCIRoot)"
        guard !scope.isEmpty, !dslText.isEmpty else { return }

        let sb1Candidate = "SB1\(scope)"
        let smdCandidate = "SMD\(scope)"
        let hasGETD = dslText.range(of: #"Method\s*\(\s*GETD\b"#, options: .regularExpression) != nil
        let hasLPD0 = dslText.range(of: #"Method\s*\(\s*LPD0\b"#, options: .regularExpression) != nil
        let hasLPD3 = dslText.range(of: #"Method\s*\(\s*LPD3\b"#, options: .regularExpression) != nil
        let hasSB1 = dslText.range(of: "\\b" + NSRegularExpression.escapedPattern(for: sb1Candidate) + "\\b", options: .regularExpression) != nil
        guard hasGETD && hasLPD0 && hasLPD3 && hasSB1 else { return }

        // Caso 1 (Skylake OEM tipo Acer/ASUS): in PCI mode (SMD<scope> == 0x02) I2C<scope> ha solo _ADR/_DSM senza _PSC/_PS0/_PS3
        let pciModePattern = "LEqual\\s*\\(\\s*" + NSRegularExpression.escapedPattern(for: smdCandidate) + "\\s*,\\s*0x02\\s*\\)"
        let hasPciModeWithoutPM = dslText.range(of: pciModePattern, options: .regularExpression) != nil

        // Caso 2: Device (I2C<scope>) completamente privo di _PS0/_PS3/_PSC
        let allLines = dslText.components(separatedBy: "\n")
        var i2cLines: [String] = []
        var capturing = false
        var sawOpeningBrace = false
        var braceBalance = 0
        let i2cPattern = "Device\\s*\\(\\s*I2C" + NSRegularExpression.escapedPattern(for: scope) + "\\s*\\)"
        for l in allLines {
            if !capturing && l.range(of: i2cPattern, options: .regularExpression) != nil {
                capturing = true
            }
            if capturing {
                i2cLines.append(l)
                let opens = l.filter { $0 == "{" }.count
                let closes = l.filter { $0 == "}" }.count
                if opens > 0 { sawOpeningBrace = true }
                braceBalance += opens - closes
                if sawOpeningBrace && braceBalance <= 0 {
                    break
                }
            }
        }
        let i2cBlock = i2cLines.joined(separator: "\n")
        let hasPS0 = i2cBlock.range(of: #"Method\s*\(\s*_PS0\b"#, options: .regularExpression) != nil
        let hasPS3 = i2cBlock.range(of: #"Method\s*\(\s*_PS3\b"#, options: .regularExpression) != nil
        let hasPSC = i2cBlock.range(of: #"Method\s*\(\s*_PSC\b"#, options: .regularExpression) != nil

        if hasPciModeWithoutPM || (!i2cLines.isEmpty && !hasPS0 && !hasPS3 && !hasPSC) {
            NeedsSkylakeI2CPowerFix = true
            SkylakeSB1Var = sb1Candidate
            verbose(text: "Detected Skylake PCI-mode I2C\(scope) missing _PSC/_PS0/_PS3: injecting power methods with \(sb1Candidate)\n")
        }
    }

    func preAnalysis() {
        verbose(text: "Start func : preAnalysis()")
        if MultiTPAD {
            var count:Int = 0
            for _ in 0..<MultiScope.count {
                if MultiScope[count] != "" {
                    if count == 0 {
                        ScopeRadio0.isHidden = false
                        ScopeRadio0.title = "I2C" + MultiScope[count]
                    } else if count == 1 {
                        ScopeRadio1.isHidden = false
                        ScopeRadio1.title = "I2C" + MultiScope[count]
                    } else if count == 2 {
                        ScopeRadio2.isHidden = false
                        ScopeRadio2.title = "I2C" + MultiScope[count]
                    } else if count == 3 {
                        ScopeRadio3.isHidden = false
                        ScopeRadio3.title = "I2C" + MultiScope[count]
                    }
                    count += 1
                }
            }
            SelectDevice.accessoryView = SelectDeviceView
            SelectDevice.informativeText = NSLocalizedString("Multiple ", comment: "") + TPAD + NSLocalizedString(" found in the DSDT\nWhich Path is the Correct one?", comment: "")
            SelectDevice.alertStyle = .informational
            SelectDevice.addButton(withTitle: NSLocalizedString("OK", comment: ""))
            SelectDevice.buttons[0].isEnabled = false
            verbose(text: "Pop-up to ask which is the correct device path")
            SelectDevice.beginSheetModal(for: self.window, completionHandler: {respose -> Void in self.Analysis()})
        } else {
            Analysis()
        }
    }
    
    func Analysis() {
            print("Analysis()")
            verbose(text: "Start func : Analysis()")
            if MultiTPAD {
                Code = [String](repeating: "", count: MultiTPADLineCount[MultiTPADUSRSelect] + 1)
            } else {
                Code = [String](repeating: "", count: total + 1)
            }
            line = 0
            DSDTLine = ""
            Paranthesesopen = ""
            Paranthesesclose = ""
            i = 0
            while line < count - 1 {
                DSDTLine = lines[line]
                line += 1
                if DSDTLine.contains(Device){
                    if (MultiTPAD && TargetTPAD == MultiTPADUSRSelect) || MultiTPAD == false {
                        var spaceopen, spaceclose:Int
                        Code[i] = DSDTLine
                        i += 1
                        Paranthesesopen = lines[line]
                        line += 1
                        Code[i] = Paranthesesopen
                        i += 1
                        spaceopen = Paranthesesopen.positionOf(sub: "{")
                        repeat{
                            Paranthesesclose = lines[line]
                            line += 1
                            spaceclose = Paranthesesclose.positionOf(sub: "}")
                            Code[i] = Paranthesesclose
                            i += 1
                        } while spaceopen != spaceclose
                    }
                    TargetTPAD = TargetTPAD + 1
                }
            }
            for i in 0...total {
                if Code[i].contains("Method (_CRS,") {
                    var CRSStart, CRSEnd, CRSRangeScan:Int
                    CRSRangeScan = i + 1
                    CRSStart = Code[CRSRangeScan].positionOf(sub: "{") - 1
                    repeat {
                        CRSEnd = Code[CRSRangeScan].positionOf(sub: "}") - 1
                        CRSRangeScan += 1
                    } while CRSStart != CRSEnd
                    n = CRSRangeScan - i
                    CRSLocation = i
                    CRSInfo = [String](repeating: "", count: n + 1)
                    n = 0
                    for CRSInfoLine in i...(CRSRangeScan - 1) {
                        CRSInfo[n] = Code[CRSInfoLine]
                        n += 1
                    }
                    OrigCRSInfo = CRSInfo
                } else if Code[i].contains("Method (XCRS,") {
                    verbose(text: "\nRenamed _CRS detected!\nPlease use an error-corrected vanilla DSDT instead!\n")
                    Pop_up(messageText: NSLocalizedString("Renamed _CRS detected!", comment: ""), informativeText: NSLocalizedString("Please use an error-corrected vanilla DSDT instead!", comment: ""))
                    TabView.selectTabViewItem(GenStep2)
                    return
                }
                if Code[i].contains("GNUM (") || Code[i].contains("GNUM(") {
                    HasGNUMInINI = true
                    verbose(text: "Dynamic GNUM() GPIO pin assignment detected in \(TPAD)\n")
                }
                if Code[i].contains("GpioInt"){
                    if ExGPIO == true {
                        ExGPIO = true
                        GPIONameLineFound = false
                    }
                    verbose(text: "Native GpioInt Found in \(TPAD) at line \(i)\n")
                    ExGPIO = true
                    GPIONAMELine = i
                    for GPIONAMELine in (1...GPIONAMELine).reversed(){
                        if Code[GPIONAMELine].contains("Name (SBF") && GPIONameLineFound == false {
                            let str = Code[GPIONAMELine]
                            let index1 = str.index(str.startIndex, offsetBy: (Code[GPIONAMELine].positionOf(sub: "SBF")))
                            let index2 = str.index(str.startIndex, offsetBy: (Code[GPIONAMELine].positionOf(sub: "SBF") + 4))
                            GPIONAME = String(str[index1..<index2])
                            GPIONameLineFound = true
                        }
                    }
                    GPIOPinLine = i + 4
                    let index1 = Code[GPIOPinLine].index(Code[GPIOPinLine].startIndex, offsetBy: Code[GPIOPinLine].positionOf(sub: "0x"))
                    let HEXPIN = String(Code[GPIOPinLine][index1..<Code[GPIOPinLine].endIndex])
                    GPIOPIN = Int(strtoul(HEXPIN, nil, 16))
                    verbose(text: "GPIO Pin \(GPIOPIN)\n")
                }
                if Code[i].contains("Interrupt (ResourceConsumer") {
                    if ExAPIC == true {
                        APICNameLineFound = false
                    }
                    verbose(text: "Native APIC Found in \(TPAD) at line \(i + 1)\n")
                    ExAPIC = true
                    APICNameLine = i
                    for APICNameLine1 in (1...APICNameLine).reversed() {
                        if Code[APICNameLine1].contains("Name (SBF") && APICNameLineFound == false {
                            let index1 = Code[APICNameLine1].index(Code[APICNameLine1].startIndex, offsetBy: Code[APICNameLine1].positionOf(sub: "SBF"))
                            let index2 = Code[APICNameLine1].index(Code[APICNameLine1].startIndex, offsetBy: Code[APICNameLine1].positionOf(sub: "SBF") + 4)
                            APICNAME = String(Code[APICNameLine1][index1..<index2])
                            APICNameLineFound = true
                        }
                    }
                    APICPinLine = i + 2
                    if APICPinLine < Code.count,
                       let hexRange = Code[APICPinLine].range(of: #"0x[0-9A-Fa-f]+"#, options: .regularExpression) {
                        APICPIN = Int(strtoul(String(Code[APICPinLine][hexRange]), nil, 16))
                    }
                    verbose(text: "APIC Pin \(APICPIN)\n")
                }
                if Code[i].contains("I2cSerialBusV2 (0x") || Code[i].contains("I2cSerialBus (0x"){
                    if ExSLAV == true {
                        SLAVNameLineFound = false
                        verbose(text: "Warning! Multiple I2C Bus Addresses exist in " + TPAD + " _CRS patching may be wrong!")
                    }
                    verbose(text: "Slave Address Found in \(TPAD) at line \(i + 1)\n")
                    ExSLAV = true
                    SLAVNameLine = i
                    for SLAVNameLine1 in (1...SLAVNameLine).reversed() {
                        if Code[SLAVNameLine1].contains("Name (SBF") && SLAVNameLineFound == false {
                            let index1 = Code[SLAVNameLine1].index(Code[SLAVNameLine1].startIndex, offsetBy: Code[SLAVNameLine1].positionOf(sub: "SBF"))
                            let index2 = Code[SLAVNameLine1].index(Code[SLAVNameLine1].startIndex, offsetBy: Code[SLAVNameLine1].positionOf(sub: "SBF") + 4)
                            SLAVName = String(Code[SLAVNameLine1][index1..<index2])
                            SLAVNameLineFound = true
                            CheckConbLine = SLAVNameLine1
                            CheckSLAVLocation = SLAVNameLine1
                        }
                    }
                    ScopeLine = i + 1
                    if scope == "" {
                        if Code[ScopeLine].contains("NULL") && MultiTPAD == false {
                            scope = MultiScope[0]
                        } else {
                            scope = String(Code[ScopeLine][Code[ScopeLine].index(Code[ScopeLine].startIndex, offsetBy: Code[ScopeLine].positionOf(sub: "\",") - 1)])
                        }
                    }
                    verbose(text: Code[ScopeLine] + "\n")
                }
                if Code[i].contains("Name (") && CatchSpacing == false {
                    let index1 = Code[i].index(Code[i].startIndex, offsetBy: 0)
                    let index2 = Code[i].index(Code[i].startIndex, offsetBy: Code[i].positionOf(sub: "Name (") - 4)
                    Spacing = String(Code[i][index1..<index2])
                    CatchSpacing = true
                }
            }
            if SLAVNameLineFound == true && APICNameLineFound == true && SLAVName == APICNAME && Hetero == false {
                Hetero = true
                if CheckSLAVLocation > CRSLocation {
                    BreakCombine()
                }
            }
            var IfString:String = ""
            var LLessCount:Int = 0
            var LEqualCount:Int = 0
            var If2BracketsCount:Int = 0
            for CRSLine in 0...n {
                if CRSInfo[CRSLine].contains("If (LLess (") {
                    let index1 = CRSInfo[CRSLine].index(CRSInfo[CRSLine].startIndex, offsetBy: CRSInfo[CRSLine].positionOf(sub: "If (LLess (") + 11)
                    let index2 = CRSInfo[CRSLine].index(CRSInfo[CRSLine].startIndex, offsetBy: CRSInfo[CRSLine].positionOf(sub: "If (LLess (") + 15)
                    let varName = String(CRSInfo[CRSLine][index1..<index2])
                    if varName != "OSYS" && (!(IfString.contains(varName)) || LLess == false) {
                        IfLLess[LLessCount] = varName
                        IfString += IfLLess[LLessCount] + " "
                        LLessCount += 1
                        LLess = true
                    }
                }
                if CRSInfo[CRSLine].contains("If (LEqual (") {
                    let index1 = CRSInfo[CRSLine].index(CRSInfo[CRSLine].startIndex, offsetBy: CRSInfo[CRSLine].positionOf(sub: "If (LEqual (")+12)
                    let index2 = CRSInfo[CRSLine].index(CRSInfo[CRSLine].startIndex, offsetBy: CRSInfo[CRSLine].positionOf(sub: "If (LEqual (")+16)
                    let varName = String(CRSInfo[CRSLine][index1..<index2])
                    if varName != "OSYS" && (!(IfString.contains(varName)) || LEqual == false) {
                        IfLEqual[LEqualCount] = varName
                        IfString += IfLEqual[LEqualCount] + " "
                        LEqualCount += 1
                        LEqual = true
                    }
                }
                if CRSInfo[CRSLine].contains("If ((") && (CRSInfo[CRSLine].contains("<") || CRSInfo[CRSLine].contains("==")) {
                    let index1 = CRSInfo[CRSLine].index(CRSInfo[CRSLine].startIndex, offsetBy: CRSInfo[CRSLine].positionOf(sub: "If ((")+5)
                    let index2 = CRSInfo[CRSLine].index(CRSInfo[CRSLine].startIndex, offsetBy: CRSInfo[CRSLine].positionOf(sub: "If ((")+9)
                    let varName = String(CRSInfo[CRSLine][index1..<index2])
                    if varName != "OSYS" && (!(IfString.contains(varName)) || If2BracketsBool == false) {
                        If2Brackets[If2BracketsCount] = varName
                        IfString += If2Brackets[If2BracketsCount] + " "
                        If2BracketsCount += 1
                        If2BracketsBool = true
                    }
                }
                if CRSInfo[CRSLine].contains("I2CM (I2CX, BADR, SPED)") {
                    ExI2CM = true
                }
                if CRSInfo[CRSLine].contains("BADR") {
                    ExBADR = true
                }
                if CRSInfo[CRSLine].contains("ADR0") {
                    ExADR0 = true
                }
                if CRSInfo[CRSLine].contains("HID2") {
                    ExHID2 = true
                }
                if CRSInfo[CRSLine].contains("TPID") {
                    ExTPID = true
                }
                if CRSInfo[CRSLine].contains("TPDF") {
                    ExTPDF = true
                }
                if CRSInfo[CRSLine].contains("TPLF") {
                    ExTPLF = true
                }
            }
            if SLAVNameLineFound == false {
                verbose(text: "\nThis is not a I2C Device!\n")
                Pop_up(messageText: NSLocalizedString("Warning", comment: ""), informativeText: NSLocalizedString("This is not a I2C Device!", comment: ""))
                TabView.selectTabViewItem(GenStep2)
                return
            } else {
                
            }
            TabView.selectNextTabViewItem(Any?.self)
        }
        
        func Analysis2() {
            print("Analysis2()")
            verbose(text: "Start func : Analysis2()")
            if !OrigCRSInfo.isEmpty {
                CRSInfo = OrigCRSInfo
            }
            if Choice == 0 {
                InterruptEnabled = true
                PollingEnabled = false
            } else if Choice == 1 {
                PollingEnabled = true
                InterruptEnabled = false
            } else {
                
            }
            if ExAPIC && APICPIN >= 24 && APICPIN <= 47 {
                verbose(text: "APIC Pin value < 2F, Native APIC Supported, using instead\n")
                if Hetero == true {
                    APICNAME = "SBFX"
                }
                PatchCRS2APIC()
                analysis3()
            } else if ExAPIC == true {
                analysis3()
            } else if ExAPIC == false && ExGPIO == true {
                if InterruptEnabled == true {
                    PatchCRS2GPIO()
                }
                if PollingEnabled == true {
                    if HasGNUMInINI {
                        for CRSLine in 0...n {
                            if CRSInfo[CRSLine].contains("Return (ConcatenateResTemplate") {
                                let indentEnd = CRSInfo[CRSLine].positionOf(sub: "Return")
                                let indent = indentEnd > 0 ? String(CRSInfo[CRSLine].prefix(indentEnd)) : "                "
                                CRSInfo[CRSLine] = indent + "Return (" + SLAVName + ")"
                                CRSPatched = true
                            }
                        }
                    } else {
                        APICPIN = 63
                        APICNAME = "SBFX"
                        PatchCRS2APIC()
                    }
                }
                analysis3()
            } else if (ExAPIC && (APICPIN > 47 || APICPIN == 0) && InterruptEnabled && ExGPIO == false && APICPIN == 0) || (ExAPIC == false && ExGPIO == false && ExSLAV && InterruptEnabled) {
                alert.beginSheetModal(for: self.window, completionHandler: {response -> Void in
                    self.analysis3()
                })
            } else {
                analysis3()
            }
        }
        
        func analysis3() {
            print("analysis3()")
            verbose(text: "Start func : Analysis3()")
            if ExAPIC == true && (APICPIN > 47 || APICPIN == 0) {
                if InterruptEnabled == true {
                    if ExGPIO == false {
                        if APICPIN == 0 {
                            if APICPIN >= 24 && APICPIN <= 47 {
                                verbose(text: "APIC Pin value < 2F, Native APIC Supported, using instead\n")
                                if Hetero {
                                    APICNAME = "SBFX"
                                    PatchCRS2APIC()
                                }
                            } else {
                                GPIONAME = "SBFZ"
                                APIC2GPIO()
                                PatchCRS2GPIO()
                            }
                        } else if APICPIN > 47 {
                            verbose(text: "No native GpioInt found, Generating instead")
                            GPIONAME = "SBFZ"
                            APIC2GPIO()
                            PatchCRS2GPIO()
                        }
                    } else if ExGPIO {
                        PatchCRS2GPIO()
                    }
                } else if PollingEnabled == true {
                    if Hetero {
                        APICNAME = "SBFX"
                        APICPIN = 63
                    }
                    if APICPIN == 0 {
                        verbose(text: "APIC Pin size uncertain, could be either APIC or polling")
                    }
                    PatchCRS2APIC()
                }
            } else if ExAPIC == false && ExGPIO == false && ExSLAV {
                if InterruptEnabled {
                    if APICPIN >= 24 && APICPIN <= 47 {
                        verbose(text: "APIC Pin value < 2F, Native APIC Supported, No _CRS Patch required\n")
                    } else {
                        GPIONAME = "SBFZ"
                        APIC2GPIO()
                        PatchCRS2GPIO()
                    }
                } else if PollingEnabled {
                    APICNAME = "SBFX"
                    APICPIN = 63
                    PatchCRS2APIC()
                }
            } else {
                verbose(text: "Undefined Situation")
            }
            if let fullDSL = try? String(contentsOfFile: DSDTFile, encoding: .utf8) {
                detectSkylakeEmptyI2CPowerBug(dslText: fullDSL)
            }
            GenSSDT()
            NSWorkspace.shared.selectFile(nil, inFileViewerRootedAtPath: FolderPath)
        }
        
        func PatchCRS2GPIO() {
            if CPUChoice != 3 {
                print("PatchCRS2GPIO()")
                verbose(text: "Start func : PatchCRS2GPIO")
                for CRSLine in 0...n {
                    if CRSInfo[CRSLine].contains("Return (ConcatenateResTemplate") {
                        if ExI2CM && CRSInfo[CRSLine].positionOf(sub: "BADR, ") >= 0 {
                            let index = CRSInfo[CRSLine].index(CRSInfo[CRSLine].startIndex, offsetBy: CRSInfo[CRSLine].positionOf(sub: "BADR, "))
                            CRSInfo[CRSLine] = String(CRSInfo[CRSLine][..<index]) + "\\_SB.\(PCIRoot).I2C" + scope + "." + TPAD + ".BADR, " + "\\_SB.\(PCIRoot).I2C" + scope + "." + TPAD + ".SPED)" + ", " + GPIONAME + "))"
                        } else if CRSInfo[CRSLine].positionOf(sub: ", SBF") >= 0 {
                            let index = CRSInfo[CRSLine].index(CRSInfo[CRSLine].startIndex, offsetBy: CRSInfo[CRSLine].positionOf(sub: ", SBF"))
                            CRSInfo[CRSLine] = String(CRSInfo[CRSLine][..<index]) + ", " + GPIONAME + "))"
                        }
                        CRSPatched = true
                    } else if CRSInfo[CRSLine].contains("Return (SBF") {
                        let index = CRSInfo[CRSLine].index(CRSInfo[CRSLine].startIndex, offsetBy: CRSInfo[CRSLine].positionOf(sub: "("))
                        CRSInfo[CRSLine] = String(CRSInfo[CRSLine][..<index]) + "(ConcatenateResTemplate (" + SLAVName + ", " + GPIONAME + ")) // Usually this return won't function, please check your Windows Patch"
                        CRSPatched = true
                    }
                }
                if CRSPatched == false {
                    verbose(text: "Error! No _CRS Patch Applied!")
                }
                GPI0SSDT[0] = "/*\n * Purpose:  Enables the GPIO controller (GPI0) under macOS by setting GPEN = 1 and GPHD = 0 when _OSI(\"Darwin\") is active, allowing VoodooI2C GPIO pinning interrupts to work."
                GPI0SSDT[1] = " * OpenCore: Place SSDT-GPI0.aml into EFI/OC/ACPI and enable it in config.plist -> ACPI -> Add"
                GPI0SSDT[2] = " * Clover:   Place SSDT-GPI0.aml into EFI/CLOVER/ACPI/patched\n */"
                var extLines: [String] = []
                var setLines: [String] = []
                if GPI0HasGPEN {
                    extLines.append(#"    External (GPEN, FieldUnitObj)"#)
                    setLines.append(#"            If (CondRefOf (GPEN)) { GPEN = One }"#)
                }
                if GPI0HasGPHD {
                    extLines.append(#"    External (GPHD, FieldUnitObj)"#)
                    setLines.append(#"            If (CondRefOf (GPHD)) { GPHD = Zero }"#)
                }
                for extraVar in GPI0ExtraOneVars {
                    extLines.append("    External (\(extraVar), FieldUnitObj)")
                    setLines.append("            If (CondRefOf (\(extraVar))) { \(extraVar) = One }")
                }
                GPI0SSDT[3] = "DefinitionBlock(\"\", \"SSDT\", 2, \"HACK\", \"GPI0\", 0)"
                GPI0SSDT[4] = #"{"#
                GPI0SSDT[5] = extLines.joined(separator: "\n")
                GPI0SSDT[6] = ""
                GPI0SSDT[7] = #"    Scope (\)"#
                GPI0SSDT[8] = #"    {"#
                GPI0SSDT[9] = #"        If (_OSI ("Darwin"))"#
                GPI0SSDT[10] = #"        {"#
                GPI0SSDT[11] = setLines.joined(separator: "\n")
                GPI0SSDT[12] = ""
                GPI0SSDT[13] = #"        }"#
                GPI0SSDT[14] = #"    }"#
                GPI0SSDT[15] = #"}"#
                var SSDT = ""
                let fileName = "SSDT-GPI0.dsl"
                try? FileManager.default.createDirectory(atPath: FolderPath, withIntermediateDirectories: true, attributes: nil)
                let path = FolderPath + "/\(fileName)"
                for Genindex in 0...15 where !GPI0SSDT[Genindex].isEmpty {
                    SSDT += GPI0SSDT[Genindex] + "\n"
                }
                try? SSDT.write(toFile: path, atomically: true, encoding: String.Encoding.utf8)
                iasl(path: path)
            }
        }

        func PatchCRS2APIC() {
            print("PatchCRS2APIC()")
            verbose(text: "Start func : PatchCRS2APIC()")
            for CRSLine in 0...n {
                if CRSInfo[CRSLine].contains("Return (ConcatenateResTemplate") {
                    if ExI2CM && CRSInfo[CRSLine].positionOf(sub: "BADR, ") >= 0 {
                        let index = CRSInfo[CRSLine].index(CRSInfo[CRSLine].startIndex, offsetBy: CRSInfo[CRSLine].positionOf(sub: "BADR, "))
                        CRSInfo[CRSLine] = String(CRSInfo[CRSLine][..<index]) + "\\_SB.\(PCIRoot).I2C" + scope + "." + TPAD + ".BADR, " + "\\_SB.\(PCIRoot).I2C" + scope + "." + TPAD + ".SPED)" + ", " + APICNAME + "))"
                    } else if CRSInfo[CRSLine].positionOf(sub: ", SBF") >= 0 {
                        let index = CRSInfo[CRSLine].index(CRSInfo[CRSLine].startIndex, offsetBy: CRSInfo[CRSLine].positionOf(sub: ", SBF"))
                        CRSInfo[CRSLine] = String(CRSInfo[CRSLine][..<index]) + ", " + APICNAME + "))"
                    }
                    CRSPatched = true
                } else if CRSInfo[CRSLine].contains("Return (SBF") {
                    let index = CRSInfo[CRSLine].index(CRSInfo[CRSLine].startIndex, offsetBy: CRSInfo[CRSLine].positionOf(sub: "("))
                    CRSInfo[CRSLine] = String(CRSInfo[CRSLine][..<index]) + "(ConcatenateResTemplate (" + SLAVName + ", " + APICNAME + ")) // Usually this return won't function, please check your Windows Patch"
                    CRSPatched = true
                }
            }
            if CRSPatched == false {
                verbose(text: "Error! No _CRS Patch Applied!")
            }
        }
        
        func APIC2GPIO() {
            print("APIC2GPIO()")
            verbose(text: "Start func : APIC2GPIO()")
            if APICPIN >= 24 && APICPIN <= 47 {
                verbose(text: "APIC Pin value < 2F, Native APIC Supported, Generation Cancelled")
            } else {
                switch CPUChoice {
                case 0, 3 :
                    if APICPIN > 47 && APICPIN <= 79 {
                        GPIOPIN = APICPIN - 24
                        GPIOPIN2 = APICPIN + 72
                    } else if APICPIN > 79 && APICPIN <= 119 {
                        GPIOPIN = APICPIN - 24
                    }
                case 1 :
                    if APICPIN > 47 && APICPIN <= 71 {
                        GPIOPIN = APICPIN - 16
                        GPIOPIN2 = APICPIN + 240
                        if APICPIN > 47 && APICPIN <= 59 {
                            GPIOPIN3 = APICPIN + 304
                        }
                    } else if APICPIN > 71 && APICPIN <= 95 {
                        GPIOPIN = APICPIN - 8
                        GPIOPIN3 = APICPIN + 152
                        GPIOPIN2 = APICPIN + 120
                    } else if APICPIN > 95 && APICPIN <= 119 {
                        GPIOPIN = APICPIN
                        if APICPIN > 108 && APICPIN <= 115 {
                            GPIOPIN2 = APICPIN + 20
                        }
                    }
                case 2 :
                    if APICPIN > 47 && APICPIN <= 71 {
                        GPIOPIN = APICPIN - 16
                        GPIOPIN2 = APICPIN + 80
                    } else if APICPIN > 71 && APICPIN <= 95 {
                        GPIOPIN2 = APICPIN + 184
                        GPIOPIN = APICPIN + 88
                    } else if APICPIN > 95 && APICPIN <= 119 {
                        GPIOPIN = APICPIN
                        if APICPIN > 108 && APICPIN <= 115 {
                            GPIOPIN2 = APICPIN - 44
                        }
                    }
                default:
                    if APICPIN > 47 && APICPIN <= 79 {
                        GPIOPIN = APICPIN - 24
                        GPIOPIN2 = APICPIN + 72
                    } else if APICPIN > 79 && APICPIN <= 119 {
                        GPIOPIN = APICPIN - 24
                    }
                }
            }
        }
        
        func GenGPIO() {
            print("GenGPIO()")
            verbose(text: "Start func : GenGPIO()")
            if GPIOPIN == 0 && APICPIN > 47 {
                APIC2GPIO()
            }
            ManualGPIO[0] = Spacing + "Name (SBFZ, ResourceTemplate ()"
            ManualGPIO[1] = Spacing + "{"
            ManualGPIO[2] = Spacing + "    GpioInt (Level, ActiveLow, Exclusive, PullUp, 0x0000,"
            ManualGPIO[3] = Spacing + "       \"\\\(GPI0Path)\", 0x00, ResourceConsumer, ,"
            ManualGPIO[4] = Spacing + "        )"
            ManualGPIO[5] = Spacing + "        {   // Pin list"
            if GPIOPIN2 == 0 {
                ManualGPIO[6] = Spacing + "            0x" + String(format: "%04X", GPIOPIN)
            } else if GPIOPIN2 != 0 && GPIOPIN3 == 0 {
                ManualGPIO[6] = Spacing + "            0x" + String(format: "%04X", GPIOPIN) + " // Try this if the first one doesn't work: 0x" + String(format: "%04X", GPIOPIN2)
            } else {
                ManualGPIO[6] = Spacing + "            0x" + String(format: "%04X", GPIOPIN) + " // Try the following ones if the first one doesn't work: 0x" + String(format: "%04X", GPIOPIN2) + " 0x" + String(format: "%04X", GPIOPIN3)
            }
            ManualGPIO[7] = Spacing + "        }"
            ManualGPIO[8] = Spacing + "})"
        }
        
        func GenAPIC() {
            print("GenAPIC()")
            verbose(text: "Start func : GenAPIC()")
            ManualAPIC[0] = Spacing + "Name (SBFX, ResourceTemplate ()"
            ManualAPIC[1] = Spacing + "{"
            ManualAPIC[2] = Spacing + "    Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,,)"
            ManualAPIC[3] = Spacing + "    {"
            ManualAPIC[4] = Spacing + "        0x000000" + String(format: "%0X", APICPIN) + ","
            ManualAPIC[5] = Spacing + "    }"
            ManualAPIC[6] = Spacing + "})"
        }
        
        func GenSSDT() {
            print("GenSSDT()")
            verbose(text: "Start func : GenSSDT")
            if InterruptEnabled || PollingEnabled {
                if (ExAPIC == false && ExGPIO == false && APICPIN < 47) || (InterruptEnabled && ExGPIO && !ExAPIC && HasGNUMInINI) {
                    verbose(text: "Native GpioInt with GNUM() detected: _CRS override SSDT not needed for Interrupt mode.\n")
                } else {
                    try! FileManager.default.createDirectory(atPath: FolderPath, withIntermediateDirectories: true, attributes: nil)
                    let path:String = FolderPath + "/SSDT-" + TPAD + ".dsl"
                    if FileManager.default.fileExists(atPath: path) {
                        try! FileManager.default.removeItem(atPath: path)
                        FileManager.default.createFile(atPath: path, contents: nil, attributes: nil)
                    } else {
                        FileManager.default.createFile(atPath: path, contents: nil, attributes: nil)
                    }
                    
                    var RenameCRS = [String](repeating: "", count: 9)
                    RenameCRS[0] = "/*\n * Purpose:  Overrides _CRS (Current Resource Settings) for I2C HID device \(TPAD) on bus I2C\(scope) under macOS, injecting Windows 10 OSYS (0x07DC) and proper I2C/interrupt resource descriptors required by VoodooI2C.\n *"
                    RenameCRS[1] = " * Add Rename EFI/Clover/config.plist"
                    RenameCRS[2] = " * Find _CRS:          5F 43 52 53"
                    RenameCRS[3] = " * Replace XCRS:       58 43 52 53"
                    RenameCRS[4] = " * Target Bridge " + TPAD + ": " + HexTPAD
                    RenameCRS[5] = " *"
                    RenameCRS[6] = " * Add Rename EFI/OC/config.plist (ACPI -> Patch)"
                    if let dsdtBin = ACPIRename.compileDSLIfNeeded(dslPath: DSDTFile, deviceHint: TPAD),
                       let pCRS = ACPIRename.generateUniqueRename(dsdtData: dsdtBin, target: "_CRS", replacement: "XCRS", deviceHint: TPAD, acpiBasePath: "\\_SB.\(PCIRoot).I2C\(scope).\(TPAD)") {
                        RenameCRS[7] = " * Comment: \(pCRS.comment)" + (pCRS.base.isEmpty ? "" : "\n * Base: \(pCRS.base)")
                        RenameCRS[8] = " * Find: \(pCRS.findHex) | Replace: \(pCRS.replaceHex)"
                    } else {
                        RenameCRS[7] = " * Generated via ACPIRename logic (by corpnewt: https://github.com/corpnewt/ACPIRename)"
                        RenameCRS[8] = ""
                    }
                    
                    var RenameUSTP = [String](repeating: "", count: 3)
                    RenameUSTP[0] = " * "
                    RenameUSTP[1] = " * Find USTP:          55 53 54 50 08"
                    RenameUSTP[2] = " * Replace XSTP:       58 53 54 50 08"
                    
                    let resBuffer = (InterruptEnabled && (ExGPIO || APICPIN > 47 || APICPIN == 0)) ? GPIONAME : APICNAME
                    
                    var Filehead = [String](repeating: "", count: 36)
                    Filehead[0] = #"DefinitionBlock("", "SSDT", 2, "HACK", "I2CPatch", 0)"#
                    Filehead[1] = "{"
                    Filehead[2] = "    External(_SB.\(PCIRoot).I2C" + scope + ", DeviceObj)"
                    Filehead[3] = "    External(_SB.\(PCIRoot).I2C" + scope + "." + TPAD + ", DeviceObj)"
                    if CheckSLAVLocation < CRSLocation {
                        Filehead[4] = "    External(_SB.\(PCIRoot).I2C" + scope + "." + TPAD + "." + SLAVName + ", IntObj)"
                        if resBuffer == APICNAME && ExAPIC && !Hetero {
                            Filehead[5] = "    External(_SB.\(PCIRoot).I2C" + scope + "." + TPAD + "." + APICNAME + ", IntObj)"
                        }
                        if resBuffer == GPIONAME && ExGPIO {
                            Filehead[6] = "    External(_SB.\(PCIRoot).I2C" + scope + "." + TPAD + "." + GPIONAME + ", IntObj)"
                        }
                    }
                    
                    var AddFhLe:Int = 7
                    var AddFhEq:Int = 13
                    var AddFhIf2B:Int = 19
                    
                    for Genindex in 0...5 {
                        if IfLLess[Genindex] != "" && (IfLLess[Genindex] != "Zero" || IfLLess[Genindex] != "One)") {
                            Filehead[AddFhLe] = "    External(" + IfLLess[Genindex] + ", FieldUnitObj)"
                            AddFhLe += 1
                        }
                        if IfLEqual[Genindex] != "" && (IfLEqual[Genindex] != "Zero" || IfLEqual[Genindex] != "One)") {
                            Filehead[AddFhEq] = "    External(" + IfLEqual[Genindex] + ", FieldUnitObj)"
                            AddFhEq += 1
                        }
                        if If2Brackets[Genindex] != "" && (If2Brackets[Genindex] != "Zero" || If2Brackets[Genindex] != "One)") {
                            Filehead[AddFhIf2B] = "    External(" + If2Brackets[Genindex] + ", FieldUnitObj)"
                            AddFhIf2B += 1
                        }
                    }
                    if ExI2CM {
                        Filehead[25] = "    External(_SB.\(PCIRoot).I2C" + scope + ".I2CX, IntObj)"
                        Filehead[26] = "    External(_SB.\(PCIRoot).I2CM, MethodObj)"
                        Filehead[27] = "    External(_SB.\(PCIRoot).I2C" + scope + "." + TPAD + ".BADR, IntObj)"
                        Filehead[28] = "    External(_SB.\(PCIRoot).I2C" + scope + "." + TPAD + ".SPED, IntObj)"
                    }
                    if ExBADR && ExI2CM == false {
                        Filehead[29] = "    External(_SB.\(PCIRoot).I2C" + scope + "." + TPAD + ".BADR, IntObj)"
                    }
                    if ExADR0 {
                        Filehead[30] = "    External(_SB.\(PCIRoot).I2C" + scope + "." + TPAD + ".ADR0, IntObj)"
                    }
                    if ExHID2 {
                        Filehead[31] = "    External(_SB.\(PCIRoot).I2C" + scope + "." + TPAD + ".HID2, IntObj)"
                    }
                    if ExTPID {
                        Filehead[32] = "    External(_SB.\(PCIRoot).I2C" + scope + "." + TPAD + ".TPID, IntObj)"
                    }
                    if ExTPDF {
                        Filehead[33] = "    External(_SB.\(PCIRoot).I2C" + scope + "." + TPAD + ".TPDF, IntObj)"
                    }
                    if ExTPLF {
                        Filehead[33] += (Filehead[33].isEmpty ? "" : "\n") + "    External(_SB.\(PCIRoot).I2C" + scope + "." + TPAD + ".TPLF, IntObj)"
                    }
                    if NeedsSkylakeI2CPowerFix && !SkylakeSB1Var.isEmpty {
                        var skyExt = ""
                        skyExt += "    External(\(SkylakeHelperScope).GETD, MethodObj)\n"
                        skyExt += "    External(\(SkylakeHelperScope).LPD0, MethodObj)\n"
                        skyExt += "    External(\(SkylakeHelperScope).LPD3, MethodObj)\n"
                        skyExt += "    External(\\SB1\(scope), FieldUnitObj)"
                        Filehead[34] = skyExt
                    }
                    Filehead[35] = "    Scope(_SB.\(PCIRoot).I2C" + scope + ")\n    {\n        If (_OSI (\"Darwin\"))\n        {" + (ExUSTP ? "\n            Name (USTP, One)" : "")
                    
                    var fileContent:String = ""
                    for Genindex in 0..<RenameCRS.count {
                        if RenameCRS[Genindex] != "" && RenameCRS[Genindex] != "\n" {
                            fileContent += RenameCRS[Genindex] + "\n"
                        }
                    }
                    if ExUSTP {
                        for Genindex in 0..<RenameUSTP.count {
                            fileContent += RenameUSTP[Genindex] + "\n"
                        }
                    }
                    fileContent += " */\n"
                    for Genindex in 0..<Filehead.count {
                        if Filehead[Genindex] != "" && Filehead[Genindex] != "\n" {
                            fileContent += Filehead[Genindex] + "\n"
                        }
                    }
                    if ExUSTP == false && (ExFMCN == false || ExSSCN == false) {
                        GenSPED()
                        if CPUChoice == 0 || CPUChoice == 3 {
                            if ExSSCN == false && ExFMCN {
                                fileContent += "    " + ManualSPED[0] + "\n"
                            } else if ExFMCN == false && ExSSCN {
                                fileContent += "    " + ManualSPED[1] + "\n"
                            } else {
                                fileContent += "    " + ManualSPED[0] + "\n    " + ManualSPED[1] + "\n"
                            }
                        }
                    }
                    if NeedsSkylakeI2CPowerFix && !SkylakeSB1Var.isEmpty {
                        fileContent += """
            Method (_PSC, 0, NotSerialized)  // _PSC: Power State Current
            {
                GETD (\(SkylakeSB1Var))
                Return (Zero)
            }

            Method (_PS0, 0, NotSerialized)  // _PS0: Power State 0
            {
                LPD0 (\(SkylakeSB1Var))
            }

            Method (_PS3, 0, NotSerialized)  // _PS3: Power State 3
            {
                LPD3 (\(SkylakeSB1Var))
            }

"""
                    }
                    fileContent += "            Scope(" + TPAD + ")\n            {\n"
                    if CRSInfo.joined().contains("OSYS") {
                        fileContent += "                Name (OSYS, 0x07DC)\n"
                    }
                    if InterruptEnabled && ExGPIO == false && APICPIN > 47 {
                        GenGPIO()
                        for Genindex in 0..<ManualGPIO.count {
                            fileContent += "        " + ManualGPIO[Genindex] + "\n"
                        }
                    }
                    if ((PollingEnabled && ExAPIC == false && !HasGNUMInINI) || (Hetero && PollingEnabled)) {
                        GenAPIC()
                        for Genindex in 0..<ManualAPIC.count {
                            fileContent += "        " + ManualAPIC[Genindex] + "\n"
                        }
                    }
                    var skipIfZero = 0
                    for Genindex in 0...CRSInfo.count - 2 {
                        let lineText = CRSInfo[Genindex]
                        if lineText.contains("If (Zero)") {
                            skipIfZero = 3
                            continue
                        }
                        if skipIfZero > 0 {
                            skipIfZero -= 1
                            continue
                        }
                        if (lineText != "" && lineText != "\n") || Hetero == false {
                            fileContent += "        " + lineText + "\n"
                        }
                    }
                    fileContent += "            }\n        }\n    }\n}"
                    try! fileContent.write(toFile: path, atomically: true, encoding: String.Encoding.utf8)
                    iasl(path: path)
                }
            }
            RenameLabel.string = "++++++++++++++++++++++++++++++++++++++\n\n"
            let needsCRSRename = !(ExAPIC == false && ExGPIO == false && APICPIN < 47) && !(InterruptEnabled && ExGPIO && !ExAPIC && HasGNUMInINI)
            if InterruptEnabled || PollingEnabled {
                if needsCRSRename {
                    RenameLabel.string += "    Add Rename EFI/Clover/config.plist\n"
                    RenameLabel.string += "    Find _CRS:          5F 43 52 53\n"
                    RenameLabel.string += "    Replace XCRS:       58 43 52 53\n"
                    RenameLabel.string += "    Target Bridge \(TPAD): \(HexTPAD)\n\n"
                }
                if InterruptEnabled && GPI0NeedsXSTA && (APICPIN > 47 || (APICPIN == 0 && ExGPIO && ExAPIC)) {
                    RenameLabel.string += "    Add Rename EFI/Clover/config.plist\n"
                    RenameLabel.string += "    Find _STA:          5F 53 54 41\n"
                    RenameLabel.string += "    Replace XSTA:       58 53 54 41\n"
                    RenameLabel.string += "    Target Bridge GPI0: 47 50 49 30\n\n"
                }
                if ExUSTP && BlockI2C == false {
                    RenameLabel.string += "    Find USTP:          55 53 54 50 08\n"
                    RenameLabel.string += "    Replace XSTP:       58 53 54 50 08\n\n"
                } else if ExUSTP == false && ExSSCN && ExFMCN == false && CPUChoice == 1 && BlockI2C == false {
                    RenameLabel.string += "    Find SSCN:          53 53 43 4E\n"
                    RenameLabel.string += "    Replace XSCN:       58 53 43 4E\n\n"
                }
                RenameLabel.string += "    Add Rename EFI/OC/config.plist (ACPI -> Patch)\n"
                var ocPatches: [ACPIRenamePatch] = []
                if needsCRSRename,
                   let dsdtBin = ACPIRename.compileDSLIfNeeded(dslPath: DSDTFile, deviceHint: TPAD),
                   let pCRS = ACPIRename.generateUniqueRename(dsdtData: dsdtBin, target: "_CRS", replacement: "XCRS", deviceHint: TPAD, acpiBasePath: "\\_SB.\(PCIRoot).I2C\(scope).\(TPAD)") {
                    ocPatches.append(pCRS)
                }
                if InterruptEnabled && GPI0NeedsXSTA && ExGPIO && (APICPIN > 47 || (APICPIN == 0 && ExAPIC)),
                   let gpi0Bin = ACPIRename.compileDSLIfNeeded(dslPath: DSDTFile, deviceHint: "GPI0"),
                   let pSTA = ACPIRename.generateUniqueRename(dsdtData: gpi0Bin, target: "_STA", replacement: "XSTA", deviceHint: "GPI0", acpiBasePath: GPI0Path) {
                    ocPatches.append(pSTA)
                }
                if let dsdtBin = ACPIRename.compileDSLIfNeeded(dslPath: DSDTFile, deviceHint: TPAD) {
                    if ExUSTP && BlockI2C == false,
                       let pUSTP = ACPIRename.generateUniqueRename(dsdtData: dsdtBin, target: "USTP", replacement: "XSTP", isNameOp: true) {
                        ocPatches.append(pUSTP)
                    } else if ExUSTP == false && ExSSCN && ExFMCN == false && CPUChoice == 1 && BlockI2C == false,
                              let pSSCN = ACPIRename.generateUniqueRename(dsdtData: dsdtBin, target: "SSCN", replacement: "XSCN", isNameOp: true) {
                        ocPatches.append(pSSCN)
                    }
                }
                if ocPatches.isEmpty && needsCRSRename {
                    let hasAML = (ACPIRename.compileDSLIfNeeded(dslPath: DSDTFile, deviceHint: TPAD)?.count ?? 0) > 0
                    RenameLabel.string += "    - Note: No unique _CRS method found for \(TPAD) in DSDT (AML loaded: \(hasAML)). Check if \(TPAD) is defined in an external SSDT.\n\n"
                }
                for p in ocPatches {
                    RenameLabel.string += "    - Comment:  \(p.comment)\n"
                    if !p.base.isEmpty {
                        RenameLabel.string += "      Base:     \(p.base)\n"
                    }
                    RenameLabel.string += "      Find:     \(p.findHex)  [Base64: \(p.findBase64)]\n"
                    RenameLabel.string += "      Replace:  \(p.replaceHex)  [Base64: \(p.replaceBase64)]\n\n"
                }
                if PollingEnabled {
                    RenameLabel.string += "    VoodooI2C Polling Mode Options\n"
                    RenameLabel.string += "    - Boot-arg (NVRAM -> boot-args): -vi2c-force-polling\n"
                    RenameLabel.string += "    - Or DeviceProperties (I2C\(scope) PCI path): force-polling = <01000000> (Data)\n\n"
                }
            } else if BlockI2C {
                RenameLabel.string += "    Add Rename EFI/Clover/config.plist\n"
                RenameLabel.string += "    Find _STA:          5F 53 54 41\n"
                RenameLabel.string += "    Replace XSTA:       58 53 54 41\n"
                RenameLabel.string += "    Target Bridge \(BlockBus): \(HexBlockBus)\n\n"
            }
            if !needsCRSRename && !ExUSTP && !(InterruptEnabled && GPI0NeedsXSTA) && !BlockI2C {
                RenameLabel.string += "    No ACPI binary renames required! Just enable the generated SSDT(s).\n\n"
            } else {
                RenameLabel.string += "Please apply the rename(s) above in the given order.\n\n"
            }
            RenameLabel.string += "++++++++++++++++++++++++++++++++++++++\n\n"
            GenReadme(Rename: RenameLabel.string)
            exportOpenCorePatchPlist()
        }

        func exportOpenCorePatchPlist() {
            var patchesToExport: [ACPIRenamePatch] = []
            let needsCRSRename = !(ExAPIC == false && ExGPIO == false && APICPIN < 47) && !(InterruptEnabled && ExGPIO && !ExAPIC && HasGNUMInINI)
            if InterruptEnabled || PollingEnabled {
                if needsCRSRename,
                   let dsdtBin = ACPIRename.compileDSLIfNeeded(dslPath: DSDTFile, deviceHint: TPAD),
                   let pCRS = ACPIRename.generateUniqueRename(dsdtData: dsdtBin, target: "_CRS", replacement: "XCRS", deviceHint: TPAD, acpiBasePath: "\\_SB.\(PCIRoot).I2C\(scope).\(TPAD)") {
                    patchesToExport.append(pCRS)
                }
                if InterruptEnabled && GPI0NeedsXSTA && ExGPIO && (APICPIN > 47 || (APICPIN == 0 && ExAPIC)),
                   let gpi0Bin = ACPIRename.compileDSLIfNeeded(dslPath: DSDTFile, deviceHint: "GPI0"),
                   let pSTA = ACPIRename.generateUniqueRename(dsdtData: gpi0Bin, target: "_STA", replacement: "XSTA", deviceHint: "GPI0", acpiBasePath: GPI0Path) {
                    patchesToExport.append(pSTA)
                }
                if let dsdtBin = ACPIRename.compileDSLIfNeeded(dslPath: DSDTFile, deviceHint: TPAD) {
                    if ExUSTP && BlockI2C == false,
                       let pUSTP = ACPIRename.generateUniqueRename(dsdtData: dsdtBin, target: "USTP", replacement: "XSTP", isNameOp: true) {
                        patchesToExport.append(pUSTP)
                    } else if ExUSTP == false && ExSSCN && ExFMCN == false && CPUChoice == 1 && BlockI2C == false,
                              let pSSCN = ACPIRename.generateUniqueRename(dsdtData: dsdtBin, target: "SSCN", replacement: "XSCN", isNameOp: true) {
                        patchesToExport.append(pSSCN)
                    }
                }
            }
            guard !patchesToExport.isEmpty else { return }
            let plistItems: [[String: Any]] = patchesToExport.map { p in
                [
                    "Base": p.base,
                    "BaseSkip": 0,
                    "Comment": p.comment,
                    "Count": 0,
                    "Enabled": true,
                    "Find": Data(base64Encoded: p.findBase64) ?? Data(),
                    "Limit": 0,
                    "Mask": Data(),
                    "OemTableId": Data(),
                    "Replace": Data(base64Encoded: p.replaceBase64) ?? Data(),
                    "ReplaceMask": Data(),
                    "Skip": 0,
                    "TableLength": 0,
                    "TableSignature": Data()
                ]
            }
            let root: [String: Any] = ["ACPI": ["Patch": plistItems]]
            if let plistData = try? PropertyListSerialization.data(fromPropertyList: root, format: .xml, options: 0) {
                try? FileManager.default.createDirectory(atPath: FolderPath, withIntermediateDirectories: true, attributes: nil)
                let plistURL = URL(fileURLWithPath: FolderPath).appendingPathComponent("OC-ACPI-Patch.plist")
                try? plistData.write(to: plistURL)
            }
        }
    
    func BreakCombine() {
        print("BreakCombine()")
        verbose(text: "Start func : BreakCombine()")
        for BreakIndex in 0...3 {
            CRSInfo[CRSInfo.count - 1 - (total + 1 - (CheckConbLine + 7)) + BreakIndex] = ""
        }
    }
    
    func GenSPED() {
        print("GenSPED()")
        verbose(text: "Start func : GenSPED()")
        if CPUChoice == 0 || CPUChoice == 3 {
            if scope == "0" || scope == "2" || scope == "3" {
                ManualSPED[0] = Spacing + "Name (SSCN, Package () { 432, 507, 30 })"
                ManualSPED[1] = Spacing + "Name (FMCN, Package () { 72, 160, 30 })"
            } else if scope == "1" {
                ManualSPED[0] = Spacing + "Name (SSCN, Package () { 528, 640, 30 })"
                ManualSPED[1] = Spacing + "Name (FMCN, Package () { 128, 160, 30 })"
            }
        } else if CPUChoice == 1 {
            if ExSSCN {
                CNL_H_SPED[0] = "/* "
                CNL_H_SPED[1] = " * Find SSCN:          53 53 43 4E"
                CNL_H_SPED[2] = " * Replace XSCN:       58 53 43 4E"
                CNL_H_SPED[3] = " */"
            }
            if CNL_H_SPED[0] == "" {
                CNL_H_SPED[0] = "/*\n * Purpose:  Provides SSCN (Standard Mode, 100 kHz) and FMCN (Fast Mode, 400 kHz) I2C bus clock timing packages (SCL High, SCL Low, SDA Hold) for controller I2C\(scope) so VoodooI2C can initialize bus speed properly."
                CNL_H_SPED[1] = " * OpenCore: Place SSDT-I2C\(scope)-SPED.aml into EFI/OC/ACPI and enable it in config.plist -> ACPI -> Add"
                CNL_H_SPED[2] = " * Clover:   Place SSDT-I2C\(scope)-SPED.aml into EFI/CLOVER/ACPI/patched"
                CNL_H_SPED[3] = " */"
            }
            CNL_H_SPED[4] = "DefinitionBlock(\"\", \"SSDT\", 2, \"HACK\", \"I2C\(scope)SPED\", 0)"
            CNL_H_SPED[5] = "{"
            CNL_H_SPED[6] = "    External(_SB.\(PCIRoot).I2C" + scope + ", DeviceObj)"
            CNL_H_SPED[7] = "    External(SSD" + scope + ", IntObj)"
            CNL_H_SPED[8] = "    External(SSH" + scope + ", IntObj)"
            CNL_H_SPED[9] = "    External(SSL" + scope + ", IntObj)"
            CNL_H_SPED[10] = "    Scope(\\_SB.\(PCIRoot).I2C\(scope))"
            CNL_H_SPED[11] = "    {"
            CNL_H_SPED[12] = #"        If (_OSI ("Darwin"))"#
            CNL_H_SPED[13] = "        {"
            CNL_H_SPED[14] = "            Method (PKGX, 3, Serialized)"
            CNL_H_SPED[15] = "            {"
            CNL_H_SPED[16] = "                Name (PKG, Package (0x03)"
            CNL_H_SPED[17] = "                {"
            CNL_H_SPED[18] = "                    Zero, "
            CNL_H_SPED[19] = "                    Zero, "
            CNL_H_SPED[20] = "                    Zero"
            CNL_H_SPED[21] = "                })"
            CNL_H_SPED[22] = "                Store (Arg0, Index (PKG, Zero))"
            CNL_H_SPED[23] = "                Store (Arg1, Index (PKG, One))"
            CNL_H_SPED[24] = "                Store (Arg2, Index (PKG, 0x02))"
            CNL_H_SPED[25] = "                Return (PKG)"
            CNL_H_SPED[26] = "            }"
            CNL_H_SPED[27] = "            Method (SSCN, 0, NotSerialized)"
            CNL_H_SPED[28] = "            {"
            CNL_H_SPED[29] = "                Return (PKGX (SSH" + scope + ", SSL" + scope + ", SSD" + scope + "))"
            CNL_H_SPED[30] = "            }"
            CNL_H_SPED[31] = "            Method (FMCN, 0, NotSerialized)"
            CNL_H_SPED[32] = "            {"
            CNL_H_SPED[33] = "                Name (PKG, Package (0x03)"
            CNL_H_SPED[34] = "                {"
            CNL_H_SPED[35] = "                    0x0101, "
            CNL_H_SPED[36] = "                    0x012C, "
            CNL_H_SPED[37] = "                    0x62"
            CNL_H_SPED[38] = "                })"
            CNL_H_SPED[39] = "                Return (PKG)"
            CNL_H_SPED[40] = "            }"
            CNL_H_SPED[41] = "        }"
            CNL_H_SPED[42] = "    }"
            CNL_H_SPED[43] = "}"
            CNL_H_SPED[44] = ""
            CNL_H_SPED[45] = ""
            CNL_H_SPED[46] = ""
            CNL_H_SPED[47] = ""
            
            let path:String = FolderPath + "/SSDT-I2C\(scope)-SPED.dsl"
            var fileContent:String = ""
            for Genindex in 0..<CNL_H_SPED.count{
                if CNL_H_SPED[Genindex] != "" && CNL_H_SPED[Genindex] != "\n" {
                    fileContent += CNL_H_SPED[Genindex] + "\n"
                }
            }
            try! FileManager.default.createDirectory(atPath: FolderPath, withIntermediateDirectories: true, attributes: nil)
            if FileManager.default.fileExists(atPath: path) {
                try! FileManager.default.removeItem(atPath: path)
                FileManager.default.createFile(atPath: path, contents: nil, attributes: nil)
            } else {
                FileManager.default.createFile(atPath: path, contents: nil, attributes: nil)
            }
            try! fileContent.write(toFile: path, atomically: true, encoding: String.Encoding.utf8)
            iasl(path: path)
        }
    }
    
    func GenSKL() {

    }
    
    func GenBlockI2C() {
        
    }
    
    func verbose(text:String) {
        VerboseTextView.string += text
    }
    
    @IBAction func OpenVerbose(_ sender: Any) {
        VerboseWindow.setIsVisible(true)
    }
    
    @IBAction func OpenMacLog(_ sender: Any) {
        let t = Process()
        t.launchPath = Bundle.main.path(forResource: "maclog", ofType: nil)
        t.arguments = ["-b", "-F", "voodoo"]
        t.launch()
    }
    
    func controlTextDidChange(_ notification: Notification) {
        let senderField = notification.object as? NSTextField
        if senderField == nil || senderField === DeviceName {
            let upper = DeviceName.stringValue.uppercased()
            if upper != DeviceName.stringValue {
                DeviceName.stringValue = upper
            }
            if DeviceName.stringValue.count > 4 {
                DeviceName.stringValue = String(DeviceName.stringValue.prefix(4))
            }
            if DeviceName.stringValue.count < 4 {
                Next2.isEnabled = false
            } else {
                TPAD = DeviceName.stringValue
                Device = "Device (\(TPAD))"
                Next2.isEnabled = true
            }
        }
        if senderField == nil || senderField === APICPinText {
            if APICPinText.stringValue.count >= 2 {
                if !APICPinText.stringValue.hasPrefix("0x") {
                    APICPinText.stringValue = "0x"
                }
            } else {
                APICPinText.stringValue = "0x"
            }
            if APICPinText.stringValue.count > 4 {
                APICPinText.stringValue = String(APICPinText.stringValue.prefix(4))
            }
            if APICPinText.stringValue.count < 4 {
                alert.buttons[0].isEnabled = false
                Warning.stringValue = ""
            } else {
                let val = Int(strtoul(APICPinText.stringValue, nil, 16))
                if val >= 24 && val <= 119 {
                    alert.buttons[0].isEnabled = true
                    Warning.stringValue = ""
                    APICPin = APICPinText.stringValue
                    APICPIN = val
                    verbose(text: "APIC Pin you input is \(APICPin)\n")
                } else {
                    alert.buttons[0].isEnabled = false
                    Warning.stringValue = NSLocalizedString("APIC Pin should be between 0x18 and 0x77", comment: "")
                }
            }
        }
    }
    
    func Pop_up(messageText:String, informativeText:String) {
        let Pop_up = NSAlert()
        Pop_up.messageText = messageText
        Pop_up.informativeText = informativeText
        Pop_up.alertStyle = .informational
        Pop_up.addButton(withTitle: NSLocalizedString("OK", comment: ""))
        Pop_up.runModal()
    }
    
    func iasl(path:String) {
        guard let iaslBin = Bundle.main.path(forResource: "iasl", ofType: nil) else { return }
        let t = Process()
        let outPipe = Pipe()
        let errPipe = Pipe()
        t.standardOutput = outPipe
        t.standardError = errPipe
        t.launchPath = iaslBin
        t.arguments = [path]
        do {
            try t.run()
            let errData = errPipe.fileHandleForReading.readDataToEndOfFile()
            t.waitUntilExit()
            if t.terminationStatus != 0, let errStr = String(data: errData, encoding: .utf8), !errStr.isEmpty {
                verbose(text: "iasl warning/error on \(URL(fileURLWithPath: path).lastPathComponent):\n\(errStr)\n")
            }
        } catch {
            verbose(text: "Failed to run iasl: \(error.localizedDescription)\n")
        }
    }
    
    @IBAction func SaveLog(_ sender: Any) {
        let b = Process()
        let pipe1 = Pipe()
        b.standardOutput = pipe1
        b.launchPath = "/usr/bin/log"
        b.arguments = ["show", "--predicate", "(eventMessage CONTAINS[c] \"VoodooI2C\") || (eventMessage CONTAINS[c] \"VoodooGPIO\")", "--last", "boot"]// "--start", "\(curDate)"]
        b.launch()
        b.waitUntilExit()
        var data:Data
        data = pipe1.fileHandleForReading.readDataToEndOfFile()
        let Log = String(data: data, encoding: String.Encoding.utf8)!
        
        let path = FolderPath + "/GenI2C.log"
        try! FileManager.default.createDirectory(atPath: FolderPath, withIntermediateDirectories: true, attributes: nil)
        if FileManager.default.fileExists(atPath: path) {
            try! FileManager.default.removeItem(atPath: path)
            FileManager.default.createFile(atPath: path, contents: nil, attributes: nil)
        } else {
            FileManager.default.createFile(atPath: path, contents: nil, attributes: nil)
        }
        try! Log.write(toFile: path, atomically: true, encoding: String.Encoding.utf8)
        NSWorkspace.shared.selectFile(path, inFileViewerRootedAtPath: FolderPath)
    }
    
    @IBAction func SelectAMLPath(_ sender: Any) {
        let openPanel:NSOpenPanel = NSOpenPanel()
        openPanel.canChooseDirectories = true
        openPanel.canChooseFiles = false
        openPanel.allowsMultipleSelection = false
        openPanel.beginSheetModal(for: window, completionHandler: {result in
            if (result == NSApplication.ModalResponse.OK), let url = openPanel.urls.first {
                openPanel.close()
                DSDTFile = url.path
                self.AMLPath.stringValue = url.path
                self.Decomplie.isEnabled = true
            }
        })
    }
    
    @IBAction func Disassemble(_ sender: Any) {
        guard let iaslBin = Bundle.main.path(forResource: "iasl", ofType: nil) else { return }
        let dirURL = URL(fileURLWithPath: AMLPath.stringValue)
        let fm = FileManager.default
        guard let items = try? fm.contentsOfDirectory(at: dirURL, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles]) else {
            Pop_up(messageText: "Failed!", informativeText: "Unable to read selected directory.")
            return
        }
        let amlFiles = items.filter { $0.pathExtension.lowercased() == "aml" }.map { $0.path }.sorted()
        guard !amlFiles.isEmpty else {
            Pop_up(messageText: "Failed!", informativeText: "No .aml files found in the selected folder.")
            return
        }

        func runIaslDisasm(extraFlags: [String]) -> (status: Int32, log: String) {
            let task = Process()
            let pipe = Pipe()
            task.standardOutput = pipe
            task.standardError = pipe
            task.launchPath = iaslBin
            task.arguments = extraFlags + amlFiles
            do {
                try task.run()
                let outData = pipe.fileHandleForReading.readDataToEndOfFile()
                task.waitUntilExit()
                return (task.terminationStatus, String(data: outData, encoding: .utf8) ?? "")
            } catch {
                return (-1, error.localizedDescription)
            }
        }

        var result = runIaslDisasm(extraFlags: ["-d"])
        let generatedDSLs = amlFiles.map { URL(fileURLWithPath: $0).deletingPathExtension().appendingPathExtension("dsl").path }
        let anyCreated = generatedDSLs.contains { fm.fileExists(atPath: $0) }
        if !anyCreated {
            result = runIaslDisasm(extraFlags: ["-d", "-da"])
        }

        DisassemblerVerbose.string = result.log
        let finalDSLs = generatedDSLs.filter { fm.fileExists(atPath: $0) }
        if let firstDSL = finalDSLs.first {
            Pop_up(messageText: "Success!", informativeText: "Decompiled \(finalDSLs.count) ACPI table(s).")
            NSWorkspace.shared.selectFile(firstDSL, inFileViewerRootedAtPath: dirURL.path)
        } else {
            Pop_up(messageText: "Failed!", informativeText: "Could not decompile ACPI tables.")
        }
    }
    
    @IBAction func Diagnosis(_ sender: Any) {
        State1.isHidden = true
        State2.isHidden = true
        State3.isHidden = true
        State4.isHidden = true
        State5.isHidden = true
        State6.isHidden = true
        Indicator1.startAnimation(self)
        Indicator2.startAnimation(self)
        Indicator3.startAnimation(self)
        Indicator4.startAnimation(self)
        Indicator5.startAnimation(self)
        Indicator6.startAnimation(self)
        
        if DiagnosisCPU() {
            Indicator1.stopAnimation(self)
            State1.isHidden = false
        } else {
            Indicator1.stopAnimation(self)
            State1.isHidden = false
            State1.image = NSImage.init(named: "NSStatusUnavailable")
        }
        if DiagnosisAppleIntel().0 {
            Indicator2.stopAnimation(self)
            State2.isHidden = false
            State2.image = NSImage.init(named: "NSStatusUnavailable")
        } else {
            Indicator2.stopAnimation(self)
            State2.isHidden = false
        }
        if DiagnosisAppleIntel().1 {
            Indicator3.stopAnimation(self)
            State3.isHidden = false
            State3.image = NSImage.init(named: "NSStatusUnavailable")
        } else {
            Indicator3.stopAnimation(self)
            State3.isHidden = false
        }
        if DiagnosisVoodooI2C() {
            Indicator4.stopAnimation(self)
            State4.isHidden = false
        } else {
            Indicator4.stopAnimation(self)
            State4.isHidden = false
            State4.image = NSImage.init(named: "NSStatusUnavailable")
        }
        if DiagnosisMT2() {
            Indicator5.stopAnimation(self)
            State5.isHidden = false
        } else {
            Indicator5.stopAnimation(self)
            State5.isHidden = false
            State5.image = NSImage.init(named: "NSStatusUnavailable")
        }
        var haveError:Bool = false, haveWarning:Bool = false
        var Errors = [String]()
        let queue = DispatchQueue.init(label: "queue")
        queue.async {
            (haveError, haveWarning, Errors) = DiagnosisLog()
            if haveError {
                DispatchQueue.main.async {
                    self.Indicator6.stopAnimation(self)
                    self.State6.isHidden = false
                    self.State6.image = NSImage.init(named: "NSStatusUnavailable")
                    for error in Errors {
                        self.ErrorLabel.string += error + "\n"
                    }
                }
            } else if haveWarning && !haveError {
                DispatchQueue.main.async {
                    self.DiagnosisScrollView.isHidden = false
                    self.Indicator6.stopAnimation(self)
                    self.State6.isHidden = false
                    for error in Errors {
                        self.ErrorLabel.string += error + "\n"
                    }
                    self.State6.image = NSImage.init(named: "NSStatusPartiallyAvailable")
                }
            } else {
                DispatchQueue.main.async {
                    self.Indicator6.stopAnimation(self)
                    self.State6.isHidden = false
                }
            }
        }
    }
    
    @IBAction func Feedback(_ sender: Any) {
        Pop_up(messageText: NSLocalizedString("Report your bug", comment: ""), informativeText: NSLocalizedString("Please open a new issue on Github", comment: ""))
        NSWorkspace.shared.open(URL(string: "https://github.com/Baio1977/GenI2C/issues")!)
    }
    
    func updateDockIconWithVersionBadge() {
        let ver = (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String) ?? "2.0"
        let labelText = "V\(ver)"
        let baseIcon = NSApplication.shared.applicationIconImage ?? NSWorkspace.shared.icon(forFile: Bundle.main.bundlePath)
        let size = NSSize(width: 512, height: 512)
        let badged = NSImage(size: size, flipped: false) { rect in
            baseIcon.draw(in: rect, from: .zero, operation: .sourceOver, fraction: 1.0)

            let font = NSFont.systemFont(ofSize: 108, weight: .heavy)
            let attrs: [NSAttributedString.Key: Any] = [
                .font: font,
                .foregroundColor: NSColor.white
            ]
            let attrStr = NSAttributedString(string: labelText, attributes: attrs)
            let textSize = attrStr.size()
            let padX: CGFloat = 34
            let padY: CGFloat = 14
            let badgeW = textSize.width + padX * 2
            let badgeH = textSize.height + padY * 2
            let margin: CGFloat = 20
            let badgeRect = NSRect(x: rect.width - badgeW - margin, y: margin, width: badgeW, height: badgeH)

            let path = NSBezierPath(roundedRect: badgeRect, xRadius: badgeH / 2.2, yRadius: badgeH / 2.2)
            NSColor.systemPurple.setFill()
            path.fill()
            NSColor.white.setStroke()
            path.lineWidth = 7
            path.stroke()

            let textRect = NSRect(
                x: badgeRect.origin.x + (badgeRect.width - textSize.width) / 2,
                y: badgeRect.origin.y + (badgeRect.height - textSize.height) / 2,
                width: textSize.width,
                height: textSize.height
            )
            attrStr.draw(in: textRect)
            return true
        }
        NSApplication.shared.applicationIconImage = badged
        NSApp.dockTile.display()
    }

    func applicationDidFinishLaunching(_ aNotification: Notification) {
        updateDockIconWithVersionBadge()
        // Insert code here to initialize your application
        let attention = NSAlert()
        attention.messageText = NSLocalizedString("Terms of Use", comment: "")
        attention.informativeText = NSLocalizedString("TERMS_OF_USE_BODY", comment: "")
        attention.addButton(withTitle: NSLocalizedString("Agree", comment: ""))
        attention.addButton(withTitle: NSLocalizedString("Disagree", comment: ""))
        attention.beginSheetModal(for: self.window, completionHandler: {response -> Void in
            print(response.rawValue)
            if response.rawValue == 1001 {
                exit(0)
            }
        })
        
        let infoDictionary = Bundle.main.infoDictionary!
        let minorVersion = infoDictionary["CFBundleShortVersionString"]!//版本号（内部标示） let appVersion = minorVersion as! String
        Version.stringValue = "Version \(minorVersion)"
        
        mainWindow.standardWindowButton(.zoomButton)?.isHidden = true
        mainWindow = NSApplication.shared.windows[0]
        checkGitHubUpdates(userInitiated: false)
        
        let CPUModel = Process()
        let pipeCPU = Pipe()
        CPUModel.standardOutput = pipeCPU
        CPUModel.launchPath = "/usr/sbin/sysctl"
        CPUModel.arguments = ["-n", "machdep.cpu.brand_string"]
        try? CPUModel.run()
        let CPUdata = pipeCPU.fileHandleForReading.readDataToEndOfFile()
        CPUModel.waitUntilExit()
        CPUInfo = (String(data: CPUdata, encoding: .utf8) ?? "Unknown").trimmingCharacters(in: .whitespacesAndNewlines)
        CPUModelLabel.stringValue += CPUInfo
        let kextstat = Process()
        let pipe1 = Pipe()
        kextstat.standardOutput = pipe1
        kextstat.launchPath = "/usr/sbin/kextstat"
        kextstat.arguments = ["-b", "com.alexandred.VoodooI2C"]
        kextstat.launch()
        let kextdata = pipe1.fileHandleForReading.readDataToEndOfFile()
        let kextStrings = String(data: kextdata, encoding: String.Encoding.utf8)!.components(separatedBy: "\n")
        if kextStrings.count <= 2 {
            Gen4ThisComputer.isEnabled = false
            IssueLabel.stringValue += "VoodooI2C is not loaded\n"
            isVooLoaded = false
            StateLabel.stringValue += NSLocalizedString("Not Loaded", comment: "")
            VersionLabel.stringValue += NSLocalizedString("nil", comment: "")
            DeviceNameLabel.stringValue += NSLocalizedString("nil", comment: "")
            IONameLabel.stringValue +=  NSLocalizedString("nil", comment: "")
            ModeLabel.stringValue += NSLocalizedString("nil", comment: "")
            PinLabel.stringValue +=  "Pin : " + NSLocalizedString("nil", comment: "")
            SatelliteLabel.stringValue += NSLocalizedString("nil", comment: "")
        } else {
            isVooLoaded = true
            StateLabel.stringValue += NSLocalizedString("Loaded", comment: "")
            let Satellites = ["com.alexandred.VoodooI2CHID", "me.kishorprins.VoodooI2CELAN", "com.alexandred.VoodooI2CSynaptics", "me.kishorprins.VoodooI2CFTE", "org.coolstar.VoodooI2CAtmelMXT", "com.blankmac.VoodooI2CUPDDEngine"]
            for i in Satellites {
                let Satellite = Process()
                let SatellitePipe = Pipe()
                Satellite.standardOutput = SatellitePipe
                Satellite.launchPath = "/usr/sbin/kextstat"
                Satellite.arguments = ["-b", i]
                Satellite.launch()
                let Satellitedata = SatellitePipe.fileHandleForReading.readDataToEndOfFile()
                let SatelliteStrings = String(data: Satellitedata, encoding: String.Encoding.utf8)!.components(separatedBy: "\n")
                if SatelliteStrings.count > 2 {
                    SatelliteLabel.stringValue += i.components(separatedBy: ".")[2] + " "
                }
            }
            let ioregPCI = Process()
            let pipePCI = Pipe()
            ioregPCI.standardOutput = pipePCI
            ioregPCI.launchPath = "/usr/sbin/ioreg"
            ioregPCI.arguments = ["-x", "-n", "PCI0", "-r", "-d", "3"]
            ioregPCI.launch()
            var PCIdata = pipePCI.fileHandleForReading.readDataToEndOfFile()
            var PCIOutput = String(data: PCIdata, encoding: String.Encoding.utf8)!
            if !PCIOutput.contains("I2C") {
                let ioregPC00 = Process()
                let pipePC00 = Pipe()
                ioregPC00.standardOutput = pipePC00
                ioregPC00.launchPath = "/usr/sbin/ioreg"
                ioregPC00.arguments = ["-x", "-n", "PC00", "-r", "-d", "3"]
                ioregPC00.launch()
                PCIdata = pipePC00.fileHandleForReading.readDataToEndOfFile()
                PCIOutput = String(data: PCIdata, encoding: String.Encoding.utf8)!
            }
            let PCIStrings = PCIOutput.components(separatedBy: "\n")
            var I2CCount:Int = 0
            for line in 0..<PCIStrings.count {
                if PCIStrings[line].contains("I2C") {
                    I2CCount += 1
                }
            }
            var index:Int = 0
            var I2CName = [String](repeating: "", count: I2CCount)
            for line in 0..<PCIStrings.count {
                if PCIStrings[line].contains("I2C") {
                    I2CName[index] = String(PCIStrings[line][PCIStrings[line].index(PCIStrings[line].startIndex, offsetBy: 8)..<PCIStrings[line].index(PCIStrings[line].startIndex, offsetBy: 12)])
                    index += 1
                }
            }
            
            for i in 0..<I2CCount {
                let ioregI2C = Process()
                let pipeI2C = Pipe()
                ioregI2C.standardOutput = pipeI2C
                ioregI2C.launchPath = "/usr/sbin/ioreg"
                ioregI2C.arguments = ["-x", "-n", I2CName[i], "-r", "-d", "5"]
                ioregI2C.launch()
                let I2Cdata = pipeI2C.fileHandleForReading.readDataToEndOfFile()
                let I2CStrings = String(data: I2Cdata, encoding: String.Encoding.utf8)!
                if I2CStrings.contains("<class VoodooI2CDeviceNub") {
                    isNameFound = true
                    Gen4ThisComputer.isEnabled = true
                    NativeDeviceName = String(I2CStrings[I2CStrings.index(I2CStrings.startIndex, offsetBy: I2CStrings.positionOf(sub: "<class VoodooI2CDeviceNub")-6)..<I2CStrings.index(I2CStrings.startIndex, offsetBy: I2CStrings.positionOf(sub: "<class VoodooI2CDeviceNub")-2)])
                }
            }
            if isNameFound {
                DeviceNameLabel.stringValue += NativeDeviceName
            } else {
                Gen4ThisComputer.isEnabled = false
                IssueLabel.stringValue += "Native device name not found\n"
            }
            
            let VoodooI2CInfo = kextStrings[1][kextStrings[1].index(kextStrings[1].startIndex, offsetBy: 52)..<kextStrings[1].endIndex].components(separatedBy: " ")
            let VoodooI2CVersion = VoodooI2CInfo[1].replacingOccurrences(of: "(", with: "").replacingOccurrences(of: ")", with: "")
            VersionLabel.stringValue += VoodooI2CVersion
            let ioreg = Process()
            let pipe = Pipe()
            ioreg.standardOutput = pipe
            ioreg.launchPath = "/usr/sbin/ioreg"
            ioreg.arguments = ["-x", "-n", NativeDeviceName, "-r"]
            ioreg.launch()
            let ioregdata = pipe.fileHandleForReading.readDataToEndOfFile()
            let ioregStrings = String(data: ioregdata, encoding: String.Encoding.utf8)!.components(separatedBy: "\n")
            var openline:Int = 0
            var closeline:Int = 0
            for line in 0..<ioregStrings.count {
                if ioregStrings[line].contains("<class VoodooI2CDeviceNub") {
                    openline = line + 2
                    for i in 1..<ioregStrings.count - line {
                        if ioregStrings[line + i].contains("}") && !ioregStrings[line + i].contains("=") {
                            closeline = line + i - 1
                            break
                        }
                    }
                    break
                }
            }
            var ioregVoodooI2C = [String](repeating: "", count: closeline - openline + 1)
            for line in openline...closeline {
                ioregVoodooI2C[line - openline] = ioregStrings[line]
            }
            for line in 0..<ioregVoodooI2C.count {
                if ioregVoodooI2C[line].contains("IOName") {
                    IONameLabel.stringValue += ioregVoodooI2C[line][ioregVoodooI2C[line].index(ioregVoodooI2C[line].startIndex, offsetBy: 18)..<ioregVoodooI2C[line].index(ioregVoodooI2C[line].startIndex, offsetBy: ioregVoodooI2C[line].count - 1)]
                }
                if ioregVoodooI2C[line].contains("IOInterruptControllers") {
                    
                }
                if ioregVoodooI2C[line].contains("IOInterruptSpecifiers") {
                    NativePin = String(ioregVoodooI2C[line][ioregVoodooI2C[line].index(ioregVoodooI2C[line].startIndex, offsetBy: 34)..<ioregVoodooI2C[line].index(ioregVoodooI2C[line].startIndex, offsetBy: 36)])
                    PinLabel.stringValue += "Pin : 0x" + NativePin
                }
                if ioregVoodooI2C[line].contains("IOInterruptControllers") {
                    if ioregVoodooI2C[line].contains("io-apic") {
                        PinLabel.stringValue = "APIC " + PinLabel.stringValue
                        if NativePin == "" || Int(strtoul(NativePin, nil, 16)) > 47 {
                            ModeLabel.stringValue += NSLocalizedString("Polling", comment: "")
                        } else {
                            ModeLabel.stringValue += NSLocalizedString("Interrupt(APIC)", comment: "")
                        }
                    } else {
                        ModeLabel.stringValue += NSLocalizedString("Interrupt(GPIO)", comment: "")
                        PinLabel.stringValue = "GPIO " + PinLabel.stringValue
                    }
                }
                if ioregVoodooI2C[line].contains("gpioPin") {
                    NativePin = String(ioregVoodooI2C[line][ioregVoodooI2C[line].index(ioregVoodooI2C[line].startIndex, offsetBy: 18)..<ioregVoodooI2C[line].endIndex])
                    PinLabel.stringValue = "GPIO Pin : " + NativePin
                    ModeLabel.stringValue += NSLocalizedString("Interrupt(GPIO)", comment: "")
                }
            }
        }
        /*
         let accessory = NSTextField(frame: NSRect(x: 0, y: 0, width: 50, height: 20))
         let font = NSFont.systemFont(ofSize: NSFont.systemFontSize)
         accessory.stringValue = "0x"
         accessory.isEditable = true
         accessory.drawsBackground = true
         */
        alert.accessoryView = InputAPICPin
        alert.messageText = NSLocalizedString("No native APIC found", comment: "")
        alert.informativeText = NSLocalizedString("Failed to extract APIC Pin. Please input your APIC Pin in Hex, and start with \"0x\"", comment: "")
        alert.helpAnchor = "NSAlert"
        alert.showsHelp = true
        //alert.showsSuppressionButton = true
        alert.alertStyle = .informational
        alert.addButton(withTitle: NSLocalizedString("OK", comment: "")).isEnabled = false
        //alert.window.contentView?.addSubview(AlertView)
    }
    
    func application(_ sender: NSApplication, openFile filename: String) -> Bool {
        DSDTFile = ACPIRename.registerInputFile(path: filename)
        DSDTPath.stringValue = DSDTFile
        verbose(text: "\(DSDTFile)\n")
        MainTab.selectTabViewItem(GenSSDTTab)
        Next1.isEnabled = true
        return true
    }
    
    
    //Handle for the dock icon click
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if flag {
            return false
        } else {
            window.makeKeyAndOrderFront(self)
            return true
        }
    }
    
    func applicationWillTerminate(_ aNotification: Notification) {
        // Insert code here to tear down your application
    }
    
    @IBAction func Github(_ sender: Any) {
        NSWorkspace.shared.open(URL(string: "https://github.com/Baio1977/GenI2C")!)
    }
    @IBAction func VoodooI2C(_ sender: Any) {
        NSWorkspace.shared.open(URL(string: "https://github.com/VoodooI2C/VoodooI2C")!)
    }
    @IBAction func OCLittleTraslated(_ sender: Any) {
        NSWorkspace.shared.open(URL(string: "https://github.com/5T33Z0/OC-Little-Translated")!)
    }
    @IBAction func OCAT(_ sender: Any) {
        NSWorkspace.shared.open(URL(string: "https://github.com/ic005k/OCAuxiliaryTools")!)
    }

    @IBAction func checkForUpdates(_ sender: Any) {
        checkGitHubUpdates(userInitiated: true)
    }

    func checkGitHubUpdates(userInitiated: Bool) {
        let host = "api." + "github.com"
        let apiEndpoint = ["https:/", host, "repos", "Baio1977", "GenI2C", "releases", "latest"].joined(separator: "/")
        guard let url = URL(string: apiEndpoint) else { return }
        var request = URLRequest(url: url)
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.timeoutInterval = 10

        URLSession.shared.dataTask(with: request) { data, _, error in
            if let error = error {
                if userInitiated {
                    DispatchQueue.main.async {
                        self.Pop_up(
                            messageText: NSLocalizedString("Update Check Failed", comment: ""),
                            informativeText: error.localizedDescription
                        )
                    }
                }
                return
            }

            guard let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let tagName = json["tag_name"] as? String else {
                if userInitiated {
                    DispatchQueue.main.async {
                        self.Pop_up(
                            messageText: NSLocalizedString("Update Check Failed", comment: ""),
                            informativeText: "Invalid response from GitHub API."
                        )
                    }
                }
                return
            }

            let remoteVersion = tagName.trimmingCharacters(in: CharacterSet(charactersIn: "vV "))
            let currentVersion = (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0")
                .trimmingCharacters(in: CharacterSet(charactersIn: "vV "))

            let fallbackPage = ["https:/", "github.com", "Baio1977", "GenI2C", "releases", "latest"].joined(separator: "/")
            let htmlUrl = (json["html_url"] as? String) ?? fallbackPage
            let releaseNotes = (json["body"] as? String) ?? ""

            DispatchQueue.main.async {
                if self.isVersion(remoteVersion, newerThan: currentVersion) {
                    let alert = NSAlert()
                    alert.messageText = String(format: NSLocalizedString("New Version Available: %@", comment: ""), tagName)
                    alert.informativeText = String(
                        format: NSLocalizedString("Current version: %@\n\n%@", comment: ""),
                        currentVersion,
                        releaseNotes
                    )
                    alert.addButton(withTitle: NSLocalizedString("Download Update", comment: ""))
                    alert.addButton(withTitle: NSLocalizedString("Later", comment: ""))
                    if alert.runModal() == .alertFirstButtonReturn, let releaseURL = URL(string: htmlUrl) {
                        NSWorkspace.shared.open(releaseURL)
                    }
                } else if userInitiated {
                    self.Pop_up(
                        messageText: NSLocalizedString("You're up to date!", comment: ""),
                        informativeText: String(format: NSLocalizedString("GenI2C %@ is currently the latest version.", comment: ""), currentVersion)
                    )
                }
            }
        }.resume()
    }

    private func isVersion(_ remote: String, newerThan local: String) -> Bool {
        let rParts = remote.split(separator: ".").compactMap { Int($0) }
        let lParts = local.split(separator: ".").compactMap { Int($0) }
        let maxCount = max(rParts.count, lParts.count)
        for i in 0..<maxCount {
            let r = i < rParts.count ? rParts[i] : 0
            let l = i < lParts.count ? lParts[i] : 0
            if r > l { return true }
            if r < l { return false }
        }
        return false
    }
}

extension String {
    //返回第一次出现的指定子字符串在此字符串中的索引
    //（如果backwards参数设置为true，则返回最后出现的位置）
    func positionOf(sub:String, backwards:Bool = false)->Int {
        var pos = -1
        if let range = range(of:sub, options: backwards ? .backwards : .literal ) {
            if !range.isEmpty {
                pos = self.distance(from:startIndex, to:range.lowerBound)
            }
        }
        return pos
    }
}
