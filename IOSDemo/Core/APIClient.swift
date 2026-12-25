//
//  APIClient.swift
//  对应第 11、12 篇：URLSession async/await、Codable、错误分类、统一请求头与重试
//

import Foundation

/// 示例模型：字段名与 JSON 一一对应，Identifiable 方便直接给 List 使用
struct TodoItem: Codable, Identifiable, Equatable {
    let id: Int
    let title: String
    let completed: Bool
}

/// 把网络层的错误归成几类，视图层只需要展示 errorDescription
enum APIError: LocalizedError, Equatable {
    case invalidResponse
    case httpStatus(Int)
    case decoding(String)
    case cancelled
    case transport(String)

    var errorDescription: String? {
        switch self {
        case .invalidResponse:   return "服务器返回了无法识别的响应"
        case .httpStatus(let c): return "服务器返回异常状态：\(c)"
        case .decoding:          return "数据格式无法解析"
        case .cancelled:         return "请求已取消"
        case .transport:         return "网络连接失败，请稍后重试"
        }
    }
}

/// 统一的请求出口：所有接口都经过这里加请求头、检查状态码、解码与错误归类
final class APIClient {
    private let session: URLSession
    private let baseURL: URL
    private let tokenProvider: () -> String?

    init(baseURL: URL = URL(string: "https://example.com")!,
         tokenProvider: @escaping () -> String? = { nil },
         configuration: URLSessionConfiguration = .default) {
        self.baseURL = baseURL
        self.tokenProvider = tokenProvider
        self.session = URLSession(configuration: configuration)
    }

    /// retry 用来控制幂等 GET 的有限次退避重试，避免无限循环
    func send<T: Decodable>(_ path: String,
                            method: String = "GET",
                            body: Data? = nil,
                            retry: Int = 0) async throws -> T {
        let url = baseURL.appendingPathComponent(path)
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.httpBody = body
        request.timeoutInterval = 15
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("ios-demo", forHTTPHeaderField: "X-Client")
        if let token = tokenProvider() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        do {
            // data(for:) 只在传输层失败时抛错，404 / 500 需要自己判断
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            guard (200..<300).contains(http.statusCode) else {
                // 只对幂等 GET 的 5xx 自动重试一次；POST 不能盲目重试
                if method == "GET", retry == 0, (500..<600).contains(http.statusCode) {
                    try await Task.sleep(nanoseconds: 200_000_000)
                    return try await send(path, method: method, body: body, retry: retry + 1)
                }
                throw APIError.httpStatus(http.statusCode)
            }
            do {
                return try JSONDecoder().decode(T.self, from: data)
            } catch {
                throw APIError.decoding(String(describing: error))
            }
        } catch is CancellationError {
            throw APIError.cancelled
        } catch let error as APIError {
            throw error
        } catch let error as URLError where error.code == .cancelled {
            throw APIError.cancelled
        } catch {
            throw APIError.transport(error.localizedDescription)
        }
    }
}

/// 对应第 12 篇：把并发的 Token 刷新请求合并成一次，避免旧 refreshToken 被反复作废
actor TokenRefresher {
    private let refresh: () async throws -> String
    private var inFlight: Task<String, Error>?

    init(refresh: @escaping () async throws -> String) {
        self.refresh = refresh
    }

    func validToken() async throws -> String {
        if let inFlight {
            return try await inFlight.value
        }
        let task = Task { try await refresh() }
        inFlight = task
        do {
            let token = try await task.value
            inFlight = nil
            return token
        } catch {
            inFlight = nil
            throw error
        }
    }
}

/// 对应第 12 篇：给单测或本地演示提供确定性响应，配在 URLSessionConfiguration 上避免全局污染
final class DemoMockProtocol: URLProtocol {
    enum Scenario: String {
        case success = "todos"
        case serverError = "failure"
        case invalidJSON = "badjson"
    }

    override class func canInit(with request: URLRequest) -> Bool {
        guard property(forKey: "handled", in: request) == nil else { return false }
        return request.url?.host == "example.com"
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {
        guard let mutable = request as? NSMutableURLRequest else { return }
        URLProtocol.setProperty(true, forKey: "handled", in: mutable)

        let path = request.url?.lastPathComponent ?? ""
        let scenario = Scenario(rawValue: path) ?? .success
        let status: Int
        let body: String

        switch scenario {
        case .success:
            status = 200
            body = "[{\"id\":1,\"title\":\"学习 URLSession\",\"completed\":true}," +
                   "{\"id\":2,\"title\":\"掌握 Codable\",\"completed\":false}," +
                   "{\"id\":3,\"title\":\"理解错误分类\",\"completed\":false}]"
        case .serverError:
            status = 500
            body = "{\"message\":\"server error\"}"
        case .invalidJSON:
            status = 200
            body = "not a json array"
        }

        let response = HTTPURLResponse(url: request.url!, statusCode: status,
                                       httpVersion: nil, headerFields: nil)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data(body.utf8))
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}
