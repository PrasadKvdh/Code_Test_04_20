//
//  NetworkManager.swift
//  WeatherDemo
//
//  Created by Prasad Kukkala on 4/19/26.
//

import Foundation

/* Genric Ntwork manager class to support any kind of decodable structures of JSON response*/
enum AppSecrets {
    static var weatherApIKey: String {
//        guard let key = Bundle.main.object(forInfoDictionaryKey: "WEATHER_API_KEY") as? String, !key.isEmpty else {
//            fatalError("WEATHER_API_KEY not configured")
//        }
        return "c0045aaecca7bca95b6ae35bf76aa3fe"
    }
}

enum NetworkError: LocalizedError {
    case noDataAvailable
    case decodeError
    case badResponse
    case exceedAttemptsLimit
    case invalidUrl
    case Unknown
    
    var errorDescription: String? {
        switch self {
        case .noDataAvailable:
            return "No data available."
        case .decodeError:
            return "Unable to decode data."
        case .exceedAttemptsLimit:
            return "Exceed attempts limit."
        case .badResponse:
            return "Bad response."
        case .invalidUrl:
            return "Invalid URL."
        case .Unknown:
            return "Unknown Error"
        }
    }
}

final class NetworkManager: NSObject {
        
    let logger: LoggingManager
    let session: URLSession = {
        //Session Configuration setup
        let sessionConfig = URLSessionConfiguration.default
        sessionConfig.urlCache = nil
        sessionConfig.timeoutIntervalForRequest = 10
        sessionConfig.timeoutIntervalForResource = 30
        
        //Create global session
        return URLSession(configuration: sessionConfig)
    }()
    
    init(logger: LoggingManager) {
        self.logger = logger
    }
    
    func fetchRequest<T: Decodable>(requestUrl: URL, type: T.Type) async throws -> T {
        
        let data = try await processRequest(url: requestUrl)
        //Decode server response
        do {
            logger.debug("Parsing data success")
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            logger.error("Parsing error: \(error)")
            throw NetworkError.decodeError
        }
    }
        
    func processRequest(url: URL) async throws -> Data {
        //Fetch Data from server
        logger.error("Fetching from \(url)")
        let (data, serverResponse) = try await session.data(from: url)
        
        guard let response = serverResponse as? HTTPURLResponse,
              200..<300 ~= response.statusCode else {
            logger.error("Fetch request get error response")
            throw NetworkError.badResponse
        }
                
        guard !data.isEmpty else {
            logger.error("Got empty response")
            throw NetworkError.noDataAvailable
        }
        
        logger.info("Received server response")
        return data
    }
    
    func retry<T>(maxAttempts: Int, baseDelay: Double, operation: @escaping () async throws -> T) async throws -> T {
        var attempt = 0
        
        while true {
            do {
                //Fetch request
                return try await operation()
            } catch {
                attempt += 1
                
                //Validating attempts of retry API request
                guard attempt > maxAttempts else {
                    throw NetworkError.exceedAttemptsLimit
                }
                
                //Delay + jitter
                let delay = UInt64(pow(2.0, Double(attempt))) * 30
                let jitter = Double.random(in: -2.0...2.0)
                try await Task.sleep(nanoseconds: delay + UInt64(jitter))
            }
        }
    }
}
