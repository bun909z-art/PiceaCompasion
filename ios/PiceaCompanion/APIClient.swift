import Foundation

struct AccountSession: Codable {
    let token: String
    let displayName: String?
}

final class APIClient {
    var baseURL = "https://your-server.example"
    private var token: String?

    func signIn(username: String, password: String) async throws -> AccountSession {
        let body = try JSONSerialization.data(withJSONObject: ["username": username, "password": password])
        let (data, _) = try await request(path: "/auth/login", method: "POST", body: body)
        let session = try JSONDecoder().decode(AccountSession.self, from: data)
        token = session.token
        return session
    }

    func clearSession() { token = nil }

    func request(path: String, method: String = "GET", body: Data? = nil) async throws -> (Data, HTTPURLResponse) {
        guard let url = URL(string: baseURL + path) else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.httpBody = body
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if body != nil { request.setValue("application/json", forHTTPHeaderField: "Content-Type") }
        if let token { request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization") }
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw URLError(.badServerResponse) }
        guard (200..<300).contains(http.statusCode) else { throw APIError.http(http.statusCode) }
        return (data, http)
    }
}

enum APIError: LocalizedError {
    case http(Int)
    var errorDescription: String? {
        switch self { case .http(let code): return "Server trả về HTTP \(code)" }
    }
}
