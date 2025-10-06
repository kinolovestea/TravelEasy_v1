**TravelEasy**
An intelligent and easy-to-use travel decision app that suggests personalized destinations and plans taylored for you!

-Built with SwiftUI, featuring OOP, protocol-oriented design, MVVM architecture, CoreData persistence, REST APIs, MapKit integration, and comprehensive error handling.


What's New in v2.0?

Major Features Added
##1. Data Management
**UserDefaults

Stores the user’s selected origin city and coordinates.
Automatically saves and loads them for future sessions.
Keeps essential settings lightweight and persistent.

**CoreData

Saves user-selected favourite destinations locally.
Allows favourites to remain available after app restarts.
Provides offline access and persistent storage.

##2. Network Layer & REST APIs & Advanced JSON parsing

Real-time weather data via WeatherAPI.com
City geocoding with coordinate-based location search
Advanced JSON parsing with nested Codable models
Async/await network calls with proper error handling

##3. MapKit & Core Location

Interactive maps showing destination locations
Expandable map view with location markers
CLLocationCoordinate2D integration for precise positioning
Dynamic flight distance calculator using coordinate-based calculations

##4. Intelligent Itinerary Planning

Auto-generated 5-day trip schedules
Activity recommendations pulled from destination data
Time-slotted daily plans (arrival, exploration, departure)
Personalized travel tips based on temperature and activity types

##5. Enhanced User Experience

Multiple destination options instead of single recommendation
Bottom tab navigation (Home, Favorites, Profile)
Sheet-based modals for maps and itineraries
Heart icon for quick favoriting
Refined UI design for better outcome and UX

##6.Error Handling and Reporting

Centralized Error Enum: AppError with cases (invalidInput, noMatch, dataUnavailable, network)
Validation: TravelPreferences.validate() checks for empty/invalid inputs
Network Error Handling: Try-catch blocks in weather service
CoreData Error Handling: Rollback on save failures
UI Feedback: Alert dialogs display user-friendly error messages
Console Logging: Debug prints for error tracking

##Version Control Usage
Project tracked with Git and commit history

##Testing
Passed through XCTest in TravelEasyTests file

##App Documentation
pdf attached in the zip file




What's in version 1.0?

##1. Concept Implementation
**OOP + Protocol-Oriented Design**
  - `Destination`, `TravelPreferences` as model structs
  - Enums (`Mood`, `DistanceBand`, `Transport`) with computed properties
  - `DestinationRepository` & `RecommendationStrategy` as protocols for data + algorithm abstraction
  - `LocalDestinationRepository` (concrete implementation) demonstrates polymorphism
  - `SimpleRecommendationStrategy` shows algorithm plug-in through dependency injection

**MVVM Architecture**
  - `RecommendationViewModel` as observable source of truth
  - Models are decoupled from UI, and strategies/repositories are injected

##2. UI Design
**Multi-step flow with centralized routing (`Screen` enum + NavigationStack.path`):**
  Page 1: Origin city input (default: Sydney, Australia) *will extend choice in future
  Page 2: Mood selection (4 types for now)
  Page 3: Distance selection or "Surprise Me"
  Page 4: Recommendation page with destination details
  
**Intuitive UI**
  - Mood and distance tiles
  - Clear button-based navigation, no hidden gestures
  - “Try Another” button resets state and returns directly to Mood page
  - Alerts show when no match occurs
  
##3. Error Handling
**Centralized AppError enum**
  - `invalidInput`, `noMatch`, `dataUnavailable`, `network`
  - Validation in TravelPreferences
  - Checks for empty origin and ensures mood + distance selected (unless surprise)

**UI Feedback**
  - `.alert(item:)` displays user-friendly error messages
  - Stays on current page if no match, avoiding empty navigation states
  - Recommendation page also supports “no match” empty state UI

##4. Testing and Debugging
**Unit Testing (XCTest)**
  - Verify strategy returns correct recommendations given mood + distance
  - Invalid inputs trigger `AppError.invalidInput`
  - No match case returns `AppError.noMatch`
**Debugging**
  - Used helper `debugCounts()` to inspect candidate filtering counts
  - Breakpoints to confirm `generateRecommendation()` updates VM state
  - Verified reset functions ('resetForEnteringMood()') work correctly


## 5. Version Control Usage
- Project tracked with Git and commit history
- https://github.com/kinolovestea/TravelEasy_v1.git


## 6. Documentation
**Source Code Documentation**
  - Each file begins with purpose comments
  - `Screen` enum annotated as central navigation routes
  - Models, ViewModel, and Views documented with comments
**README**
  - Explains architecture, features, error handling, and testing



