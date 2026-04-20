//
//  ForecastTests.swift
//  WeatherDemo
//
//  Created by Prasad Kukkala on 4/20/26.
//

import Testing
@testable import WeatherDemo

class MockForcastService: ForecastServicing {
    var results: Result<ForecastResponse, NetworkError>?
    
    func fetchForecastData(latitude: Double, longitude: Double) async throws -> Result<ForecastResponse, NetworkError> {
        guard let results = results else {
            throw NetworkError.Unknown
        }
        return results
    }
    
    @Suite("Forecast Service Test cases")
    struct ForeccastServiceTest {
        @Test func testForecaseServiceSuccess() async throws {
            let mock = MockForcastService()
            let expectedForecastResponse = ForecastResponse(list: [DataList(dt: 12, main: Main(temp: 18.0, tempMin: 10.0, tempMax: 22.0, pressure: 7, seaLevel: 8, grndLevel: 6, humidity: 5), weather: [Weather(id: 123, main: "Main", description: "Weather for main", icon: "TestIconeName")])])
            mock.results = .success(expectedForecastResponse)
            let response = try await mock.fetchForecastData(latitude: 37.785834, longitude: -122.406417)
            let test = try response.get()
            #expect(test.list.count == expectedForecastResponse.list.count)
        }
        @Test func testForecaseServiceFailure() async throws {
            let mock = MockForcastService()
            mock.results = .failure(.badResponse)
            let response = try await mock.fetchForecastData(latitude: 37.785834, longitude: -122.406417)
            guard case .failure(let failure) = response else {
                Issue.record("Expected Failure results")
                return
            }
            #expect(failure == .badResponse)
        }
    }
}
