import SwiftUI

/// What the app has been, as Twine's card: over the Settings page, each build
/// with its title in the display face and its changes under their headings,
/// in the Thread Design System's colours, 16 round, as Twine's dialogs are.
struct VersionHistoryCard: View {
    let dismiss: () -> Void

    var body: some View {
        ZStack {
            Theme.Thread.dialogScrim
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture(perform: dismiss)

            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    HStack(alignment: .firstTextBaseline, spacing: Theme.labelGap) {
                        Text("Version History")
                            .font(ThemeFont.labelStrong)
                            .foregroundStyle(Theme.Thread.inkPrimary)
                        Text(VersionHistory.release)
                            .font(ThemeFont.caption)
                            .foregroundStyle(Theme.Thread.inkTertiary)
                    }
                    Spacer(minLength: 0)
                    IconButton(icon: .close, action: dismiss)
                        .keyboardShortcut(.cancelAction)
                }
                .padding(.leading, Theme.historyPad)
                .padding(.trailing, (Theme.historyHeader - Theme.Thread.iconButton) / 2)
                .frame(height: Theme.historyHeader)
                .overlay(alignment: .bottom) { Rectangle().fill(Theme.Thread.borderHairline).frame(height: Theme.Thread.hairline) }

                ScrollView {
                    VStack(alignment: .leading, spacing: Theme.readingBlockGap) {
                        ForEach(Array(VersionHistory.builds.enumerated()), id: \.element.id) { index, build in
                            buildView(build, number: VersionHistory.builds.count - index)
                        }
                    }
                    .padding(Theme.historyPad)
                }
            }
            .frame(maxWidth: Theme.historyWidth)
            .threadCard(corner: Theme.Thread.radiusDialog)
            .padding(Theme.settingsMargin)
        }
    }

    private func buildView(_ build: VersionHistory.Build, number: Int) -> some View {
        VStack(alignment: .leading, spacing: Theme.readingTitleGap) {
            HStack(alignment: .firstTextBaseline, spacing: Theme.labelGap) {
                Text(build.title)
                    .font(ThemeFont.display(Theme.buildTitle))
                    .foregroundStyle(Theme.Thread.inkPrimary)
                Spacer(minLength: 0)
                Text("Build \(number) · \(build.date)")
                    .font(ThemeFont.caption)
                    .foregroundStyle(Theme.Thread.inkTertiary)
            }
            VStack(alignment: .leading, spacing: Theme.readingSectionGap) {
                ForEach(build.sections, id: \.heading) { section in
                    VStack(alignment: .leading, spacing: Theme.readingItemGap) {
                        Text(section.heading)
                            .font(ThemeFont.labelStrong)
                            .foregroundStyle(Theme.Thread.inkPrimary)
                        ForEach(section.items, id: \.self) { change in
                            HStack(alignment: .firstTextBaseline, spacing: Theme.labelGap) {
                                Circle().fill(Theme.Thread.inkTertiary).frame(width: Theme.bullet, height: Theme.bullet)
                                    .alignmentGuide(.firstTextBaseline) { $0[.bottom] + Theme.bullet }
                                Text(change)
                                    .font(ThemeFont.label)
                                    .lineSpacing(Theme.readingLineSpacing)
                                    .foregroundStyle(Theme.Thread.inkSecondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                }
            }
        }
    }
}
