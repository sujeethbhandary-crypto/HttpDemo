//
//  HttpClient.swift
//  HTTPDEMO
//
//  Created by Sujeeth Bhandary on 17/08/26.
//

import Foundation
//import Observation

enum HTTPMethod {
    case post(data:Data?)
    case put(data : Data?)
    case get
    case delete
    
    var rawValue : String {
        switch self {
        case .post:
            "POST"
        case .delete:
            "DELETE"
        case .get:
            "GET"
        case .put:
            "PUT"
        }
    }
    
    var body: Data? {
        switch self{
        case .post(let data) , .put(let data):
            data
            
        default : nil
        }
    }
}

struct Resource<T : Decodable> {
    let url : URL
    var method : HTTPMethod = .get
    var responseType : T.Type
}

struct ErrorResponse : Decodable {
    let messsage :String
}

enum  NetworkError : Error {
    case invalidResponse
    case badRequest(ErrorResponse)
    case decodingFailed(Error)
}

extension NetworkError : LocalizedError {
    var errorDescription: String? {
        switch self {
        case .badRequest(let response):
            return response.messsage
        case .invalidResponse:
            return "The server returns ans invalid response"
        case .decodingFailed:
            return "Unable to process the server response"
        }
    }
}

@Observable
final class HttpClient {
    private let session : URLSession
    private let defaultHeader : [String:String]
    
    init(session: URLSession = .shared, defaultHeader: [String : String] = ["Content-Type":"application/json"]) {
        self.session = session
        self.defaultHeader = defaultHeader
    }
    
    func fetch<T>(_ resource: Resource<T>) async throws -> T{
        var request = URLRequest(url: resource.url)
        request.httpMethod = resource.method.rawValue
        request.allHTTPHeaderFields = defaultHeader
        request.httpBody = resource.method.body
        
        let (data,response) = try await session.data(for: request)
        
        guard let httpUrlResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        switch httpUrlResponse.statusCode {
        case 200...299 : do {
            return try JSONDecoder().decode(T.self , from : data)
        } catch {
            throw NetworkError.decodingFailed(error)
        }
        case 400...499 :
            let errorResponse = try JSONDecoder().decode(ErrorResponse.self, from: data)
            throw NetworkError.badRequest(errorResponse)
        
        default:
            throw NetworkError.invalidResponse
        }
    }
}
