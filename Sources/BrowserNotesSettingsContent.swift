import SwiftUI

struct BrowserNotesSettingsContent: View {
    let delegate: AppDelegate

    var body: some View {
        Section("Behaviour") {
            Toggle("Enable Browser Notes", isOn: Binding(
                get: { delegate.engine.isEnabled },
                set: { delegate.engine.isEnabled = $0 }
            ))
        }

        Section("Shortcuts") {
            JorvikShortcutRecorder(
                label: "Add Note",
                keyCode: Binding(
                    get: { delegate.addNoteKeyCode },
                    set: { delegate.addNoteKeyCode = $0 }
                ),
                modifiers: Binding(
                    get: { delegate.addNoteModifiers },
                    set: { delegate.addNoteModifiers = $0 }
                ),
                displayString: { delegate.addNoteShortcutDisplayString() },
                onChanged: nil,
                onClear: {
                    // Both halves. The property setters persist and re-publish.
                    delegate.addNoteKeyCode = 0
                    delegate.addNoteModifiers = []
                },
                eventTapToDisable: nil
            )

            JorvikShortcutRecorder(
                label: "Notes Browser",
                keyCode: Binding(
                    get: { delegate.notesBrowserKeyCode },
                    set: { delegate.notesBrowserKeyCode = $0 }
                ),
                modifiers: Binding(
                    get: { delegate.notesBrowserModifiers },
                    set: { delegate.notesBrowserModifiers = $0 }
                ),
                displayString: { delegate.notesBrowserShortcutDisplayString() },
                onChanged: nil,
                onClear: {
                    // Both halves. The property setters persist and re-publish.
                    delegate.notesBrowserKeyCode = 0
                    delegate.notesBrowserModifiers = []
                },
                eventTapToDisable: nil
            )
        }

        AccessibilityPermissionSettings(
            appName: "BrowserNotes",
            purpose: "listens for hotkeys and reads and drives your browser to attach the notes, so it needs the full grant."
        )

        MenuBarVisibilitySettings()

        MenuBarPillSettings {
            delegate.refreshPill()
        }
    }
}
