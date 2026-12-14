import SwiftUI
import AppKit
import Carbon
import ServiceManagement

/// The Settings window, drawn as Twine's Settings page in the Thread Design
/// System (`Theme.Thread`; the user's request, 14 December 2026): the title
/// under the traffic lights over a hairline, then one column of sections, each
/// its name over its rows (an icon on its tile, a name, the control at the
/// right), dashes between rows and a hairline between sections; at the foot,
/// over another hairline, Version History and the build.
struct SettingsView: View {
    @AppStorage(AppSettings.uppercaseHexKey) private var uppercaseHex = true
    @AppStorage(AppSettings.includeHashKey) private var includeHash = true
    @AppStorage(AppSettings.appearanceKey) private var appearance = AppSettings.Appearance.system.rawValue
    @AppStorage(AppSettings.presenceKey) private var presence = AppSettings.Presence.menuBar.rawValue
    @AppStorage(AppSettings.grainKey) private var grain = true
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled
    @State private var showsHistory = false
    @State private var menu = SettingsMenu()

    var body: some View {
        ZStack {
            VStack(alignment: .leading, spacing: 0) {
                Text("Settings")
                    .font(ThemeFont.display(Theme.settingsTitle))
                    .foregroundStyle(Theme.Thread.inkPrimary)
                    .padding(.horizontal, Theme.settingsMargin)
                    .padding(.bottom, Theme.panelPad)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .frame(height: Theme.settingsTitleBlock, alignment: .bottom)

                rule

                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        shortcut
                        rule
                        hexCodes
                        rule
                        general
                    }
                }
                .scrollIndicators(.never)

                // Not a setting: nothing here changes what the app does, so it
                // sits apart, at the foot.
                rule
                HStack(spacing: Theme.Thread.space8) {
                    PanelButton(title: "Version History") { showsHistory = true }
                        .frame(width: Theme.Thread.settingsButton)
                    Text("Build \(VersionHistory.version) · \(VersionHistory.release)")
                        .font(ThemeFont.caption)
                        .foregroundStyle(Theme.Thread.inkTertiary)
                }
                .padding(.horizontal, Theme.settingsMargin)
                .frame(height: Theme.Thread.settingsFoot)
            }
            .frame(width: Theme.settingsWindow.width, height: Theme.settingsWindow.height)

            if showsHistory {
                VersionHistoryCard { showsHistory = false }
            }

            SettingsMenuLayer()
        }
        .coordinateSpace(.named(SettingsMenuLayer.space))
        .environment(menu)
        .background(Theme.Thread.surfaceGround.grained().ignoresSafeArea())
        // Up under the hidden title bar, so the window is exactly its size;
        // the title block leaves room for the traffic lights.
        .ignoresSafeArea()
        .onDisappear { menu.dismiss() }
    }

    // MARK: Sections

    private var shortcut: some View {
        section("Global Shortcut") {
            row(.eyedropper, "Pick colour") {
                ShortcutField()
            }
        }
    }

    private var hexCodes: some View {
        section("Hex Codes") {
            row(tile: AnyView(Text("A").font(ThemeFont.hex)), "Uppercase") {
                PillToggle(isOn: uppercaseHex) { uppercaseHex.toggle() }
            }
            dashes
            row(tile: AnyView(Text("#").font(ThemeFont.hex)), "Include #") {
                PillToggle(isOn: includeHash) { includeHash.toggle() }
            }
            dashes
            row(tile: AnyView(RoundedRectangle(cornerRadius: Theme.radiusSwatch)
                    .fill(Theme.accent)
                    .frame(width: Theme.swatch, height: Theme.swatch)),
                "Copied as") {
                Text(AppSettings.formatHex(Self.sample, uppercase: uppercaseHex, hash: includeHash))
                    .font(ThemeFont.hex)
                    .foregroundStyle(Theme.Thread.inkSecondary)
            }
        }
    }

    private var general: some View {
        section("General") {
            row(tile: AnyView(AppearanceGlyph()), "Appearance") {
                MenuField(value: AppSettings.Appearance(rawValue: appearance)?.name ?? "") {
                    AppSettings.Appearance.allCases.map { choice in
                        SettingsMenuEntry(title: choice.name, checked: choice.rawValue == appearance) {
                            appearance = choice.rawValue
                            NotificationCenter.default.post(name: AppSettings.appearanceChanged, object: nil)
                        }
                    }
                }
                .frame(width: Theme.Thread.settingsControl)
            }
            dashes
            row(tile: AnyView(IconView(.settings, size: Theme.Thread.settingsTileIcon)), "Show Pine in") {
                MenuField(value: AppSettings.Presence(rawValue: presence)?.name ?? "") {
                    AppSettings.Presence.allCases.map { choice in
                        SettingsMenuEntry(title: choice.name, checked: choice.rawValue == presence) {
                            presence = choice.rawValue
                            NotificationCenter.default.post(name: AppSettings.presenceChanged, object: nil)
                        }
                    }
                }
                .frame(width: Theme.Thread.settingsControl)
            }
            dashes
            row(tile: AnyView(GrainGlyph()), "Grain") {
                PillToggle(isOn: grain) { grain.toggle() }
            }
            dashes
            row(.power, "Launch at login") {
                PillToggle(isOn: launchAtLogin) { setLaunchAtLogin(!launchAtLogin) }
            }
        }
    }

    /// The colour the Copied as row shows: the Mac's accent, as Pine's own.
    private static var sample: NSColor { .controlAccentColor }

    private func setLaunchAtLogin(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            NSLog("Launch at login could not be changed: \(error)")
        }
        // What the system says, whether or not the change took.
        launchAtLogin = SMAppService.mainApp.status == .enabled
    }

    // MARK: Pieces

    /// A kind of setting: its name over its rows, flat on the page. The
    /// hairlines round it are the page's.
    private func section<Content: View>(_ title: String, @ViewBuilder _ rows: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Theme.Thread.space4) {
            Text(title)
                .font(ThemeFont.labelStrong)
                .foregroundStyle(Theme.Thread.inkSecondary)
            VStack(alignment: .leading, spacing: 0) { rows() }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Theme.settingsMargin)
        .padding(.top, Theme.Thread.settingsSectionPad)
        .padding(.bottom, Theme.Thread.settingsSectionPad - Self.rowInset)
    }

    /// The hairline across the page between title, sections and foot.
    private var rule: some View {
        Rectangle().fill(Theme.Thread.borderHairline).frame(height: Theme.Thread.hairline)
    }

    /// The dashed line between two rows of a section.
    private var dashes: some View {
        Line()
            .stroke(Theme.Thread.borderHairline,
                    style: StrokeStyle(lineWidth: Theme.Thread.hairline, dash: Theme.Thread.settingsDash))
            .frame(height: Theme.Thread.hairline)
    }

    /// The room a row leaves above and below its tile.
    private static let rowInset = (Theme.Thread.settingsRow - Theme.Thread.settingsTile) / 2

    /// An icon on its tile, a name, and the control at the right.
    private func row<Control: View>(_ icon: Icon, _ label: String,
                                    @ViewBuilder _ control: () -> Control) -> some View {
        row(tile: AnyView(IconView(icon, size: Theme.Thread.settingsTileIcon)), label, control)
    }

    private func row<Control: View>(tile: AnyView, _ label: String,
                                    @ViewBuilder _ control: () -> Control) -> some View {
        HStack(spacing: Theme.panelPad) {
            tile
                .foregroundStyle(Theme.Thread.inkSecondary)
                .frame(width: Theme.Thread.settingsTile, height: Theme.Thread.settingsTile)
                .background(RoundedRectangle(cornerRadius: Theme.Thread.radiusWell).fill(Theme.Thread.fillHighlight))
            Text(label)
                .font(ThemeFont.label)
                .foregroundStyle(Theme.Thread.inkPrimary)
                .lineLimit(1)
            Spacer(minLength: Theme.panelPad)
            control()
        }
        .frame(height: Theme.Thread.settingsRow)
    }

}

