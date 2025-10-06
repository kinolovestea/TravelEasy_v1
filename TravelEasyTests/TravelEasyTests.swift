//
//  TravelEasyTests.swift
//  TravelEasyTests
//
//  Modified by Yu on 6/10/25.
//


import XCTest
import CoreLocation
@testable import TravelEasy


private extension Destination {
    static func make(
        name: String,
        country: String = "Test",
        band: DistanceBand,
        bestFor: [Mood],
        latitude: Double = -33.8688,  // sample Sydney location
        longitude: Double = 151.2093
    ) -> Destination {
        Destination(
            name: name,
            country: country,
            typicalBand: band,
            bestFor: bestFor,
            activities: ["Test"],
            avgTempC: 20,
            weatherEmoji: "",
            transportOptions: [.plane],
            latitude: latitude,
            longitude: longitude
        )
    }
}


final class TravelEasyCoreTests: XCTestCase {

    // 1. Strategy returns correct match (mood + distance)

    func testStrategy_ReturnsMatch_ForMoodAndDistance() throws {
        // Arrange

        let pool: [Destination] = [
            .make(name: "A", band: .h1_2, bestFor: [.chill],
                  latitude: -37.8136, longitude: 144.9631),  // Melbourne
            .make(name: "B", band: .h3_5, bestFor: [.adventurous],
                  latitude: -31.9505, longitude: 115.8605),  // Perth
            .make(name: "C", band: .h1_2, bestFor: [.chill, .peaceful],
                  latitude: -27.4705, longitude: 153.0260),  // Brisbane
        ]
        var prefs = TravelPreferences(origin: "Sydney, Australia")
        prefs.mood = .chill
        prefs.distance = .h1_2
        prefs.surprise = false

        let strategy = SimpleRecommendationStrategy()

        // Act
        let dest = try strategy.recommend(from: pool, prefs: prefs)

        // Assert
        XCTAssertTrue(dest.bestFor.contains(.chill))
        // Distance band is now calculated dynamically, so just check it's a short flight
        let hours = DistanceCalculator.estimatedFlightHours(
            from: prefs.originCoordinate,
            to: dest.coordinate
        )
        XCTAssertLessThan(hours, 3.0)
    }

    
    // 2. Invalid input: empty or digit-only origin

    func testValidate_EmptyOrigin_ThrowsInvalidInput() {
        var prefs = TravelPreferences(origin: "")
        prefs.mood = .chill
        prefs.distance = .h1_2

        XCTAssertThrowsError(try prefs.validate()) { error in
            guard case AppError.invalidInput(let msg) = error else {
                return XCTFail("Expected AppError.invalidInput, got \(error)")
            }
            XCTAssertEqual(msg, "Please enter a valid city name.")
        }
    }

    func testValidate_DigitsOnlyOrigin_ThrowsInvalidInput() {
        var prefs = TravelPreferences(origin: "12345")
        prefs.mood = .chill
        prefs.distance = .h1_2

        XCTAssertThrowsError(try prefs.validate()) { error in
            guard case AppError.invalidInput(let msg) = error else {
                return XCTFail("Expected AppError.invalidInput, got \(error)")
            }
            XCTAssertEqual(msg, "Please enter a valid city name.")
        }
    }

    // 3. No match case triggers AppError.noMatch

    func testStrategy_NoMatch_ThrowsNoMatch() {
        // Use far destination for h5_plus
        let pool: [Destination] = [
            .make(name: "X", band: .h5_plus, bestFor: [.adventurous],
                  latitude: 48.8566, longitude: 2.3522)  // Paris - far from Sydney
        ]
        var prefs = TravelPreferences(origin: "Sydney, Australia")
        prefs.originCoordinate = CLLocationCoordinate2D(latitude: -33.8688, longitude: 151.2093)
        prefs.mood = .chill
        prefs.distance = .h1_2
        let strategy = SimpleRecommendationStrategy()

        XCTAssertThrowsError(try strategy.recommend(from: pool, prefs: prefs)) { error in
            XCTAssertTrue(error is AppError)
            if case AppError.noMatch = error {
                // ok
            } else {
                XCTFail("Expected AppError.noMatch, got \(error)")
            }
        }
    }

