//
//  SearchGeoService.swift
//  Weather
//
//  Created by Prasad Kukkala on 4/19/26.
//
import Foundation

protocol SearchGeoServicing {
    func fetchGeoData(searchString: String) async throws -> Result<GeoResponse, NetworkError>
}

final class SearchGeoService: SearchGeoServicing {
    let container: DependencyContainer
    private let geoBaseUrl = "https://api.openweathermap.org/geo/1.0/direct"
    
    init(container: DependencyContainer) {
        self.container = container
    }
    
    func fetchGeoData(searchString: String) async throws -> Result<GeoResponse, NetworkError> {
        container.appDependencies.logger.info("\(String(describing: URL(string: "\(geoBaseUrl)?q=\(searchString)&appid=\(AppSecrets.weatherApIKey)")))")
        guard let userUrl = URL(string: "\(geoBaseUrl)?q=\(searchString)&appid=\(AppSecrets.weatherApIKey)") else {
            return .failure(.invalidUrl)
        }
         do {
             let geoResponse = try await container.appDependencies.network.fetchRequest(requestUrl: userUrl, type: [GeoResponse].self)
             container.appDependencies.logger.info("GeoResponse: \(geoResponse)")
             guard let first = geoResponse.first else {
                 container.appDependencies.logger.info("GeoResponse: is Empty so retun failure")
                 return .failure(.badResponse)
             }
             container.appDependencies.logger.info("GeoResponse: not Empty so retun Success")
             return .success(first)
         } catch let error as NetworkError {
             container.appDependencies.logger.info("GeoResponse: Throwing error \(error.localizedDescription)")
             return .failure(error)
         }
    }
}

