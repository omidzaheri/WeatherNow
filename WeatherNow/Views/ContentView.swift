//
//  ContentView.swift
//  WeatherNow
//
//  Created by Omid Zaheri on 8/8/25.
//

import SwiftUI
import Foundation

struct ContentView: View {
    @StateObject private var viewModel = WeatherViewModel()
    @State private var showingSearch = false
    
    var body: some View {
        NavigationView {
            ZStack {
                backgroundGradient
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    headerView
                    
                    ScrollView {
                        VStack(spacing: 24) {
                            if viewModel.isLoading {
                                loadingView
                            } else if let weather = viewModel.currentWeather {
                                currentWeatherView(weather)
                                
                                if !viewModel.forecast.isEmpty {
                                    forecastView
                                }
                            } else if let error = viewModel.errorMessage {
                                errorView(error)
                            } else {
                                emptyStateView
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 40)
                    }
                }
            }
        }
        .searchable(text: $viewModel.searchText, isPresented: $showingSearch)
        .onSubmit(of: .search) {
            Task {
                await viewModel.searchWeather()
            }
        }
        .task {
            viewModel.loadDefaultCity()
        }
    }
    
    private var backgroundGradient: LinearGradient {
        LinearGradient(
            gradient: Gradient(colors: [
                Color.blue.opacity(0.8),
                Color.purple.opacity(0.6),
                Color.pink.opacity(0.4)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    private var headerView: some View {
        HStack {
            VStack(alignment: .leading) {
                Text("WeatherNow")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text("Current conditions")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
            }
            
            Spacer()
            
            Button {
                showingSearch = true
            } label: {
                Image(systemName: "magnifyingglass")
                    .font(.title2)
                    .foregroundColor(.white)
                    .padding(12)
                    .background(.ultraThinMaterial, in: Circle())
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }
    
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.2)
                .tint(.white)
            
            Text("Loading weather data...")
                .font(.headline)
                .foregroundColor(.white.opacity(0.9))
        }
        .frame(maxWidth: .infinity, minHeight: 200)
    }
    
    private func currentWeatherView(_ weather: WeatherResponse) -> some View {
        VStack(spacing: 20) {
            // City and main info
            VStack(spacing: 8) {
                Text(weather.name)
                    .font(.title)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                
                Text("\(Int(weather.main.temp))°")
                    .font(.system(size: 72, weight: .thin))
                    .foregroundColor(.white)
                
                Text(weather.weather.first?.description.capitalized ?? "")
                    .font(.title3)
                    .foregroundColor(.white.opacity(0.9))
            }
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                WeatherDetailCard(
                    icon: "thermometer",
                    title: "Feels like",
                    value: "\(Int(weather.main.feelsLike))°"
                )
                
                WeatherDetailCard(
                    icon: "humidity",
                    title: "Humidity",
                    value: "\(weather.main.humidity)%"
                )
                
                WeatherDetailCard(
                    icon: "barometer",
                    title: "Pressure",
                    value: "\(weather.main.pressure) hPa"
                )
                
                WeatherDetailCard(
                    icon: "wind",
                    title: "Wind",
                    value: "\(String(format: "%.1f", weather.wind.speed)) m/s"
                )
            }
        }
        .padding(.top, 20)
    }
    
    private var forecastView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("3-Day Forecast")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .padding(.horizontal, 4)
            
            LazyVStack(spacing: 12) {
                ForEach(viewModel.forecast, id: \.dt) { item in
                    ForecastRow(item: item)
                }
            }
        }
    }
    
    private func errorView(_ message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 48))
                .foregroundColor(.white.opacity(0.8))
            
            Text("Something went wrong")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.white)
            
            Text(message)
                .font(.body)
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
            
            Button("Try Again") {
                Task {
                    await viewModel.searchWeather()
                }
            }
            .font(.headline)
            .foregroundColor(.white)
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
        }
        .frame(maxWidth: .infinity, minHeight: 200)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "location.magnifyingglass")
                .font(.system(size: 48))
                .foregroundColor(.white.opacity(0.8))
            
            Text("Search for a city")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.white)
            
            Text("Get current weather and 3-day forecast")
                .font(.body)
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, minHeight: 200)
    }
}

#Preview {
    ContentView()
}
