//
//  RemindersView.swift
//  GoatApp
//
//  Daily reminder settings
//

import SwiftUI

struct RemindersView: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var settings: SettingsStore

    var body: some View {
        ZStack {
            AppBackground().allowsHitTesting(false)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
                    header

                    glassCard(title: "Reminders") {
                        toggleRow(icon: "bell", title: "Daily fact reminder", isOn: $settings.dailyReminderEnabled)
                            .onChange(of: settings.dailyReminderEnabled) { _, enabled in
                                Task {
                                    if enabled {
                                        let granted = await NotificationManager.shared.requestAuthorization()
                                        print("Notifications granted =", granted)
                                        if granted {
                                            await NotificationManager.shared.scheduleDailyReminder(hour: settings.reminderHour,
                                                                                                   minute: settings.reminderMinute)
                                            if settings.hapticsEnabled { Haptics.success() }
                                        } else {
                                            // revert if not granted
                                            settings.dailyReminderEnabled = false
                                        }
                                    } else {
                                        NotificationManager.shared.cancelDailyReminder()
                                        if settings.hapticsEnabled { Haptics.light() }
                                    }
                                }
                            }

                        if settings.dailyReminderEnabled {
                            divider
                            timePickerRow
                                .onChange(of: settings.reminderHour) { _, _ in rescheduleReminderIfNeeded() }
                                .onChange(of: settings.reminderMinute) { _, _ in rescheduleReminderIfNeeded() }
                        }
                    }

                    Spacer(minLength: 30)
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 30)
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
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(Theme.darkGreenIcon)
                    .frame(width: 44, height: 44)
                    .background(
                        Circle()
                            .fill(Theme.whiteButtonBackground)
                    )
            }
            .buttonStyle(.plain)
            
            Spacer()
        }
        .padding(.top, 8)
        .overlay(alignment: .leading) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Reminders")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(Theme.darkGreenHeading)
                Text("Set up daily fact notifications")
                    .font(.system(size: 17, weight: .regular))
                    .foregroundColor(Theme.darkGreenBody)
            }
            .padding(.leading, 60)
        }
    }

    private var divider: some View {
        Rectangle()
            .fill(Color.black.opacity(0.08))
            .frame(height: 1)
            .padding(.leading, 52)
    }

    private func glassCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(Theme.buttonTextDark)
                .padding(.bottom, 2)

            content()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(Theme.whiteButtonBackground)
        )
    }

    private func iconBubble(_ systemName: String) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Theme.darkGreenIcon.opacity(0.15))
            Image(systemName: systemName)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(Theme.darkGreenIcon)
        }
        .frame(width: 40, height: 40)
    }

    private func toggleRow(icon: String, title: String, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            HStack(spacing: 12) {
                iconBubble(icon)
                Text(title)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(Theme.buttonTextDark)
            }
        }
        .tint(Color.mint)
    }

    private var timePickerRow: some View {
        HStack(spacing: 12) {
            iconBubble("clock")
            Text("Time")
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(Theme.buttonTextDark)
            Spacer()

            Text(String(format: "%02d:%02d", settings.reminderHour, settings.reminderMinute))
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Theme.buttonTextDark)
                .frame(minWidth: 60, alignment: .center)
                .contentShape(Rectangle())

            HStack(spacing: 8) {
                Button {
                    decrementTime()
                } label: {
                    Image(systemName: "minus")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Theme.buttonTextDark)
                        .frame(width: 44, height: 40)
                        .background(Color.gray.opacity(0.12), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)

                Button {
                    incrementTime()
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Theme.buttonTextDark)
                        .frame(width: 44, height: 40)
                        .background(Color.gray.opacity(0.12), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func incrementTime() {
        var h = settings.reminderHour
        var m = settings.reminderMinute + 15
        if m >= 60 { m = 0; h = (h + 1) % 24 }
        settings.reminderHour = h
        settings.reminderMinute = m
        if settings.hapticsEnabled { Haptics.light() }
    }

    private func decrementTime() {
        var h = settings.reminderHour
        var m = settings.reminderMinute - 15
        if m < 0 { m = 45; h = (h - 1 + 24) % 24 }
        settings.reminderHour = h
        settings.reminderMinute = m
        if settings.hapticsEnabled { Haptics.light() }
    }

    private func rescheduleReminderIfNeeded() {
        guard settings.dailyReminderEnabled else { return }
        Task {
            await NotificationManager.shared.scheduleDailyReminder(hour: settings.reminderHour, minute: settings.reminderMinute)
            print("Rescheduled reminder time")
        }
    }
}

#Preview {
    NavigationStack {
        RemindersView()
            .environmentObject(Router())
            .environmentObject(AppState())
            .environmentObject(SettingsStore())
    }
}
