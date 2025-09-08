import Foundation
import Alamofire
import SwiftyJSON

/**
 * OTLUB iOS SDK
 * Easy integration with OTLUB API services for iOS applications
 */
public class OTLUBSDK {
    
    // MARK: - Properties
    private let session: Session
    private let baseURL: String
    private let apiKey: String?
    private let userDefaults = UserDefaults.standard
    
    // MARK: - Singleton
    public static let shared = OTLUBSDK()
    
    private init() {
        self.baseURL = "https://router.snapone.studio"
        self.apiKey = nil
        
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 30
        configuration.timeoutIntervalForResource = 60
        
        self.session = Session(configuration: configuration)
    }
    
    public init(baseURL: String, apiKey: String? = nil) {
        self.baseURL = baseURL
        self.apiKey = apiKey
        
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 30
        configuration.timeoutIntervalForResource = 60
        
        self.session = Session(configuration: configuration)
    }
    
    // MARK: - Authentication
    public func login(email: String, password: String, completion: @escaping (Result<LoginResponse, Error>) -> Void) {
        let parameters: [String: Any] = [
            "email": email,
            "password": password
        ]
        
        session.request("\(baseURL)/auth/login", method: .post, parameters: parameters)
            .validate()
            .responseData { response in
                switch response.result {
                case .success(let data):
                    do {
                        let loginResponse = try JSONDecoder().decode(LoginResponse.self, from: data)
                        self.saveToken(loginResponse.token)
                        completion(.success(loginResponse))
                    } catch {
                        completion(.failure(error))
                    }
                case .failure(let error):
                    completion(.failure(error))
                }
            }
    }
    
    public func register(_ request: RegisterRequest, completion: @escaping (Result<User, Error>) -> Void) {
        let parameters = try! JSONEncoder().encode(request)
        
        session.request("\(baseURL)/auth/register", method: .post, parameters: parameters, encoder: JSONParameterEncoder.default)
            .validate()
            .responseData { response in
                switch response.result {
                case .success(let data):
                    do {
                        let apiResponse = try JSONDecoder().decode(ApiResponse<User>.self, from: data)
                        completion(.success(apiResponse.data))
                    } catch {
                        completion(.failure(error))
                    }
                case .failure(let error):
                    completion(.failure(error))
                }
            }
    }
    
    public func logout(completion: @escaping (Result<Void, Error>) -> Void) {
        session.request("\(baseURL)/auth/logout", method: .post)
            .validate()
            .response { response in
                self.clearToken()
                completion(.success(()))
            }
    }
    
    // MARK: - User Management
    public func getCurrentUser(completion: @escaping (Result<User, Error>) -> Void) {
        session.request("\(baseURL)/user/me", method: .get, headers: getHeaders())
            .validate()
            .responseData { response in
                switch response.result {
                case .success(let data):
                    do {
                        let apiResponse = try JSONDecoder().decode(ApiResponse<User>.self, from: data)
                        completion(.success(apiResponse.data))
                    } catch {
                        completion(.failure(error))
                    }
                case .failure(let error):
                    completion(.failure(error))
                }
            }
    }
    
    public func updateUser(_ request: UpdateUserRequest, completion: @escaping (Result<User, Error>) -> Void) {
        let parameters = try! JSONEncoder().encode(request)
        
        session.request("\(baseURL)/user/me", method: .put, parameters: parameters, encoder: JSONParameterEncoder.default, headers: getHeaders())
            .validate()
            .responseData { response in
                switch response.result {
                case .success(let data):
                    do {
                        let apiResponse = try JSONDecoder().decode(ApiResponse<User>.self, from: data)
                        completion(.success(apiResponse.data))
                    } catch {
                        completion(.failure(error))
                    }
                case .failure(let error):
                    completion(.failure(error))
                }
            }
    }
    
    // MARK: - Products
    public func getProducts(parameters: [String: String] = [:], completion: @escaping (Result<[Product], Error>) -> Void) {
        session.request("\(baseURL)/products", method: .get, parameters: parameters, headers: getHeaders())
            .validate()
            .responseData { response in
                switch response.result {
                case .success(let data):
                    do {
                        let apiResponse = try JSONDecoder().decode(ApiResponse<[Product]>.self, from: data)
                        completion(.success(apiResponse.data))
                    } catch {
                        completion(.failure(error))
                    }
                case .failure(let error):
                    completion(.failure(error))
                }
            }
    }
    
    public func getProduct(id: String, completion: @escaping (Result<Product, Error>) -> Void) {
        session.request("\(baseURL)/products/\(id)", method: .get, headers: getHeaders())
            .validate()
            .responseData { response in
                switch response.result {
                case .success(let data):
                    do {
                        let apiResponse = try JSONDecoder().decode(ApiResponse<Product>.self, from: data)
                        completion(.success(apiResponse.data))
                    } catch {
                        completion(.failure(error))
                    }
                case .failure(let error):
                    completion(.failure(error))
                }
            }
    }
    
