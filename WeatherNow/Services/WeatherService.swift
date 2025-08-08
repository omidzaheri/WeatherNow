//
//  WeatherService.swift
//  WeatherNow
//
//  Created by Omid Zaheri on 8/8/25.
//


import SwiftUI

class WeatherService: ObservableObject {
    private let apiKey = "13b56fe9e3f03c4a28b2553e40af2b2c"
    private let baseURL = "https://api.openweathermap.org/data/2.5"
    private let useMockData = false
    
    func getCurrentWeather(for city: String) async throws -> WeatherResponse {
        if useMockData {
            try await Task.sleep(nanoseconds: 1_000_000_000)
            return createMockWeatherResponse(for: city)
        }
        
        guard let encodedCity = city.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "\(baseURL)/weather?q=\(encodedCity)&appid=\(apiKey)&units=metric") else {
            throw WeatherError.invalidURL
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw WeatherError.invalidResponse
        }
        
        // Better error handling with specific HTTP status codes
        switch httpResponse.statusCode {
        case 200:
            break
        case 401:
            throw WeatherError.invalidAPIKey
        case 404:
            throw WeatherError.cityNotFound
        case 429:
            throw WeatherError.rateLimitExceeded
        default:
            throw WeatherError.invalidResponse
        }
        
        do {
            return try JSONDecoder().decode(WeatherResponse.self, from: data)
        } catch {
            print("Decoding error: \(error)")
            throw WeatherError.decodingError
        }
    }
    
    func getForecast(for city: String) async throws -> ForecastResponse {
        // Return mock data for testing
        if useMockData {
            try await Task.sleep(nanoseconds: 500_000_000)
            return createMockForecastResponse(for: city)
        }
        
        guard let encodedCity = city.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "\(baseURL)/forecast?q=\(encodedCity)&appid=\(apiKey)&units=metric") else {
            throw WeatherError.invalidURL
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw WeatherError.invalidResponse
        }
        
        switch httpResponse.statusCode {
        case 200:
            break
        case 401:
            throw WeatherError.invalidAPIKey
        case 404:
            throw WeatherError.cityNotFound
        case 429:
            throw WeatherError.rateLimitExceeded
        default:
            throw WeatherError.invalidResponse
        }
        
        do {
            return try JSONDecoder().decode(ForecastResponse.self, from: data)
        } catch {
            print("Decoding error: \(error)")
            throw WeatherError.decodingError
        }
    }
    
    // MARK: - Mock Data for Testing
    private func createMockWeatherResponse(for city: String) -> WeatherResponse {
        let temps = [22.5, 18.3, 25.1, 15.8, 28.9]
        let descriptions = ["clear sky", "few clouds", "scattered clouds", "light rain", "sunny"]
        let humidity = [65, 72, 58, 88, 45]
        
        let randomIndex = abs(city.hashValue) % temps.count
        
        return WeatherResponse(
            name: city.capitalized,
            main: Main(
                temp: temps[randomIndex],
                feelsLike: temps[randomIndex] + Double.random(in: -3...3),
                tempMin: temps[randomIndex] - Double.random(in: 2...5),
                tempMax: temps[randomIndex] + Double.random(in: 2...5),
                pressure: Int.random(in: 1000...1030),
                humidity: humidity[randomIndex]
            ),
            weather: [Weather(
                id: 800,
                main: "Clear",
                description: descriptions[randomIndex],
                icon: "01d"
            )],
            wind: Wind(
                speed: Double.random(in: 1...15),
                deg: Int.random(in: 0...360)
            ),
            visibility: 10000,
            timezone: 0
        )
    }
    
    private func createMockForecastResponse(for city: String) -> ForecastResponse {
        let currentTime = Date().timeIntervalSince1970
        let oneDayInSeconds: TimeInterval = 86400
        
        var forecastItems: [ForecastItem] = []
        
        for i in 1...3 {
            let futureTime = currentTime + (oneDayInSeconds * Double(i))
            let baseTemp = Double.random(in: 15...30)
            
            let item = ForecastItem(
                dt: Int(futureTime),
                main: Main(
                    temp: baseTemp,
                    feelsLike: baseTemp + Double.random(in: -2...2),
                    tempMin: baseTemp - Double.random(in: 3...6),
                    tempMax: baseTemp + Double.random(in: 3...6),
                    pressure: Int.random(in: 1000...1030),
                    humidity: Int.random(in: 40...80)
                ),
                weather: [Weather(
                    id: 800,
                    main: ["Clear", "Clouds", "Rain"].randomElement() ?? "Clear",
                    description: ["clear sky", "few clouds", "light rain"].randomElement() ?? "clear sky",
                    icon: "01d"
                )],
                dtTxt: ISO8601DateFormatter().string(from: Date(timeIntervalSince1970: futureTime))
            )
            forecastItems.append(item)
        }
        
        return ForecastResponse(
            list: forecastItems,
            city: City(name: city.capitalized, country: "XX")
        )
    }
}

enum WeatherError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case decodingError
    case invalidAPIKey
    case cityNotFound
    case rateLimitExceeded
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Server error occurred"
        case .decodingError:
            return "Failed to process data"
        case .invalidAPIKey:
            return "Invalid API key. Please check your OpenWeatherMap API key."
        case .cityNotFound:
            return "City not found. Please check the spelling and try again."
        case .rateLimitExceeded:
            return "Too many requests. Please try again later."
        }
    }
}
