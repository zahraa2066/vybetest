import SwiftUI
import CryptoKit

struct AdminGateView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var password = ""
    @State private var unlocked = false
    @State private var failed = false
    // SHA-256 of the demo password. This only hides the screen; it is not real security.
    private let passwordHash = "bf2bbd6404ae943a09c78f93774538a6c230ac8d4327c1f1fadb976b73f99eab"

    var body: some View {
        NavigationStack {
            Group {
                if unlocked {
                    AdminRequestsView()
                } else {
                    Form {
                        SecureField("Admin password", text: $password).onSubmit(unlock)
                        Button("Unlock", action: unlock).disabled(password.isEmpty)
                        if failed { Text("Incorrect password.").foregroundStyle(.red) }
                    }
                    .navigationTitle("Admin Access")
                }
            }
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } } }
        }
    }

    private func unlock() {
        let hash = SHA256.hash(data: Data(password.utf8)).map { String(format: "%02x", $0) }.joined()
        unlocked = hash == passwordHash
        failed = !unlocked
        password = ""
    }
}

struct AdminRequestsView: View {
    @EnvironmentObject private var store: AccountStore
    @State private var requests: [RoleRequest] = []
    @State private var errorText: String?

    var body: some View {
        List {
            if let errorText { Text(errorText).foregroundStyle(.red) }
            section("Coach (trainer) requests", role: .coach)
            section("Advisor requests", role: .advisor)
        }
        .navigationTitle("Pending Requests")
        .task { await load() }
        .refreshable { await load() }
    }

    private func section(_ title: String, role: AccountRole) -> some View {
        let pending = requests.filter { $0.role == role && $0.status == .pending }
            .sorted { $0.requestedAt < $1.requestedAt }
        return Section(title) {
            if pending.isEmpty { Text("No pending requests").foregroundStyle(.secondary) }
            ForEach(pending) { item in
                VStack(alignment: .leading, spacing: 6) {
                    Text(item.name).font(.headline)
                    Text(item.email).font(.subheadline).foregroundStyle(.secondary)
                    Text(item.requestedAt, format: .dateTime.day().month().hour().minute()).font(.caption)
                    HStack {
                        Button("Approve") { decide(item, .approved) }.buttonStyle(.borderedProminent)
                        Button("Decline", role: .destructive) { decide(item, .declined) }.buttonStyle(.bordered)
                    }
                }
            }
        }
    }

    private func load() async {
        do {
            requests = try await store.roleRequests.all()
            errorText = nil
        } catch { errorText = "Couldn't load requests: \(error.localizedDescription)" }
    }

    private func decide(_ item: RoleRequest, _ status: RequestStatus) {
        var updated = item
        updated.status = status
        Task {
            do {
                try await store.roleRequests.save(updated)
                await load()
            } catch { errorText = "Couldn't save: \(error.localizedDescription)" }
        }
    }
}