    public func createProduct(_ request: CreateProductRequest, completion: @escaping (Result<Product, Error>) -> Void) {
        let parameters = try! JSONEncoder().encode(request)
        
        session.request("\(baseURL)/products", method: .post, parameters: parameters, encoder: JSONParameterEncoder.default, headers: getHeaders())
            .validate()
            .responseData { response in
                switch response.result {
                case .success(let data):
                    do {
                        let apiResponse = try JSONDecoder().decode(ApiResponse<Product>.self, from: data)
                        completion(.success(apiResponse.data))
                    } catch {
                        completion(.failure(error))
                    }
                case .failure(let error):
                    completion(.failure(error))
                }
            }
    }
    
    // MARK: - Orders
    public func getOrders(parameters: [String: String] = [:], completion: @escaping (Result<[Order], Error>) -> Void) {
        session.request("\(baseURL)/orders", method: .get, parameters: parameters, headers: getHeaders())
            .validate()
            .responseData { response in
                switch response.result {
                case .success(let data):
                    do {
                        let apiResponse = try JSONDecoder().decode(ApiResponse<[Order]>.self, from: data)
                        completion(.success(apiResponse.data))
                    } catch {
                        completion(.failure(error))
                    }
                case .failure(let error):
                    completion(.failure(error))
                }
            }
    }
    
    public func createOrder(_ request: CreateOrderRequest, completion: @escaping (Result<Order, Error>) -> Void) {
        let parameters = try! JSONEncoder().encode(request)
        
        session.request("\(baseURL)/orders", method: .post, parameters: parameters, encoder: JSONParameterEncoder.default, headers: getHeaders())
            .validate()
            .responseData { response in
                switch response.result {
                case .success(let data):
                    do {
                        let apiResponse = try JSONDecoder().decode(ApiResponse<Order>.self, from: data)
                        completion(.success(apiResponse.data))
                    } catch {
                        completion(.failure(error))
                    }
                case .failure(let error):
                    completion(.failure(error))
                }
            }
    }
    
    // MARK: - Stock
    public func getStock(productId: String, completion: @escaping (Result<StockInfo, Error>) -> Void) {
        session.request("\(baseURL)/stock/\(productId)", method: .get, headers: getHeaders())
            .validate()
            .responseData { response in
                switch response.result {
                case .success(let data):
                    do {
                        let apiResponse = try JSONDecoder().decode(ApiResponse<StockInfo>.self, from: data)
                        completion(.success(apiResponse.data))
                    } catch {
                        completion(.failure(error))
                    }
                case .failure(let error):
                    completion(.failure(error))
                }
            }
    }
    
    // MARK: - E-Wallet
    public func getWallet(completion: @escaping (Result<Wallet, Error>) -> Void) {
        session.request("\(baseURL)/ewallet", method: .get, headers: getHeaders())
            .validate()
            .responseData { response in
                switch response.result {
                case .success(let data):
                    do {
                        let apiResponse = try JSONDecoder().decode(ApiResponse<Wallet>.self, from: data)
                        completion(.success(apiResponse.data))
                    } catch {
                        completion(.failure(error))
                    }
                case .failure(let error):
                    completion(.failure(error))
                }
            }
    }
    
    public func getTransactions(parameters: [String: String] = [:], completion: @escaping (Result<[Transaction], Error>) -> Void) {
        session.request("\(baseURL)/ewallet/transactions", method: .get, parameters: parameters, headers: getHeaders())
            .validate()
            .responseData { response in
                switch response.result {
                case .success(let data):
                    do {
                        let apiResponse = try JSONDecoder().decode(ApiResponse<[Transaction]>.self, from: data)
                        completion(.success(apiResponse.data))
                    } catch {
                        completion(.failure(error))
                    }
                case .failure(let error):
                    completion(.failure(error))
                }
            }
    }
    
    // MARK: - Health Check
    public func healthCheck(completion: @escaping (Result<HealthResponse, Error>) -> Void) {
        session.request("\(baseURL)/health", method: .get)
            .validate()
            .responseData { response in
                switch response.result {
                case .success(let data):
                    do {
                        let healthResponse = try JSONDecoder().decode(HealthResponse.self, from: data)
                        completion(.success(healthResponse))
                    } catch {
                        completion(.failure(error))
                    }
                case .failure(let error):
                    completion(.failure(error))
                }
            }
    }
    
    // MARK: - Token Management
    private func saveToken(_ token: String) {
        userDefaults.set(token, forKey: "otlub_auth_token")
    }
    
    private func getToken() -> String? {
        return userDefaults.string(forKey: "otlub_auth_token")
    }
    
    private func clearToken() {
        userDefaults.removeObject(forKey: "otlub_auth_token")
    }
    
    public func isAuthenticated() -> Bool {
        return getToken() != nil
    }
    
