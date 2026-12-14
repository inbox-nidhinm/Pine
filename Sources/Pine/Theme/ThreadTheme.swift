import SwiftUI
import AppKit

extension Theme {
    /// The Settings window's look: the Thread Design System, Twine's own (the
    /// Twine Figma file, RRnath7INm7WH7CGLOfLdH, page 544:5265), taken for
    /// Settings alone at the user's asking on 14 December 2026. The menu bar
    /// panel and the Compare card keep the Flip values above.
    ///
    /// Every value is Twine's, under Twine's name (`surfaceGround` is Twine's
    /// `Theme.surfaceGround` and the Figma variable surface/ground), each
    /// colour with a light and a dark value, so the two can be checked side by
    /// side. The olive accent is Thread's, not the Mac's: in Settings it marks
    /// a switch that is on and a shortcut being recorded.
    enum Thread {

        // MARK: Colours (Thread Colours)

        /// The page. Warm off-white light, near black dark.
        static let surfaceGround = pair("#f7f7f2", "#292929")
        /// Menus, cards over the page, and fields.
        static let surfaceElevated = pair("#ffffff", "#363635")

        static let inkPrimary = pair("#292929", "#fcfcf8")
        static let inkSecondary = pair("#72726e", "#9e9e99")
        static let inkTertiary = pair("#acada8", "#818179")
        /// Words on the olive.
        static let inkOnAccent = pair("#fcfcf8", "#fcfcf8")

        /// The soft highlight: hover, and the tile under a row's icon.
        static let fillHighlight = pair("#625a220f", "#ffffff0f")
        /// A step stronger: hover over something already highlighted.
        static let fillHighlightStrong = pair("#56512e1f", "#ffffff26")
        /// The olive, for what is on, and a step lighter under the pointer.
        static let fillAccent = pair("#5b6f00", "#5b6f00")
        static let fillAccentHover = pair("#6c8205", "#6c8205")
        /// A switch that is off.
        static let fillNeutral = pair("#acada8", "#72726e")
        /// A switch's knob, and its small shadow.
        static let fillKnob = pair("#ffffff", "#fcfcf8")
        static let knobShadow = Color.black.opacity(0.12)

        /// Rules between sections and rows, and the edge of every card.
        static let borderHairline = pair("#47432a33", "#ffffff26")
        /// The outline of an outline pill.
        static let borderControl = pair("#d4d3ca", "#424242")
        /// The faint line round a field.
        static let borderField = pair("#47432a1f", "#ffffff12")

        /// The shadow under a menu or card: a near one and a far one.
        static let shadow = pair("#0000001a", "#0000004d")
        /// Over the page, behind Version History.
        static let dialogScrim = pair("#0000001f", "#00000059")

        // MARK: Sizes (Thread Size, Thread Radius, Thread Spacing)

        /// Every line is half a point.
        static let hairline: CGFloat = 0.5
        /// Fields, menu fields and menu items.
        static let control: CGFloat = 28
        /// A pill button.
        static let button: CGFloat = 32
        /// The switch: a 32 by 20 pill, its knob 16 round.
        static let switchWidth: CGFloat = 32
        static let switchHeight: CGFloat = 20
        static let switchKnob: CGFloat = 16
        /// A small icon in a row or a control.
        static let iconRow: CGFloat = 16
        /// A square glyph button, as Version History's close button.
        static let iconButton: CGFloat = 24

        static let radiusControl: CGFloat = 8
        static let radiusRow: CGFloat = 8
        static let radiusWell: CGFloat = 8
        static let radiusMenu: CGFloat = 12
        /// Version History, as Twine's search, shortcuts and export screen.
        static let radiusDialog: CGFloat = 16

        static let space2: CGFloat = 2
        static let space4: CGFloat = 4
        static let space6: CGFloat = 6
        static let space8: CGFloat = 8
        static let space10: CGFloat = 10
        static let space14: CGFloat = 14
        static let space20: CGFloat = 20

        /// A menu: round its items, its narrowest, and its gap under the
        /// field it came out of.
        static let menuPad: CGFloat = 4
        static let menuMinWidth: CGFloat = 168
        static let menuGap: CGFloat = 4

        /// The two shadows under a menu or card.
        static let shadowNearRadius: CGFloat = 3
        static let shadowNearY: CGFloat = 4
        static let shadowRadius: CGFloat = 7.5
        static let shadowY: CGFloat = 10

        // MARK: The Settings page (Twine's Settings page)

        /// A row: its height, the icon tile at its left and the icon on it,
        /// the control at its right, and the dashes between two rows.
        static let settingsRow: CGFloat = 56
        static let settingsTile: CGFloat = 32
        static let settingsTileIcon: CGFloat = 16
        static let settingsControl: CGFloat = 150
        static let settingsDash: [CGFloat] = [3, 3]
        /// Above a section's name, and below its last row.
        static let settingsSectionPad: CGFloat = 24
        /// The Version History button at the foot, and the foot's strip.
        static let settingsButton: CGFloat = 140
        static let settingsFoot: CGFloat = 46

        // MARK: Making them

        /// A colour for each appearance from Thread's hex codes, light first
        /// as the Figma collection lists them; eight digits carry alpha.
        static func pair(_ light: String, _ dark: String) -> Color {
            Theme.adaptive(dark: Color(nsColor: rgba(dark)), light: Color(nsColor: rgba(light)))
        }

        private static func rgba(_ hex: String) -> NSColor {
            let digits = hex.dropFirst()
            let value = UInt64(digits, radix: 16) ?? 0
            let hasAlpha = digits.count == 8
            let rgb = hasAlpha ? value >> 8 : value
            let alpha = hasAlpha ? CGFloat(value & 0xFF) / 255 : 1
            return NSColor(srgbRed: CGFloat((rgb >> 16) & 0xFF) / 255, green: CGFloat((rgb >> 8) & 0xFF) / 255,
                           blue: CGFloat(rgb & 0xFF) / 255, alpha: alpha)
        }
    }
}
