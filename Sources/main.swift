//
//  main.swift
//  小红书 Mac 客户端
//
//  原生 Swift + WKWebView，无 Electron、无 Tauri 运行时。
//

import AppKit

let sharedApplication = NSApplication.shared
let appDelegate = AppDelegate()
sharedApplication.delegate = appDelegate
sharedApplication.setActivationPolicy(.regular)
sharedApplication.run()
