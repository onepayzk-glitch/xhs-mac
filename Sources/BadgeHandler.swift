//
//  BadgeHandler.swift
//  把网页里的未读数同步到 Dock 角标 —— Web 端本身做不到这件事。
//

import AppKit
import WebKit

final class BadgeHandler: NSObject, WKScriptMessageHandler {

    private var lastCount = -1

    func userContentController(_ userContentController: WKUserContentController,
                               didReceive message: WKScriptMessage) {
        guard let number = message.body as? NSNumber else { return }
        let count = number.intValue

        guard count != lastCount else { return }
        lastCount = count

        DispatchQueue.main.async {
            NSApp.dockTile.badgeLabel = count > 0 ? (count > 99 ? "99+" : "\(count)") : nil
            NSApp.dockTile.display()
        }
    }
}