/// A straight line across its frame, for the dashes between rows.
private struct Line: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.minX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        }
    }
}

/// Half a circle filled: the usual mark for light and dark.
private struct AppearanceGlyph: View {
    var body: some View {
        ZStack {
            Circle().strokeBorder(lineWidth: Theme.glyphLine)
            Circle().trim(from: 0.25, to: 0.75).fill()
        }
        .frame(width: Theme.Thread.settingsTileIcon, height: Theme.Thread.settingsTileIcon)
    }
}

/// A scatter of specks: the grain.
private struct GrainGlyph: View {
    private static let specks: [CGPoint] = [
        CGPoint(x: 0.2, y: 0.25), CGPoint(x: 0.6, y: 0.15), CGPoint(x: 0.85, y: 0.5),
        CGPoint(x: 0.4, y: 0.5), CGPoint(x: 0.15, y: 0.75), CGPoint(x: 0.55, y: 0.85),
        CGPoint(x: 0.85, y: 0.85),
    ]

    var body: some View {
        Canvas { context, size in
            for speck in Self.specks {
                let centre = CGPoint(x: speck.x * size.width, y: speck.y * size.height)
                let r = Theme.glyphLine
                context.fill(Path(ellipseIn: CGRect(x: centre.x - r, y: centre.y - r, width: r * 2, height: r * 2)),
                             with: .foreground)
            }
        }
        .frame(width: Theme.Thread.settingsTileIcon, height: Theme.Thread.settingsTileIcon)
    }
}

/// The pick shortcut as a field (Thread / Field): a click records a new one,
/// the field ringed in olive while it listens. It needs at least
/// one of ⌘, ⌥ or ⌃, so it never takes ordinary typing; Escape stops without
/// changing it.
private struct ShortcutField: View {
    @State private var isRecording = false
    @State private var monitor: Any?
    @State private var hovering = false
    @State private var display = shortcutDescription(
        keyCode: AppSettings.hotKeyCode,
        carbonModifiers: AppSettings.hotKeyModifiers
    )

    var body: some View {
        Button {
            isRecording ? stopRecording() : startRecording()
        } label: {
            Text(isRecording ? "Press keys" : display)
                .font(ThemeFont.label)
                .foregroundStyle(isRecording ? Theme.Thread.inkTertiary : Theme.Thread.inkPrimary)
                .frame(width: Theme.Thread.settingsControl, height: Theme.Thread.control)
                .threadField(lit: hovering && !isRecording, ring: isRecording ? Theme.Thread.fillAccent : nil)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .onDisappear { stopRecording() }
    }

    private func startRecording() {
        isRecording = true
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            handle(event)
            return nil // swallow the keystroke while recording
        }
    }

    private func stopRecording() {
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
        isRecording = false
    }

    private func handle(_ event: NSEvent) {
        if event.keyCode == UInt16(kVK_Escape) {
            stopRecording()
            return
        }
        let mods = carbonFlags(from: event.modifierFlags)
        let required = UInt32(cmdKey) | UInt32(optionKey) | UInt32(controlKey)
        guard mods & required != 0 else {
            NSSound.beep()
            return
        }
        AppSettings.hotKeyCode = UInt32(event.keyCode)
        AppSettings.hotKeyModifiers = mods
        display = shortcutDescription(keyCode: UInt32(event.keyCode), carbonModifiers: mods)
        stopRecording()
        NotificationCenter.default.post(name: AppSettings.shortcutChanged, object: nil)
    }
}
