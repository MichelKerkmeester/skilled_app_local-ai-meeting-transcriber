// ───────────────────────────────────────────────────────────────
// MODULE: Hover Tip State Shots
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The pictures of the tip's place: centred under its control, slid inside at the left and right
// edges, and above the control at the foot of the screen. Every name in them is invented.
import AppKit
import SwiftUI
@testable import TranscriberApp

@MainActor
enum HoverTipStateShots {
    typealias Shot = ScreenshotReferenceRenderTests.Shot

    static func screens() -> [Shot] {
        let screen = CGRect(x: 0, y: 0, width: 760, height: 420)
        let room = TranscriberHoverTipLayout.usable(frame: screen,
                                                    visible: CGRect(x: 0, y: 0, width: 760, height: 390),
                                                    topInset: 30)
        func shot(_ name: String, _ state: String, control: CGRect, pointer: CGPoint) -> Shot {
            .init(name: name, state: state, size: NSSize(width: 760, height: 420), view: { _ in
                tipCanvas(control: control, pointer: pointer, room: room)
            })
        }
        return [
            shot("tip-middle", "The tip centred under its control, the pointer resting at the control's left edge",
                 control: CGRect(x: 330, y: 200, width: 100, height: 24), pointer: CGPoint(x: 334, y: 212)),
            shot("tip-left-edge", "The tip slid just enough to stay inside at the left edge of the screen",
                 control: CGRect(x: 2, y: 200, width: 100, height: 24), pointer: CGPoint(x: 6, y: 212)),
            shot("tip-right-edge", "The tip slid just enough to stay inside at the right edge of the screen",
                 control: CGRect(x: 658, y: 200, width: 100, height: 24), pointer: CGPoint(x: 754, y: 212)),
            shot("tip-foot", "The tip above its control at the foot of the screen, where no room stays below",
                 control: CGRect(x: 330, y: 10, width: 100, height: 24), pointer: CGPoint(x: 334, y: 22)),
            diagShot("dbg-d-full", .full),
            diagShot("dbg-a-plaintip", .plainTip),
            diagShot("dbg-e-fixedframe", .fixedFrame),
            diagShot("dbg-f-fixedSize", .fixedSizeVariant),
        ]
    }

    static func components() -> [Shot] { [] }

    // MARK: - Diagnostics (temporary)

    private enum DiagVariant { case full, plainTip, fixedFrame, fixedSizeVariant }

    private static func diagShot(_ name: String, _ variant: DiagVariant) -> Shot {
        .init(name: name, state: "diagnostic", size: NSSize(width: 760, height: 420), view: { _ in
            diagCanvas(tag: name, variant: variant)
        })
    }