    // 4. ViewModel successfully gives recommendation & clears error

    func testViewModel_GenerateRecommendation_SetsRecommended() {
        // Use nearby destinations
        let pool: [Destination] = [
            .make(name: "C1", band: .h1_2, bestFor: [.chill],
                  latitude: -37.8136, longitude: 144.9631),
            .make(name: "C2", band: .h1_2, bestFor: [.chill],
                  latitude: -27.4705, longitude: 153.0260),
        ]

        struct InMemoryRepo: DestinationRepository {
            let data: [Destination]
            func allDestinations() -> [Destination] { data }
        }

        let vm = RecommendationViewModel(
            repo: InMemoryRepo(data: pool),
            strategy: SimpleRecommendationStrategy()
        )
        vm.prefs.origin = "Sydney, Australia"
        vm.prefs.originCoordinate = CLLocationCoordinate2D(latitude: -33.8688, longitude: 151.2093)
        vm.prefs.mood = .chill
        vm.prefs.distance = .h1_2

        vm.generateRecommendation()

        XCTAssertNotNil(vm.recommended)
        XCTAssertNil(vm.error)
        XCTAssertTrue(vm.recommended?.bestFor.contains(.chill) ?? false)
    }

    
    // 5. ViewModel: invalid input populates error and not recommended
    
    func testViewModel_InvalidInput_PopulatesError() {
        // digits-only origin should fail validate()
        struct EmptyRepo: DestinationRepository { func allDestinations() -> [Destination] { [] } }

        let vm = RecommendationViewModel(
            repo: EmptyRepo(),
            strategy: SimpleRecommendationStrategy()
        )
        vm.prefs.origin = "12345"
        vm.prefs.mood = .chill
        vm.prefs.distance = .h1_2

        // Act
        vm.generateRecommendation()

        // Assert
        XCTAssertNil(vm.recommended)
        guard case AppError.invalidInput(let msg)? = vm.error else {
            return XCTFail("Expected AppError.invalidInput, got \(String(describing: vm.error))")
        }
        XCTAssertEqual(msg, "Please enter a valid city name.")
    }

    
    // 6. ViewModel: resetForEnteringMood clears mood/distance/recommended/error but keeps origin city input

    func testViewModel_ResetForEnteringMood_ClearsExpectedFields() {
        // Arrange
        struct EmptyRepo: DestinationRepository { func allDestinations() -> [Destination] { [] } }
        let vm = RecommendationViewModel(repo: EmptyRepo(), strategy: SimpleRecommendationStrategy())
        vm.prefs.origin = "Sydney, Australia"
        vm.prefs.mood = .chill
        vm.prefs.distance = .h3_5
        vm.prefs.surprise = true
        vm.error = .noMatch
        vm.recommended = .make(name: "Temp", band: .h1_2, bestFor: [.chill])
        vm.resetForEnteringMood()

        // Assert
        XCTAssertEqual(vm.prefs.origin, "Sydney, Australia")
        XCTAssertNil(vm.prefs.mood)
        XCTAssertNil(vm.prefs.distance)
        XCTAssertFalse(vm.prefs.surprise)
        XCTAssertNil(vm.recommended)
        XCTAssertNil(vm.error)
    }
    
    
    // 7. Test DistanceCalculator calculates correct flight hours
    func testDistanceCalculator_CalculatesFlightHours() {
        // Sydney to Shanghai coordinates
        let sydney = CLLocationCoordinate2D(latitude: -33.8688, longitude: 151.2093)
        let shanghai = CLLocationCoordinate2D(latitude: 31.2304, longitude: 121.4737)
        
        let hours = DistanceCalculator.estimatedFlightHours(from: sydney, to: shanghai)
        
        // Should be around 10-11 hours
        XCTAssertGreaterThan(hours, 9.5)
        XCTAssertLessThan(hours, 12.0)
    }

