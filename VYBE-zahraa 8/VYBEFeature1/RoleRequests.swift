import Foundation
#if canImport(FirebaseFirestore)
@preconcurrency import FirebaseFirestore
#endif

enum RequestStatus: String, Codable, Sendable { case pending = "Pending", approved = "Approved", declined = "Declined" }

struct RoleRequest: Identifiable, Codable, Sendable {
    var id: String // Lowercased email. Never contains a password.
    var name: String
    var email: String
    var role: AccountRole
    var status: RequestStatus = .pending
    var requestedAt = Date()
    static func id(for email: String) -> String { email.lowercased().replacingOccurrences(of: "/", with: "_") }
}

protocol RoleRequestRepository: Sendable {
    func all() async throws -> [RoleRequest]
    func request(id: String) async throws -> RoleRequest?
    func save(_ request: RoleRequest) async throws
    func delete(id: String) async throws
}

/// Device-only storage, used until the Firestore package is added.
actor LocalRoleRequestRepository: RoleRequestRepository {
    private let key = "vybe.demo.roleRequests"
    func all() throws -> [RoleRequest] {
        guard let data = UserDefaults.standard.data(forKey: key) else { return [] }
        return try JSONDecoder().decode([RoleRequest].self, from: data)
    }
    func request(id: String) throws -> RoleRequest? { try all().first { $0.id == id } }
    func save(_ request: RoleRequest) throws { try write(all().filter { $0.id != request.id } + [request]) }
    func delete(id: String) throws { try write(all().filter { $0.id != id }) }
    private func write(_ items: [RoleRequest]) throws {
        UserDefaults.standard.set(try JSONEncoder().encode(items), forKey: key)
    }
}

#if canImport(FirebaseFirestore)
/// Stores requests in the "roleRequests" collection. Requires FirebaseApp.configure().
struct FirestoreRoleRequestRepository: RoleRequestRepository {
    private var collection: CollectionReference { Firestore.firestore().collection("roleRequests") }
    func all() async throws -> [RoleRequest] {
        try await collection.getDocuments().documents.map { try $0.data(as: RoleRequest.self) }
    }
    func request(id: String) async throws -> RoleRequest? {
        let snapshot = try await collection.document(id).getDocument()
        return snapshot.exists ? try snapshot.data(as: RoleRequest.self) : nil
    }
    func save(_ request: RoleRequest) async throws {
        let data = try Firestore.Encoder().encode(request)
        try await collection.document(request.id).setData(data)
    }
    func delete(id: String) async throws { try await collection.document(id).delete() }
}
#endif

enum RoleRequestStorage {
    static func make() -> any RoleRequestRepository {
        #if canImport(FirebaseFirestore)
        FirestoreRoleRequestRepository()
        #else
        LocalRoleRequestRepository()
        #endif
    }
}