    private static func diagCanvas(tag: String, variant: DiagVariant) -> AnyView {
        let screen = CGRect(x: 0, y: 0, width: 760, height: 420)
        let room = TranscriberHoverTipLayout.usable(frame: screen,
                                                    visible: CGRect(x: 0, y: 0, width: 760, height: 390),
                                                    topInset: 30)
        let control = CGRect(x: 330, y: 200, width: 100, height: 24)
        let pointer = CGPoint(x: 334, y: 212)
        let text = "Closes the meeting without keeping it"
        let tipSize = NSHostingView(rootView: TranscriberHoverTip(text: text)).fittingSize
        let origin = TranscriberHoverTipLayout.origin(control: control, pointer: pointer, size: tipSize, screen: room)
        let height: CGFloat = 420
        let flip = { (y: CGFloat) in height - y }
        print("DIAGCANVAS \(tag) zoom=\(TranscriberTheme.zoom.factor) tipSize=\(tipSize) origin=\(origin)")
        func probe(_ label: String) -> some View { TipProbe(label: "\(tag)-\(label)") }
        let tip: AnyView
        switch variant {
        case .plainTip:
            tip = AnyView(
                Text(text).font(TranscriberTheme.callout()).foregroundStyle(TranscriberTheme.textPrimary)
                    .padding(.horizontal, TranscriberTheme.spacing8)
                    .padding(.vertical, TranscriberTheme.spacing6)
                    .background(TranscriberTheme.backgroundRaised,
                                in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerButton))
            )
        case .fixedFrame:
            tip = AnyView(TranscriberHoverTip(text: text)
                .frame(width: tipSize.width, height: tipSize.height))
        case .fixedSizeVariant:
            tip = AnyView(TranscriberHoverTip(text: text).fixedSize())
        default:
            tip = AnyView(TranscriberHoverTip(text: text))
        }
        let zstack = ZStack(alignment: .topLeading) {
            Rectangle().fill(TranscriberTheme.backgroundBase)
                .overlay(probe("ground"))
            Rectangle().fill(TranscriberTheme.backgroundRaised)
                .frame(height: 30)
                .overlay {
                    Text("Menu bar").font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                }
                .overlay(probe("band"))
            Text("Close")
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .frame(width: control.width, height: control.height)
                .background(TranscriberTheme.surfacePrimary,
                            in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
                .overlay(probe("button"))
                .position(x: control.midX, y: flip(control.midY))
            Circle().fill(TranscriberTheme.textTertiary)
                .frame(width: 6, height: 6)
                .overlay(probe("dot"))
                .position(x: pointer.x, y: flip(pointer.y))
            tip
                .overlay(probe("tip"))
                .position(x: origin.x + tipSize.width / 2, y: flip(origin.y + tipSize.height / 2))
        }
        let framed = AnyView(zstack.frame(width: 760, height: height))
        func measure(_ label: String, _ v: AnyView) {
            let a = v.sizeThatFits(ProposedViewSize(width: 760, height: 420))
            let b = v.sizeThatFits(ProposedViewSize(width: nil, height: nil))
            let c = v.sizeThatFits(ProposedViewSize(width: 760, height: nil))
            let d = v.sizeThatFits(ProposedViewSize(width: nil, height: 420))
            print("DIAGMEASURE \(tag)-\(label) fit760x420=\(a) unbounded=\(b) fit760xnil=\(c) fitNilx420=\(d) intrinsic=\(NSHostingView(rootView: v).intrinsicContentSize)")
        }
        measure("realtip", AnyView(TranscriberHoverTip(text: text)))
        measure("plaintip", AnyView(Text(text).font(TranscriberTheme.callout())
            .padding(.horizontal, TranscriberTheme.spacing8).padding(.vertical, TranscriberTheme.spacing6)))
        measure("zstack", AnyView(zstack))
        measure("button", AnyView(Text("Close").font(TranscriberTheme.callout()).frame(width: 100, height: 24)))
        return AnyView(framed.overlay(probe("zstack")))
    }

    /// One mock screen with its menu bar, the control, the pointer and the tip the layout places.
    /// The words are wider than the control, so the edge pictures show the tip slid inside.
    private static func tipCanvas(control: CGRect, pointer: CGPoint, room: CGRect) -> AnyView {
        let text = "Closes the meeting without keeping it"
        let tipSize = NSHostingView(rootView: TranscriberHoverTip(text: text)).fittingSize
        let origin = TranscriberHoverTipLayout.origin(control: control, pointer: pointer, size: tipSize, screen: room)
        let height: CGFloat = 420
        let flip = { (y: CGFloat) in height - y }
        print("TIPCANVAS control=\(control) pointer=\(pointer) room=\(room) tipSize=\(tipSize) origin=\(origin) buttonPos=(\(control.midX),\(flip(control.midY))) tipPos=(\(origin.x + tipSize.width / 2),\(flip(origin.y + tipSize.height / 2)))")
        return AnyView(
            ZStack(alignment: .topLeading) {
                Rectangle().fill(TranscriberTheme.backgroundBase)
                Rectangle().fill(TranscriberTheme.backgroundRaised)
                    .frame(height: 30)
                    .overlay {
                        Text("Menu bar").font(TranscriberTheme.caption())
                            .foregroundStyle(TranscriberTheme.textTertiary)
                    }
                Text("Close")
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .frame(width: control.width, height: control.height)
                    .background(TranscriberTheme.surfacePrimary, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
                    .overlay {
                        RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
                            .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline)
                    }
                    .position(x: control.midX, y: flip(control.midY))
                Circle().fill(TranscriberTheme.textTertiary)
                    .frame(width: 6, height: 6)
                    .position(x: pointer.x, y: flip(pointer.y))
                TranscriberHoverTip(text: text)
                    .position(x: origin.x + tipSize.width / 2, y: flip(origin.y + tipSize.height / 2))
            }
            .frame(width: 760, height: height)
        )
    }
}

/// Prints one child's frame in window coordinates whenever the layout moves it.
private struct TipProbe: View {
    let label: String

    var body: some View {
        GeometryReader { geo in
            let frame = geo.frame(in: .global)
            let _ = print("TIPPROBE \(label) global=\(frame) size=\(geo.size)")
            Color.clear
        }
    }
}