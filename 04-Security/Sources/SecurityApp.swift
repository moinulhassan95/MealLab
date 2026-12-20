import SwiftUI
import MealLabCore
import LocalAuthentication
import Security

@main struct ProfileApp: App {
    var body: some Scene { WindowGroup { Profile() } }
}

struct Profile: View {
    @Environment(\.scenePhase) var phase
    @State private var session: LAContext?
    @State private var attempt: LAContext?
    @State private var notes = ""
    @State private var message = ""
    private let key: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: "MealLab.Profile", kSecAttrAccount as String: "family"]

    var body: some View {
        NavigationStack {
            Form {
                if let session, phase == .active {
                    Section("Preferences and restricted ingredients") {
                        TextEditor(text: $notes).frame(minHeight: 120)
                        Button("Save") { save(session) }
                        Button("Lock") { lock() }
                    }
                } else if attempt != nil {
                    Button("Cancel authentication") { lock() }
                } else {
                    Button("Unlock family profile") { Task { await unlock() } }
                }
                Text(message)
            }.navigationTitle("Family profile")
        }.onChange(of: phase) {
            if phase == .background || (phase == .inactive && session != nil) { lock() }
        }
    }

    private func lock() {
        attempt?.invalidate()
        session?.invalidate()
        attempt = nil
        session = nil
        notes = ""
        message = ""
    }

    private func unlock() async {
        guard attempt == nil else { return }
        let context = LAContext()
        attempt = context
        defer { if attempt === context { attempt = nil } }
        do {
            let ok = try await context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics,
                localizedReason: "Open your family cooking profile")
            guard ok, attempt === context, phase != .background else { return }
            var query = key
            query[kSecUseAuthenticationContext as String] = context
            query[kSecReturnData as String] = true
            var result: CFTypeRef?
            switch SecItemCopyMatching(query as CFDictionary, &result) {
            case errSecSuccess:
                guard let data = result as? Data else { return }
                notes = String(decoding: data, as: UTF8.self)
            case errSecItemNotFound: notes = ""
            default: message = "Unable to open this profile."; return
            }
            session = context
            message = ""
        } catch {
            if attempt === context { message = "Unlock cancelled or unavailable. Check biometric enrollment." }
        }
    }

    private func save(_ context: LAContext) {
        var query = key
        query[kSecUseAuthenticationContext as String] = context
        let changes = [kSecValueData as String: Data(notes.utf8)]
        var status = SecItemUpdate(query as CFDictionary, changes as CFDictionary)
        if status == errSecItemNotFound {
            guard let access = SecAccessControlCreateWithFlags(nil,
                kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly, .biometryCurrentSet, nil) else {
                message = "Cannot set up protection."; return
            }
            query[kSecAttrAccessControl as String] = access
            query[kSecValueData as String] = Data(notes.utf8)
            status = SecItemAdd(query as CFDictionary, nil)
        }
        message = status == errSecSuccess ? "Saved on this device." : "Save failed."
    }
}
