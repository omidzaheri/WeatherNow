//
//  WeatherViewModel.swift
//  WeatherNow
//
//  Created by Omid Zaheri on 8/8/25.
//


import SwiftUI

@MainActor
class WeatherViewModel: ObservableObject {
    @Published var currentWeather: WeatherResponse?
    @Published var forecast: [ForecastItem] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var searchText = ""
    
    private let weatherService = WeatherService()
    
    func searchWeather() async {
        guard !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            async let currentWeatherTask = weatherService.getCurrentWeather(for: searchText)
            async let forecastTask = weatherService.getForecast(for: searchText)
            
            let (weather, forecastResponse) = try await (currentWeatherTask, forecastTask)
            
            currentWeather = weather
            forecast = processForcast(forecastResponse.list)
            
        } catch {
            errorMessage = error.localizedDescription
            currentWeather = nil
            forecast = []
        }
        
        isLoading = false
    }
    
    private func processForcast(_ items: [ForecastItem]) -> [ForecastItem] {
        let dailyForecasts = Dictionary(grouping: items) { item in
            Calendar.current.startOfDay(for: Date(timeIntervalSince1970: TimeInterval(item.dt)))
        }
        
        return Array(dailyForecasts.keys)
            .sorted()
            .prefix(3)
            .compactMap { date in
                dailyForecasts[date]?.first
            }
    }
    
    func loadDefaultCity() {
        Task {
            searchText = "London"
            await searchWeather()
        }
    }
}