    public func getStoredToken() -> String? {
        return getToken()
    }
    
    // MARK: - Helper Methods
    private func getHeaders() -> HTTPHeaders {
        var headers: HTTPHeaders = [:]
        
        if let token = getToken() {
            headers["Authorization"] = "Bearer \(token)"
        }
        
        if let apiKey = apiKey {
            headers["X-API-Key"] = apiKey
        }
        
        return headers
    }
}

// MARK: - Data Models
public struct ApiResponse<T: Codable>: Codable {
    public let data: T
    public let status: Int
    public let message: String?
    public let timestamp: String
}

public struct LoginResponse: Codable {
    public let token: String
    public let user: User
    public let expiresAt: String
}

public struct RegisterRequest: Codable {
    public let email: String
    public let password: String
    public let firstName: String
    public let lastName: String
    public let phone: String?
    
    public init(email: String, password: String, firstName: String, lastName: String, phone: String? = nil) {
        self.email = email
        self.password = password
        self.firstName = firstName
        self.lastName = lastName
        self.phone = phone
    }
}

public struct UpdateUserRequest: Codable {
    public let firstName: String?
    public let lastName: String?
    public let phone: String?
    public let avatar: String?
    
    public init(firstName: String? = nil, lastName: String? = nil, phone: String? = nil, avatar: String? = nil) {
        self.firstName = firstName
        self.lastName = lastName
        self.phone = phone
        self.avatar = avatar
    }
}

public struct User: Codable {
    public let id: String
    public let email: String
    public let firstName: String
    public let lastName: String
    public let phone: String?
    public let avatar: String?
    public let isActive: Bool
    public let createdAt: String
    public let updatedAt: String
}

public struct Product: Codable {
    public let id: String
    public let name: String
    public let description: String
    public let price: Double
    public let currency: String
    public let category: Category
    public let attributes: [ProductAttribute]
    public let images: [String]
    public let stock: StockInfo
    public let isActive: Bool
    public let createdAt: String
    public let updatedAt: String
}

public struct Category: Codable {
    public let id: String
    public let name: String
    public let description: String?
    public let parentId: String?
    public let children: [Category]?
    public let isActive: Bool
    public let createdAt: String
    public let updatedAt: String
}

public struct ProductAttribute: Codable {
    public let name: String
    public let value: String
    public let type: String
}

public struct StockInfo: Codable {
    public let quantity: Int
    public let reserved: Int
    public let available: Int
    public let warehouse: Warehouse
}

public struct Warehouse: Codable {
    public let id: String
    public let name: String
    public let address: Address
    public let capacity: Int
    public let isActive: Bool
    public let createdAt: String
    public let updatedAt: String
}

public struct Address: Codable {
    public let street: String
    public let city: String
    public let state: String
    public let country: String
    public let postalCode: String
    public let coordinates: Coordinates?
}

public struct Coordinates: Codable {
    public let lat: Double
    public let lng: Double
}

public struct Order: Codable {
    public let id: String
    public let userId: String
    public let items: [OrderItem]
    public let total: Double
    public let currency: String
    public let status: String
    public let shippingAddress: Address
    public let billingAddress: Address
    public let paymentMethod: String
    public let createdAt: String
    public let updatedAt: String
}

public struct OrderItem: Codable {
    public let productId: String
    public let quantity: Int
    public let price: Double
    public let total: Double
}

public struct CreateProductRequest: Codable {
    public let name: String
    public let description: String
    public let price: Double
    public let currency: String
    public let categoryId: String
    public let attributes: [ProductAttribute]
    public let images: [String]
    
    public init(name: String, description: String, price: Double, currency: String, categoryId: String, attributes: [ProductAttribute] = [], images: [String] = []) {
        self.name = name
        self.description = description
        self.price = price
        self.currency = currency
        self.categoryId = categoryId
        self.attributes = attributes
        self.images = images
    }
}

public struct CreateOrderRequest: Codable {
    public let items: [OrderItem]
    public let shippingAddress: Address
    public let billingAddress: Address
    public let paymentMethod: String
    
    public init(items: [OrderItem], shippingAddress: Address, billingAddress: Address, paymentMethod: String) {
        self.items = items
        self.shippingAddress = shippingAddress
        self.billingAddress = billingAddress
        self.paymentMethod = paymentMethod
    }
}

public struct Wallet: Codable {
    public let id: String
    public let userId: String
    public let balance: Double
    public let currency: String
    public let isActive: Bool
    public let createdAt: String
    public let updatedAt: String
}

public struct Transaction: Codable {
    public let id: String
    public let walletId: String
    public let type: String
    public let amount: Double
    public let currency: String
    public let description: String
    public let status: String
    public let createdAt: String
}

public struct HealthResponse: Codable {
    public let status: String
    public let timestamp: String
    public let router: String
    public let version: String
}
