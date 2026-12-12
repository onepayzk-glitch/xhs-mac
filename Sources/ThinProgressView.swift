//
//  ThinProgressView.swift
//
//  顶部 3pt 加载进度条。只在本次导航耗时超过阈值时才淡入，
//  避免快速点击时闪一下条纹，破坏"丝滑"感。
//

import AppKit
import QuartzCore

final class ThinProgressView: NSView {

    private let fillLayer = CALayer()
    private var storedProgress: CGFloat = 0

    private let revealDelay: TimeInterval = 0.18

    var barColor: NSColor = .systemRed {
        didSet { fillLayer.backgroundColor = barColor.cgColor }
    }

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.masksToBounds = true
        layer?.backgroundColor = NSColor.clear.cgColor

        fillLayer.backgroundColor = barColor.cgColor
        layer?.addSublayer(fillLayer)

        alphaValue = 0
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layout() {
        super.layout()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        fillLayer.frame = CGRect(x: 0, y: 0,
                                 width: bounds.width * storedProgress,
                                 height: bounds.height)
        CATransaction.commit()
    }

    // MARK: - API

    /// 导航开始。
    func begin() {
        storedProgress = 0
        applyFrame(animated: false)
        alphaValue = 0

        DispatchQueue.main.asyncAfter(deadline: .now() + revealDelay) { [weak self] in
            guard let self else { return }
            guard self.storedProgress > 0, self.storedProgress < 1 else { return }
            NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.12
                context.allowsImplicitAnimation = true
                self.animator().alphaValue = 1
            }
        }
    }

    /// 更新进度（0...1）。
    func update(_ progress: Double) {
        let clamped = CGFloat(min(max(progress, 0), 1))
        guard clamped >= storedProgress || clamped >= 1 else { return }
        storedProgress = clamped
        applyFrame(animated: true)
        if alphaValue < 1, clamped > 0, clamped < 1 {
            alphaValue = 1
        }
    }

    /// 导航结束：补满后淡出。
    func finish() {
        storedProgress = 1
        applyFrame(animated: true)

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { [weak self] in
            guard let self else { return }
            NSAnimationContext.runAnimationGroup({ context in
                context.duration = 0.22
                self.animator().alphaValue = 0
            }, completionHandler: {
                self.storedProgress = 0
                CATransaction.begin()
                CATransaction.setDisableActions(true)
                self.fillLayer.frame = .zero
                CATransaction.commit()
            })
        }
    }

    // MARK: - 私有

    private func applyFrame(animated: Bool) {
        CATransaction.begin()
        if animated {
            CATransaction.setAnimationDuration(0.2)
            CATransaction.setAnimationTimingFunction(CAMediaTimingFunction(name: .easeOut))
        } else {
            CATransaction.setDisableActions(true)
        }
        fillLayer.frame = CGRect(x: 0, y: 0,
                                 width: bounds.width * storedProgress,
                                 height: bounds.height)
        CATransaction.commit()
    }
}
