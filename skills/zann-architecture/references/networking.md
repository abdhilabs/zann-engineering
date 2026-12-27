# Networking: Moya-style API abstraction + app-owned NetworkService

House pattern for the network boundary in Swift/iOS projects: describe endpoints as a Moya-style
`APITarget` abstraction, send them through one app-owned `NetworkService` instance built on
`URLSession`, with **no dependency on Moya or Alamofire**. The abstraction and the service are
ours; Foundation's `URLSession` + `Codable` do the transport and decoding.

Use this reference for the Data layer of any Swift/iOS project that follows the house standard.
Keep layer boundaries, persistence/network/sync rules, retries, and decision records from
`mvvm-clean-architecture.md`; this file owns the concrete networking shape.

## Placement

Networking is its own module/package, separate from `Data` and `Domain`; a single-target app can
keep the same split as `Networking/` and `Data/` folders inside the app target.

```text
Modules/
  Networking/
    Sources/Networking/
      Transport/
        APITarget.swift      endpoint abstraction + HTTPMethod + HTTPTask
        NetworkService.swift transport, request building, response decoding
        NetworkError.swift   error taxonomy
        APIConfiguration.swift base URL / environment / default headers / timeout
      Realtime/              WebSocket/socket connection + codec (see sockets-websockets.md)
    Tests/NetworkingTests/
  Data/
    APIs/
      <Feature>API.swift     endpoint definitions conforming to APITarget
    DataSources/Remote/      protocol + Impl per remote source; takes NetworkServicing
    DataSources/Local/
    Models/Requests|Responses/
    Repositories/            combines remote/local; maps to Domain
Domain/
  Contracts/                 repository contracts (never imports Data or Networking)
```

Ownership split:

- `Networking` owns transport only: `APITarget`, HTTP method/task, `NetworkServicing`/
  `NetworkService`, `NetworkError`, `APIConfiguration`, decoder factory, and transport
  interceptors. It imports only Foundation/platform frameworks — never Domain, Data, or UI.
- `Data` depends on `Networking` and owns feature endpoint definitions (`APIs/`), DTO/request/
  response models, remote/local data sources, repositories, and mappers to Domain.
- Features/ViewModels call use cases or repository contracts; they never import `Networking` or
  call `NetworkService` directly.
- The composition root creates the single app-wide `NetworkService` instance (configured with
  `APIConfiguration` and a token provider) and injects `NetworkServicing` into remote data
  sources.

One app-wide `NetworkService` instance is the house preference. Treat it as a composition-root
singleton: construct it once with immutable configuration, inject it by protocol, and do not add
new static `.shared` access from features or data sources. A legacy `.shared` instance is
acceptable only if it is configured with immutable configuration at startup before any request.

## API abstraction (Moya-style, no Moya)

Define a small endpoint protocol and value types in the app instead of importing a library:

```swift
enum HTTPMethod: String, Sendable {
  case get = "GET", post = "POST", put = "PUT", patch = "PATCH", delete = "DELETE"
}

enum HTTPTask: Sendable {
  case plain
  case query([String: String])
  case body(Data, contentType: String)
}

protocol APITarget: Sendable {
  var path: String { get }
  var method: HTTPMethod { get }
  var headers: [String: String]? { get }
  var task: HTTPTask { get }
}

extension APITarget {
  var headers: [String: String]? { nil }
  var task: HTTPTask { .plain }
}

struct APIConfiguration: Sendable {
  let baseURL: URL
  var defaultHeaders: [String: String] = [:]
  var timeoutInterval: TimeInterval = 30
}

// House helper factories (adapt names/decoding strategies to the project):
extension URLSession {
  static let apiDefault: URLSession = {
    let configuration = URLSessionConfiguration.ephemeral
    configuration.timeoutIntervalForRequest = 30
    configuration.waitsForConnectivity = true
    return URLSession(configuration: configuration)
  }()
}

extension JSONDecoder {
  static func apiDefault() -> JSONDecoder {
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    return decoder
  }
}
```

Group endpoints in an enum per feature or backend area (Moya's `TargetType` idea, implemented
with native Swift). Endpoints describe path/method/task only; base URL and defaults come from the
injected configuration:

