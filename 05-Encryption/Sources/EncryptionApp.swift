import SwiftUI
import MealLabCore
import CryptoKit
import Security

enum Vault {
    static let file = URL.documentsDirectory.appending(path: "card.enc")
    static func query(_ id: String) -> [String:Any] {
        [kSecClass as String:kSecClassGenericPassword, kSecAttrService as String:"MealLab.Vault",
         kSecAttrAccount as String:id]
    }

    static func read() throws -> String {
        let packet = try JSONDecoder().decode(Packet.self, from: Data(contentsOf: file))
        var q = query(packet.id)
        q[kSecReturnData as String] = true
        var raw: CFTypeRef?
        guard SecItemCopyMatching(q as CFDictionary, &raw) == errSecSuccess,
              let data = raw as? Data else { throw CocoaError(.fileReadNoPermission) }
        let box = try AES.GCM.SealedBox(combined: packet.bytes)
        return String(decoding: try AES.GCM.open(box, using: SymmetricKey(data: data)), as: UTF8.self)
    }

    struct Packet: Codable {
        let id: String
        let bytes: Data
    }

    static func save(_ text: String) throws {
        var previous: String?
        if FileManager.default.fileExists(atPath: file.path) {
            _ = try read()
            previous = try JSONDecoder().decode(Packet.self, from: Data(contentsOf: file)).id
        }
        let id = UUID().uuidString
        let key = SymmetricKey(size: .bits256)
        let box = try AES.GCM.seal(Data(text.utf8), using: key)
        guard let bytes = box.combined else { throw CocoaError(.fileWriteUnknown) }
        let encoded = try JSONEncoder().encode(Packet(id: id, bytes: bytes))
        var q = query(id)
        q[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        q[kSecValueData as String] = key.withUnsafeBytes { Data($0) }
        guard SecItemAdd(q as CFDictionary, nil) == errSecSuccess else { throw CocoaError(.fileWriteNoPermission) }
        do { try encoded.write(to: file, options: [.atomic,.completeFileProtection]) }
        catch { SecItemDelete(query(id) as CFDictionary); throw error }
        if let previous { SecItemDelete(query(previous) as CFDictionary) }
    }
}

@main struct CardApp: App {
    @State private var text = ""
    @State private var status = ""
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                Form {
                    TextEditor(text: $text).frame(minHeight: 160)
                    Button("Encrypt and save") {
                        do { try Vault.save(text); text = ""; status = "Encrypted on this device." }
                        catch { status = "Unable to save. Check the existing card and device lock." }
                    }.disabled(text.isEmpty)
                    Button("Open saved card") {
                        do { text = try Vault.read(); status = "Opened" }
                        catch { status = "Missing card, unavailable key or damaged file." }
                    }
                    Button("Clear editor") { text = "" }
                    Text(status)
                }.navigationTitle("Private recipe")
            }
        }
    }
}
