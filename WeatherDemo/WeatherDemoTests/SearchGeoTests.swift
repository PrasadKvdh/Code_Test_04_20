//
//  SearchGeoTests.swift
//  WeatherDemo
//
//  Created by Prasad Kukkala on 4/20/26.
//

import Testing
@testable import WeatherDemo

class MockSearchGeoService: SearchGeoServicing {
    var results: Result<GeoResponse, NetworkError>?
    
    func fetchGeoData(searchString: String) async throws -> Result<GeoResponse, NetworkError> {
        guard let results = results else {
            throw NetworkError.Unknown
        }
        return results
    }
}

@Suite("SearchGeo test cases")
struct SearchGeoServiceTestCase {
    @Test func testSearchGeoSucces() async throws {
        let mock = MockSearchGeoService()
        let expectedGeoResponse = GeoResponse(name: "Test Name", lat: 37.785834, lon: -122.406417, country: "USA", state: "California")
        mock.results = .success(expectedGeoResponse)
        let response = try await mock.fetchGeoData(searchString: "Sunnyvale")
        #expect(try await response.get() == expectedGeoResponse)
    }
    
    @Test func testSearchGeoFailure() async throws {
        let mock = MockSearchGeoService()
        mock.results = .failure(.badResponse)
        let response = try await mock.fetchGeoData(searchString: "Sunnyvale")
        guard case .failure(let failure) = response else {
            Issue.record("Expecting failure result")
            return
        }
        #expect(failure == .badResponse)
    }
    
    @Suite("SearchGeo ViewModel Test cases")
    struct ViewModelTestCases {
        @Test func testViewModelSuccessResult() async throws {
            let mock = MockSearchGeoService()
            let expectedGeoResponse = GeoResponse(name: "Current Location", lat: 37.785834, lon: -122.406417, country: "US", state: "")
            mock.results = .success(expectedGeoResponse)
            let vm = await SearchViewModel(searchGeoService: mock, weatherCoordinator: WeatherFlowCoordinator(container: DependencyContainer()))
            await vm.searchGeo(searchString: "Sunnyvale")
            guard case .success = await vm.state else {
                Issue.record("Expecting Success result")
                return
            }
            #expect(await vm.geoResponses.contains(expectedGeoResponse))
        }
        
        @Test func testViewModelFailureResult() async throws {
            let mock = MockSearchGeoService()
            mock.results = .failure(.badResponse)
            let vm = await SearchViewModel(searchGeoService: mock, weatherCoordinator: WeatherFlowCoordinator(container: DependencyContainer()))
            await vm.searchGeo(searchString: "")
            guard case .failure(let error) = await vm.state else {
                Issue.record("Expecting Failure result")
                return
            }
            #expect(error == NetworkError.badResponse.errorDescription)
        }
    }
}
