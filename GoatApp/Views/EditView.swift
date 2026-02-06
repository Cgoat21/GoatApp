import SwiftUI

struct EditView: View {
    @EnvironmentObject var router: Router
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var settings: SettingsStore


    var body: some View {
        ZStack {
            AppBackground().allowsHitTesting(false)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 22) {
                    header

                    glassCard(title: "Feed") {
                        toggleRow(icon: "hand.tap", title: "Haptics", isOn: $settings.hapticsEnabled)
                            .onChange(of: settings.hapticsEnabled) { _, enabled in
                                appState.hapticsEnabled = enabled
                                appState.persistToDisk()
                                if enabled { Haptics.success() }
                            }
                        divider
                        toggleRow(icon: "heart.circle", title: "Auto-like on double tap", isOn: $settings.autoLikeOnDoubleTap)
                            .onChange(of: settings.autoLikeOnDoubleTap) { _, v in
                                if settings.hapticsEnabled { Haptics.light() }
                            }
                        divider
                        pickerRow(icon: "textformat.size", title: "Text size", selection: $settings.textSize)
                            .onChange(of: settings.textSize) { _, newSize in
                                appState.textSizeScale = newSize.scale
                                appState.persistToDisk()
                                if settings.hapticsEnabled { Haptics.light() }
                            }
                        divider
                        toggleRow(icon: "text.bubble", title: "Text outline", isOn: $settings.textOutlineEnabled)
                            .onChange(of: settings.textOutlineEnabled) { _, _ in
                                if settings.hapticsEnabled { Haptics.light() }
                            }
                    }

                    glassCard(title: "Sharing") {
                        watermarkToggleRow
                    }

                    Spacer(minLength: 36)
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 36)
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            settings.syncFromAppState(appState)
        }
    }

    // MARK: - UI Pieces

    private var header: some View {
        HStack {
            Button(action: {
                router.pop()
            }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Theme.buttonTextDark)
                    .frame(width: 44, height: 44)
                    .background(
                        Circle()
                            .fill(Color.white)
                    )
                    .shadow(color: Color.black.opacity(0.06), radius: 6, x: 0, y: 2)
            }
            .buttonStyle(.plain)
            
            Spacer()
        }
        .padding(.top, 8)
        .overlay(alignment: .leading) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Edit")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundColor(.white)
                Text("Fine-tune your experience")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(.white.opacity(0.88))
            }
            .padding(.leading, 60)
        }
    }

    private var watermarkToggleRow: some View {
        HStack(spacing: 14) {
            iconBubble("signature")
            HStack(spacing: 6) {
                Text("Show watermark (app name) on share")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(Theme.buttonTextDark)
                if !appState.isPremium {
                    Image(systemName: "crown.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color(red: 1.0, green: 0.84, blue: 0.0))
                }
            }
            Spacer()
            if appState.isPremium {
                Toggle("", isOn: $settings.showWatermarkOnShare)
                    .labelsHidden()
                    .tint(Theme.darkGreenIcon)
                    .onChange(of: settings.showWatermarkOnShare) { _, _ in
                        if settings.hapticsEnabled { Haptics.light() }
                    }
            } else {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(Theme.darkGreenIcon)
            }
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
        .onTapGesture {
            if appState.isPremium {
                settings.showWatermarkOnShare.toggle()
                if settings.hapticsEnabled { Haptics.light() }
            } else {
                router.showPremiumSheet = true
            }
        }
    }

    private var divider: some View {
        Rectangle()
            .fill(Color.black.opacity(0.08))
            .frame(height: 1)
            .padding(.leading, 56)
    }

    private func glassCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(Theme.buttonTextDark)
                .padding(.bottom, 8)

            content()
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.white)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.black.opacity(0.06), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 4)
    }

    private func iconBubble(_ systemName: String) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Theme.darkGreenIcon.opacity(0.12))
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Theme.darkGreenIcon.opacity(0.25), lineWidth: 1)
            Image(systemName: systemName)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Theme.darkGreenIcon)
        }
        .frame(width: 44, height: 44)
    }

    private func toggleRow(icon: String, title: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: 14) {
            iconBubble(icon)
            Text(title)
                .font(.system(size: 17, weight: .medium))
                .foregroundColor(Theme.buttonTextDark)
            Spacer()
            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(Theme.darkGreenIcon)
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
        .onTapGesture {
            isOn.wrappedValue.toggle()
            if settings.hapticsEnabled { Haptics.light() }
        }
    }

    private func buttonRow(icon: String, title: String, tint: Color = .blue, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                iconBubble(icon)
                Text(title)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(tint == .red ? tint : Theme.darkGreenBody)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Theme.darkGreenBody.opacity(0.5))
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func pickerRow(icon: String, title: String, selection: Binding<SettingsStore.TextSize>) -> some View {
        HStack(spacing: 14) {
            iconBubble(icon)
            Text(title)
                .font(.system(size: 17, weight: .medium))
                .foregroundColor(Theme.buttonTextDark)
            Spacer()

            Menu {
                ForEach(SettingsStore.TextSize.allCases) { size in
                    Button(size.displayName) {
                        selection.wrappedValue = size
                        if settings.hapticsEnabled { Haptics.light() }
                    }
                }
            } label: {
                HStack(spacing: 6) {
                    Text(selection.wrappedValue.displayName)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Theme.darkGreenIcon)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Theme.darkGreenIcon)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(Theme.darkGreenIcon.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Theme.darkGreenIcon.opacity(0.25), lineWidth: 1)
                )
            }
        }
        .padding(.vertical, 4)
    }

}
