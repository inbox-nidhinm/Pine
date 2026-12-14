import SwiftUI
import AppKit
import Observation

/// One choice in a Settings menu.
struct SettingsMenuEntry: Identifiable {
    let id = UUID()
    let title: String
    /// The choice in force: a tick at the row's end, as Twine's.
    let checked: Bool
    let action: () -> Void
}

/// The menu that is up in the Settings window, if any. Pine draws its own, as
/// Twine does (Thread / Menu), rather than an `NSMenu`, which brings its own
/// corner, highlight and material.
@MainActor
@Observable
final class SettingsMenu {
    private(set) var entries: [SettingsMenuEntry] = []
    /// Where the menu's top-left goes, from the window's top-left.
    private(set) var origin: CGPoint = .zero
    /// The row the pointer or the arrow keys are on: the one Return picks.
    var highlighted: Int?

    @ObservationIgnored private var keys: Any?

    var isOpen: Bool { !entries.isEmpty }

    /// Opens a menu: while it is up, the arrows move through it, Return or
    /// Space picks and Escape closes it, and no key reaches the page.
    func show(_ entries: [SettingsMenuEntry], at origin: CGPoint) {
        self.entries = entries
        self.origin = origin
        highlighted = nil
        if keys == nil {
            keys = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
                MainActor.assumeIsolated { self?.key(event) ?? false } ? nil : event
            }
        }
    }

    func dismiss() {
        entries = []
        highlighted = nil
        if let keys { NSEvent.removeMonitor(keys) }
        keys = nil
    }

    func pick(_ index: Int) {
        guard entries.indices.contains(index) else { return }
        let action = entries[index].action
        dismiss()
        action()
    }

    /// True when the key was the menu's.
    private func key(_ event: NSEvent) -> Bool {
        guard isOpen else { return false }
        switch event.keyCode {
        case 125, 126:
            let by = event.keyCode == 125 ? 1 : -1
            if let now = highlighted {
                highlighted = (now + by + entries.count) % entries.count
            } else {
                highlighted = by > 0 ? 0 : entries.count - 1
            }
        case 36, 76, 49:
            if let at = highlighted { pick(at) }
        case 53:
            dismiss()
        default:
            break
        }
        return true
    }
}

/// A named choice's control (Thread / Menu field): the choice in force and a
/// chevron, on a field; a click opens the menu just under it.
struct MenuField: View {
    let value: String
    let entries: () -> [SettingsMenuEntry]

    @Environment(SettingsMenu.self) private var menu
    @State private var frame: CGRect = .zero
    @State private var hovering = false

    var body: some View {
        Button {
            // Flush with the field's left edge and just under it, so the
            // menu reads as having come out of it.
            menu.show(entries(), at: CGPoint(x: frame.minX, y: frame.maxY + Theme.Thread.menuGap))
        } label: {
            HStack(spacing: Theme.Thread.space6) {
                Text(value)
                    .font(ThemeFont.label)
                    .foregroundStyle(Theme.Thread.inkPrimary)
                    .lineLimit(1)
                Spacer(minLength: 0)
                IconView(.chevronDown, size: Theme.Thread.iconRow)
                    .foregroundStyle(Theme.Thread.inkSecondary)
            }
            .padding(.leading, Theme.Thread.space10)
            .padding(.trailing, Theme.Thread.space8)
            .frame(height: Theme.Thread.control)
            .frame(maxWidth: .infinity)
            .threadField(lit: hovering)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .named(SettingsMenuLayer.space)) } action: { frame = $0 }
    }
}

/// Draws the open menu over the whole Settings window. A click anywhere
/// outside it puts it away and does nothing else, as a system menu's would.
struct SettingsMenuLayer: View {
    /// The coordinate space the window's root names, which menu fields
    /// measure themselves in.
    nonisolated static let space = "settings"

    @Environment(SettingsMenu.self) private var menu

    var body: some View {
        if menu.isOpen {
            GeometryReader { geo in
                let bounds = geo.size
                let origin = menu.origin
                ZStack(alignment: .topLeading) {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture { menu.dismiss() }
                    card
                        .fixedSize()
                        // Kept inside the window.
                        .alignmentGuide(.leading) { d in
                            -min(origin.x, max(bounds.width - d.width - Theme.floatInset, 0))
                        }
                        .alignmentGuide(.top) { d in
                            -min(max(origin.y, Theme.floatInset), max(bounds.height - d.height - Theme.floatInset, 0))
                        }
                }
                .frame(width: bounds.width, height: bounds.height, alignment: .topLeading)
            }
        }
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(menu.entries.enumerated()), id: \.element.id) { index, entry in
                MenuItemRow(title: entry.title, checked: entry.checked, lit: menu.highlighted == index,
                            hover: { inside in
                                if inside { menu.highlighted = index } else if menu.highlighted == index { menu.highlighted = nil }
                            }) {
                    menu.pick(index)
                }
            }
        }
        .padding(Theme.Thread.menuPad)
        .frame(minWidth: Theme.Thread.menuMinWidth, alignment: .leading)
        .threadCard(corner: Theme.Thread.radiusMenu)
    }
}

/// A menu's item (Thread / Menu item): 28 high, the soft highlight under the
/// pointer, a tick at its end for the choice in force.
private struct MenuItemRow: View {
    let title: String
    let checked: Bool
    let lit: Bool
    let hover: (Bool) -> Void
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Thread.space8) {
                Text(title)
                    .font(ThemeFont.label)
                    .foregroundStyle(Theme.Thread.inkPrimary)
                    .lineLimit(1)
                Spacer(minLength: checked ? Theme.Thread.space20 : 0)
                if checked {
                    IconView(.check, size: Theme.Thread.iconRow)
                        .foregroundStyle(Theme.Thread.inkSecondary)
                }
            }
            .padding(.horizontal, Theme.Thread.space8)
            .frame(height: Theme.Thread.control)
            .background(RoundedRectangle(cornerRadius: Theme.Thread.radiusRow)
                .fill(lit ? Theme.Thread.fillHighlight : .clear))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover(perform: hover)
    }
}
