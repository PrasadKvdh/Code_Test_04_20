//
//  WeatherTests.swift
//  WeatherTests
//
//  Created by Prasad Kukkala on 4/19/26.
//

import Testing
@testable import WeatherDemo

class MockService: WeatherServicing {
    var results: Result<WeatherResponse, NetworkError>?
    
    func fetchWeatherData(latitude: Double, longitude: Double) async throws -> Result<WeatherResponse, NetworkError> {
        guard let result = results else {
            throw NetworkError.noDataAvailable
        }
        return result
    }
}

    @Suite("Weather Service test cases")
    struct WeatherServiceTests {
        @Test func testWeatherServiceSuccess() async throws {
            let mock = MockService()
            let weatherResponse = WeatherResponse(coord: Coord(lon: 1313313.2323, lat: 23232323.2323), weather: [], main: Main(temp: 30.0, tempMin: 0.0, tempMax: 0.0, pressure: 5, seaLevel: 7, grndLevel: 8, humidity: 5), dt: 8, timezone: 7, name: "Test")
            mock.results = .success(weatherResponse)
            let response = try await mock.fetchWeatherData(latitude: 23232323.2323, longitude: 1313313.2323)
            
            let weather = try response.get()
            #expect(weather.name == weatherResponse.name)
        }
        
        @Test func testWeatherServiceFailure() async throws {
            let mock = MockService()
            mock.results = .failure(.badResponse)
            let response = try await mock.fetchWeatherData(latitude: 23232323.2323, longitude: 1313313.2323)
            
            guard case .failure(let failure) = response else {
                Issue.record("Expected network failure")
                return
            }
            #expect(failure == .badResponse)
        }
    }
    
    @Suite("ViewModel test cases")
    struct ViewModelTestCases {
        @Test func testVMResultsSuccess() async throws {
            let mock = MockService()
            let geo = GeoResponse(name: "Test Name", lat: 37.785834, lon: -122.406417, country: "Test Country", state: "Test State")
            let weatherResponse = WeatherResponse(coord: Coord(lon: -122.406417, lat: 37.785834), weather: [], main: Main(temp: 30.0, tempMin: 0.0, tempMax: 0.0, pressure: 5, seaLevel: 7, grndLevel: 8, humidity: 5), dt: 8, timezone: 7, name: "Test")
            mock.results = .success(weatherResponse)
            let vm = await WeatherViewModel(geoResponse: geo, weatherService: mock)
            await vm.loadWeatherData(response: geo)
            
            guard case .success(let weather) = await vm.weatherUIState else {
                Issue.record("Expected success response")
                return
            }
            #expect(await weather.coord.lat == geo.lat)
            #expect(await weather.coord.lon == geo.lon)
            #expect(weather.name == weatherResponse.name)
        }
        
        @Test func testVMResultsFailure() async throws {
            let mock = MockService()
            let geo = GeoResponse(name: "Test Name", lat: 1313313.2323, lon: 23232323.2323, country: "Test Country", state: "Test State")
            let vm = await WeatherViewModel(geoResponse: geo, weatherService: mock)
            await vm.loadWeatherData(response: geo)
            
            guard case .failure(let error) = await vm.weatherUIState else {
                Issue.record("Expected success response")
                return
            }
            #expect(error == "No data available.")
        }
    }