```swift
enum ItemAPI: APITarget {
  case list(page: Int)
  case detail(id: String)
  case update(id: String, body: Data)

  var path: String {
    switch self {
    case .list: "/items"
    case let .detail(id), let .update(id, _): "/items/\(id)"
    }
  }
  var method: HTTPMethod {
    switch self {
    case .list, .detail: .get
    case .update: .put
    }
  }
  var task: HTTPTask {
    switch self {
    case let .list(page): .query(["page": "\(page)"])
    case .detail: .plain
    case let .update(_, body): .body(body, contentType: "application/json")
    }
  }
}
```

Rules:

- `APITarget` values are `Sendable` value types; no mutable state, no token storage, no UI types.
- Query values are strings; JSON bodies are `Data` encoded in the API definition (or a small
  request-encoding helper) so the target stays a value type.
- Base URL, default headers, and timeouts come from the `APIConfiguration` injected into
  `NetworkService` — never read a global `APIConfiguration.current` from endpoint definitions, so
  tests can use a fixed base URL and staging/production selection stays in the composition root.
- Add a headers/auth hook (token provider, logging) in `NetworkService`, not in each API case.
  Auth tokens come from a provider closure/credential store at request time; never embed secrets
  in the binary or print headers.
- Do not recreate every Moya feature. Only add what the app needs: multipart upload, download
  handling, or a plugin protocol when a real endpoint needs it.

## NetworkService (app-wide single instance)

`NetworkService` owns request building, transport, status validation, and decoding. It is
stateless apart from immutable configuration (session, configuration, decoder factory, token
provider), so one composition-root-owned instance is safe to share:

```swift
protocol NetworkServicing: Sendable {
  func send(_ target: APITarget) async throws
  func send<Response: Decodable & Sendable>(
    _ target: APITarget,
    as type: Response.Type
  ) async throws -> Response
}

final class NetworkService: NetworkServicing, Sendable {
  private let configuration: APIConfiguration
  private let session: URLSession
  private let makeDecoder: @Sendable () -> JSONDecoder
  private let tokenProvider: (@Sendable () async -> String?)?

  init(
    configuration: APIConfiguration,
    session: URLSession = .apiDefault,
    makeDecoder: @escaping @Sendable () -> JSONDecoder = { JSONDecoder.apiDefault() },
    tokenProvider: (@Sendable () async -> String?)? = nil,
  ) {
    self.configuration = configuration
    self.session = session
    self.makeDecoder = makeDecoder
    self.tokenProvider = tokenProvider
  }

  func send(_ target: APITarget) async throws {
    _ = try await perform(target)
  }

  func send<Response: Decodable & Sendable>(
    _ target: APITarget,
    as type: Response.Type,
  ) async throws -> Response {
    let data = try await perform(target)
    guard !data.isEmpty else { throw NetworkError.emptyResponse }
    do {
      return try makeDecoder().decode(Response.self, from: data)
    } catch {
      throw NetworkError.decoding(error)
    }
  }

  private func perform(_ target: APITarget) async throws -> Data {
    let request = try await makeRequest(for: target)
    do {
      let (data, response) = try await session.data(for: request)
      guard let http = response as? HTTPURLResponse else {
        throw NetworkError.invalidResponse
      }
      if http.statusCode == 204 || http.statusCode == 205 { return Data() }
      guard (200...299).contains(http.statusCode) else {
        throw NetworkError.httpStatus(http.statusCode, body: data)
      }
      return data
    } catch is CancellationError {
      throw CancellationError()
    } catch let error as NetworkError {
      throw error
    } catch let error as URLError where error.code == .cancelled {
      throw CancellationError()
    } catch {
      throw NetworkError.transport(error)
    }
  }

  private func makeRequest(for target: APITarget) async throws -> URLRequest {
    var components = URLComponents(
      url: configuration.baseURL.appendingPathComponent(target.path),
      resolvingAgainstBaseURL: false,
    )
    if case let .query(items) = target.task {
      components?.queryItems = items.map { URLQueryItem(name: $0.key, value: $0.value) }
    }
    guard let url = components?.url else { throw NetworkError.invalidURL }

    var request = URLRequest(url: url)
    request.httpMethod = target.method.rawValue
    request.timeoutInterval = configuration.timeoutInterval
    var headers = configuration.defaultHeaders
    target.headers?.forEach { headers[$0.key] = $0.value }
    headers["Accept"] = headers["Accept"] ?? "application/json"
    if let token = await tokenProvider?() {
      headers["Authorization"] = "Bearer \(token)"
    }
    if case let .body(body, contentType) = target.task {
      request.httpBody = body
      headers["Content-Type"] = contentType
    }
    request.allHTTPHeaderFields = headers
    return request
  }
}
```

