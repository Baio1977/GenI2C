//
//  GenReadme.swift
//  GenI2C
//
//  Created by 梁怀宇 on 2019/7/1.
//  Copyright © 2019 梁怀宇. All rights reserved.
//

import Foundation

func GenReadme (Rename: String) {
    print("GenReadme()")
    var Readme:String = ""
    Readme += NSLocalizedString("1. OpenCore Bootloader: Put VoodooI2C and the Satellite into EFI/OC/Kexts, place generated SSDT-*.aml into EFI/OC/ACPI, and import/merge OC-ACPI-Patch.plist (or insert the rename(s) below) into config.plist (ACPI -> Patch — powered by ACPIRename logic by corpnewt: https://github.com)\n", comment: "")
    Readme += NSLocalizedString("2. Clover Bootloader : Put VoodooI2C and the Satellite into Clover/Kexts/Other , place SSDT aml files into Clover/ACPI/patched and insert rename(s) in config.plist\n", comment: "")
    Readme += Rename
    Readme += NSLocalizedString("3. If you have problems, report them here: https://github.com", comment: "")
    
    let path:String = FolderPath + "/Readme.txt"
    try? FileManager.default.createDirectory(atPath: FolderPath, withIntermediateDirectories: true, attributes: nil)
    try? Readme.write(toFile: path, atomically: true, encoding: String.Encoding.utf8)
}
