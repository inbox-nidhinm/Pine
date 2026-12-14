import SwiftUI

// The controls of the Settings window and its Version History card, drawn as
// the Thread Design System's (`Theme.Thread`), as Twine's are.

/// A small square glyph button (Thread / Icon button): it lights its ground
/// only under the pointer, and is dimmed only when it cannot be used.
struct IconButton: View {
    let icon: Icon
    var size: CGFloat = Theme.Thread.iconButton
    var iconBox: CGFloat = Theme.Thread.iconRow
    let action: () -> Void

    @State private var hovering = false
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            IconView(icon, size: iconBox)
                .foregroundStyle(!isEnabled ? Theme.Thread.inkTertiary
                                 : hovering ? Theme.Thread.inkPrimary : Theme.Thread.inkSecondary)
                .opacity(isEnabled ? 1 : 0.4)
                .frame(width: size, height: size)
                .background(RoundedRectangle(cornerRadius: Theme.Thread.radiusControl)
                    .fill(hovering && isEnabled ? Theme.Thread.fillHighlight : .clear))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
    }
}

/// A button with a word on it, for what is not a setting (Thread / Button,
/// Outline): a pill across its column with a hairline round it, the soft
/// highlight under the pointer.
struct PanelButton: View {
    let title: String
    let action: () -> Void

    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(ThemeFont.label)
                .foregroundStyle(Theme.Thread.inkPrimary)
                .lineLimit(1)
                .padding(.horizontal, Theme.Thread.space14)
                .frame(maxWidth: .infinity)
                .frame(height: Theme.Thread.button)
                .background(Capsule().fill(hovering ? Theme.Thread.fillHighlight : .clear))
                .overlay(Capsule().strokeBorder(Theme.Thread.borderControl, lineWidth: Theme.Thread.hairline))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
    }
}

/// The switch (Thread / Switch): a 32 by 20 pill, olive when on and grey when
/// off, its white knob 2 in from the end it rests at.
struct PillToggle: View {
    let isOn: Bool
    let toggle: () -> Void

    @State private var hovering = false

    var body: some View {
        let inset = (Theme.Thread.switchHeight - Theme.Thread.switchKnob) / 2
        Button(action: toggle) {
            ZStack(alignment: isOn ? .trailing : .leading) {
                Capsule()
                    .fill(isOn ? (hovering ? Theme.Thread.fillAccentHover : Theme.Thread.fillAccent)
                          : Theme.Thread.fillNeutral)
                Circle()
                    .fill(Theme.Thread.fillKnob)
                    .shadow(color: Theme.Thread.knobShadow, radius: 1, y: 1)
                    .frame(width: Theme.Thread.switchKnob, height: Theme.Thread.switchKnob)
                    .padding(.horizontal, inset)
            }
            .frame(width: Theme.Thread.switchWidth, height: Theme.Thread.switchHeight)
            .animation(Theme.switchSlide, value: isOn)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .accessibilityValue(isOn ? "On" : "Off")
    }
}

extension View {
    /// A field's ground (Thread / Field): the raised surface, 8 round, with a
    /// faint line round it. `lit` lays the soft highlight over it, for hover;
    /// `ring` replaces the line with a one-point ring of that colour.
    func threadField(lit: Bool = false, ring: Color? = nil) -> some View {
        background {
            RoundedRectangle(cornerRadius: Theme.Thread.radiusControl)
                .fill(Theme.Thread.surfaceElevated)
                .overlay(RoundedRectangle(cornerRadius: Theme.Thread.radiusControl)
                    .fill(lit ? Theme.Thread.fillHighlight : .clear))
                .overlay(RoundedRectangle(cornerRadius: Theme.Thread.radiusControl)
                    .strokeBorder(ring ?? Theme.Thread.borderField,
                                  lineWidth: ring == nil ? Theme.Thread.hairline : Theme.hairline))
        }
    }

    /// A card over the page, as Thread's menus and dialogs: the raised
    /// surface with its grain, a hairline edge and the two soft shadows.
    func threadCard(corner: CGFloat) -> some View {
        background(RoundedRectangle(cornerRadius: corner)
            .fill(Theme.Thread.surfaceElevated)
            .grained()
            .clipShape(RoundedRectangle(cornerRadius: corner)))
            .overlay(RoundedRectangle(cornerRadius: corner)
                .strokeBorder(Theme.Thread.borderHairline, lineWidth: Theme.Thread.hairline))
            .clipShape(RoundedRectangle(cornerRadius: corner))
            .shadow(color: Theme.Thread.shadow, radius: Theme.Thread.shadowNearRadius, y: Theme.Thread.shadowNearY)
            .shadow(color: Theme.Thread.shadow, radius: Theme.Thread.shadowRadius, y: Theme.Thread.shadowY)
    }
}
