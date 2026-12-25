//
//  AppDelegate.swift
//  StayInFront
//
//  Created by jun.ogino on 2023/11/08.
//

import Cocoa

@main
class AppDelegate: NSObject, NSApplicationDelegate {

    var toggleMenuHandler: (() -> Void)?

    /// App Nap を止めておくためのトークン。保持している間だけ有効。
    private var noAppNapActivity: NSObjectProtocol?

    func applicationDidFinishLaunching(_ aNotification: Notification) {
        // 他のアプリで作業している間に App Nap で処理が間引かれ、
        // マイク音声の送信が途切れないようにする。
        // .userInitiated だとMacのスリープまで止めてしまうので、スリープは許可する版を使う。
        noAppNapActivity = ProcessInfo.processInfo.beginActivity(
            options: [.userInitiatedAllowingIdleSystemSleep, .latencyCritical],
            reason: "Gatherの通話でマイク音声を途切れさせないため"
        )

        let stayInFrontMenu = NSMenuItem(title: "Stay in Front", action: #selector(menuClicked), keyEquivalent: "stay in front")
        stayInFrontMenu.target = self
        stayInFrontMenu.state = .on

        if let fileMenu = NSApp.menu?.items.first(where: {$0.title == "Window" })?.submenu {
            fileMenu.addItem(stayInFrontMenu)
        }

        // target を nil にして、レスポンダチェーン上の WindowController に届ける
        let reloadMenu = NSMenuItem(title: "Reload Page", action: #selector(WindowController.reloadPage(_:)), keyEquivalent: "r")
        if let viewMenu = NSApp.menu?.items.first(where: { $0.title == "View" })?.submenu {
            viewMenu.insertItem(reloadMenu, at: 0)
            viewMenu.insertItem(.separator(), at: 1)
        }
    }

    func applicationWillTerminate(_ aNotification: Notification) {
        // Insert code here to tear down your application
    }

    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
        return true
    }

    @IBAction func menuClicked(_ sender: NSMenuItem) {
        sender.state = sender.state == .on ? .off : .on
        toggleMenuHandler?()
    }
}

