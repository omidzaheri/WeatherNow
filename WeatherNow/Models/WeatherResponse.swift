//
//  WeatherResponse.swift
//  WeatherNow
//
//  Created by Omid Zaheri on 8/8/25.
//


import SwiftUI

struct WeatherResponse: Codable {
    let name: String
    let main: Main
    let weather: [Weather]
    let wind: Wind
    let visibility: Int
    let timezone: Int
}

struct Weather: Codable {
    let id: Int
    let main: String
    let description: String
    let icon: String
}

struct Wind: Codable {
    let speed: Double
    let deg: Int?
}