    // 8. Test DistanceCalculator converts hours to correct band
    func testDistanceCalculator_ConvertsToBand() {
        XCTAssertEqual(DistanceCalculator.hoursToBand(1.5), .h1_2)
        XCTAssertEqual(DistanceCalculator.hoursToBand(2.4), .h1_2)
        XCTAssertEqual(DistanceCalculator.hoursToBand(3.0), .h3_5)
        XCTAssertEqual(DistanceCalculator.hoursToBand(5.0), .h3_5)
        XCTAssertEqual(DistanceCalculator.hoursToBand(6.0), .h5_plus)
        XCTAssertEqual(DistanceCalculator.hoursToBand(10.0), .h5_plus)
    }

    // 9. Test Strategy uses dynamic distance calculation based on origin coordinates
    func testStrategy_UsesOriginCoordinates_ForDistanceFiltering() {
        // Destinations with coordinates
        let melbourne = Destination(
            name: "Melbourne", country: "Australia",
            typicalBand: .h1_2, bestFor: [.chill],
            activities: ["Test"], avgTempC: 20, weatherEmoji: "",
            transportOptions: [.plane],
            latitude: -37.8136, longitude: 144.9631
        )
        
        let shanghai = Destination(
            name: "Shanghai", country: "China",
            typicalBand: .h5_plus, bestFor: [.chill],
            activities: ["Test"], avgTempC: 20, weatherEmoji: "",
            transportOptions: [.plane],
            latitude: 31.2304, longitude: 121.4737
        )
        
        let pool = [melbourne, shanghai]
        
        // User in Sydney looking for 1-2 hour flights
        var prefs = TravelPreferences(origin: "Sydney, Australia")
        prefs.originCoordinate = CLLocationCoordinate2D(latitude: -33.8688, longitude: 151.2093)
        prefs.mood = .chill
        prefs.distance = .h1_2
        prefs.surprise = false
        
        let strategy = SimpleRecommendationStrategy()
        let result = try? strategy.recommend(from: pool, prefs: prefs)
        
        // Should return Melbourne (short flight) not Shanghai (long flight)
        XCTAssertEqual(result?.name, "Melbourne")
    }

    // 10. Test TravelPreferences stores origin coordinates correctly
    func testTravelPreferences_StoresOriginCoordinates() {
        var prefs = TravelPreferences(origin: "Sydney, Australia")
        
        // Default should be Sydney coordinates
        XCTAssertEqual(prefs.originCoordinate.latitude, -33.8688, accuracy: 0.01)
        XCTAssertEqual(prefs.originCoordinate.longitude, 151.2093, accuracy: 0.01)
        
        // Change to Shanghai
        prefs.originCoordinate = CLLocationCoordinate2D(latitude: 31.2304, longitude: 121.4737)
        XCTAssertEqual(prefs.originCoordinate.latitude, 31.2304, accuracy: 0.01)
        XCTAssertEqual(prefs.originCoordinate.longitude, 121.4737, accuracy: 0.01)
    }

    // 11. Test Destination has coordinate property
    func testDestination_HasCoordinateProperty() {
        let dest = Destination(
            name: "Paris", country: "France",
            typicalBand: .h5_plus, bestFor: [.vibrant],
            activities: ["Test"], avgTempC: 17, weatherEmoji: "",
            transportOptions: [.plane],
            latitude: 48.8566, longitude: 2.3522
        )
        
        XCTAssertEqual(dest.coordinate.latitude, 48.8566, accuracy: 0.01)
        XCTAssertEqual(dest.coordinate.longitude, 2.3522, accuracy: 0.01)
    }

}

