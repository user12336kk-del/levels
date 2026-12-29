import Foundation

struct GistResponse: Decodable {
    struct Owner: Decodable { let login: String }
    let id: String
    let owner: Owner
}

final class SyncService {
    static let shared = SyncService()
    private var pending: DispatchWorkItem?
    private var busy = false

    func schedule(store: Store) {
        pending?.cancel()
        let work = DispatchWorkItem { [weak self, weak store] in
            guard let store = store else { return }
            self?.push(store: store)
        }
        pending = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5, execute: work)
    }

    func push(store: Store) {
        let token = store.doc.sync.token.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !token.isEmpty else {
            DispatchQueue.main.async { store.syncNote = "مفيش توكن، المزامنة مقفولة" }
            return
        }
        guard !busy else { return }
        busy = true
        DispatchQueue.main.async { store.syncBusy = true }

        let payload = Scoring.payload(store.doc, today: store.today)
        guard let body = try? JSONEncoder().encode(payload) else { busy = false; return }
        let bodyString = String(data: body, encoding: .utf8) ?? "{}"

        send(token: token, gistId: store.doc.sync.gistId, body: bodyString) { [weak self, weak store] outcome in
            guard let self = self, let store = store else { return }
            self.busy = false
            switch outcome {
            case .failure(let err):
                DispatchQueue.main.async {
                    store.syncBusy = false
                    store.doc.sync.lastError = err.localizedDescription
                    store.syncNote = "خطأ في المزامنة: \(err.localizedDescription)"
                    store.save()
                }
            case .success(let gist):
                DispatchQueue.main.async {
                    store.doc.sync.gistId = gist.id
                    store.doc.sync.rawUrl = "https://gist.githubusercontent.com/\(gist.owner.login)/\(gist.id)/raw/levels.json"
                    store.doc.sync.lastSync = Dates.hhmm(Date())
                    store.doc.sync.lastError = ""
                    store.syncBusy = false
                    store.syncNote = "آخر مزامنة: \(Dates.hhmm(Date()))"
                    store.save()
                }
            case .notFound:
                DispatchQueue.main.async {
                    store.doc.sync.gistId = ""
                    store.save()
                }
                self.push(store: store)
            }
        }
    }

    private enum Outcome {
        case success(GistResponse)
        case failure(Error)
        case notFound
    }

    private func send(token: String, gistId: String, body: String, done: @escaping (Outcome) -> Void) {
        let isNew = gistId.isEmpty
        let urlString = isNew ? "https://api.github.com/gists" : "https://api.github.com/gists/\(gistId)"
        guard let url = URL(string: urlString) else { return }
        var req = URLRequest(url: url)
        req.httpMethod = isNew ? "POST" : "PATCH"
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        req.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.timeoutInterval = 20

        let content = body
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
        let json: String
        if isNew {
            json = "{\"description\":\"Levels widget data\",\"public\":false,\"files\":{\"levels.json\":{\"content\":\"\(content)\"}}}"
        } else {
            json = "{\"files\":{\"levels.json\":{\"content\":\"\(content)\"}}}"
        }
        req.httpBody = json.data(using: .utf8)

        URLSession.shared.dataTask(with: req) { data, resp, err in
            if let err = err { done(.failure(err)); return }
            guard let http = resp as? HTTPURLResponse else {
                done(.failure(NSError(domain: "levels", code: 0, userInfo: [NSLocalizedDescriptionKey: "no response"])))
                return
            }
            if http.statusCode == 404 && !isNew { done(.notFound); return }
            guard (200...299).contains(http.statusCode), let data = data else {
                let msg: String
                switch http.statusCode {
                case 401: msg = "التوكن مش مقبول (401)"
                case 403: msg = "GitHub رفض (403)، التوكن محتاج صلاحية gist"
                default: msg = "GitHub رد برقم \(http.statusCode)"
                }
                done(.failure(NSError(domain: "levels", code: http.statusCode, userInfo: [NSLocalizedDescriptionKey: msg])))
                return
            }
            if let g = try? JSONDecoder().decode(GistResponse.self, from: data) {
                done(.success(g))
            } else {
                done(.failure(NSError(domain: "levels", code: 0, userInfo: [NSLocalizedDescriptionKey: "رد غير مفهوم من GitHub"])))
            }
        }.resume()
    }
}