Notes:

- `NetworkService` is checked `Sendable`: every stored property is immutable and Sendable. Do not
  mark it `@unchecked Sendable`; if mutable shared state is added (token cache, retry counters),
  move that state into an `actor` or synchronized store instead.
- Create the decoder per decode call through `makeDecoder` (or a `@Sendable` factory); do not
  share one `JSONDecoder` instance across concurrent requests.
- `send(_:)` handles empty/no-content responses (204/205/plain sends) without decoding;
  `send(_:as:)` throws `.emptyResponse` when a body was expected but absent.
- `URLSession` configuration belongs in one extension/factory (`timeoutIntervalForRequest`,
  `waitsForConnectivity`, cache policy) chosen by environment; do not scatter session creation.
- Construct the instance in the composition root with the app's `APIConfiguration` and token
  provider; inject the `NetworkServicing` protocol into data sources. There is no
  `NetworkService.shared` in the new pattern.

### Error taxonomy

```swift
enum NetworkError: Error, Sendable {
  case invalidURL
  case invalidResponse
  case transport(Error)          // URLError, connection lost, offline
  case httpStatus(Int, body: Data)
  case decoding(Error)           // JSON/decoder failure
  case emptyResponse             // body expected, empty 2xx response
}
```

- Cancellation is not a `NetworkError`: `send` rethrows `CancellationError` (including
  `URLError.cancelled`), so repositories and features ignore/return it rather than showing an
  error state. Never swallow `CancellationError` in a broad catch.
- Repositories translate `NetworkError` into domain errors; features never pattern-match raw
  HTTP status or decoder types.
- Retries belong above the transport boundary and only for idempotent operations: bounded
  attempts, stable operation ids where the server supports idempotency; never retry non-idempotent
  writes blindly. Log with `os.Logger` and redact tokens/response bodies.

## Dependency injection and testing

- The composition root constructs the single `NetworkService` with `APIConfiguration`, session,
  decoder factory, and token provider, then injects it as `NetworkServicing` into remote data
  sources. Features and use cases never call the transport directly.
- A unit test for a data source/repository uses a `NetworkServicing` fake. A contract test for
  `APITarget` + `NetworkService` creates an instance with a fixed test `APIConfiguration` and a
  custom `URLProtocol` on an ephemeral `URLSession` to assert URL/query/method/headers/body and
  decode response fixtures; never hit the network from unit tests.
- Test 2xx decoding, 204/205 empty responses, `emptyResponse`, status errors, malformed JSON,
  timeout, and cancellation; verify token headers attach without logging values. Keep endpoint
  cases as small contract tests.

## Boundaries and rules

- Keep `NetworkService` stateless beyond immutable config; no caching or persistence in it.
- No direct `NetworkService` calls from Views/ViewModels/use cases; go through Data sources and
  repository contracts. No static `.shared` access in new code; the single instance lives in the
  composition root.
- No Moya/Alamofire imports; do not add them later without a recorded decision and a migration
  plan. If the project already depends on one, follow the project's existing stack instead of
  introducing a second transport layer.
- Decode `Decodable` response types in Data; map to domain entities in `Data/Mappers`; never
  return response/DTO models past the Data boundary.
- Respect `CancellationError` and task cancellation from Swift Concurrency; do not launch
  detached tasks that outlive the calling flow.
- Version/API changes are additive at the endpoint layer; a removed or renamed backend field
  belongs in the response model and mapper, with tests.
