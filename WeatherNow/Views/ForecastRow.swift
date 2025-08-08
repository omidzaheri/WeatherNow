//
//  ForecastRow.swift
//  WeatherNow
//
//  Created by Omid Zaheri on 8/8/25.
//


import SwiftUI

struct ForecastRow: View {
    let item: ForecastItem
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        return formatter
    }
    
    var body: some View {
        HStack {
            Text(dateFormatter.string(from: Date(timeIntervalSince1970: TimeInterval(item.dt))))
                .font(.headline)
                .foregroundColor(.white)
                .frame(minWidth: 80, alignment: .leading)
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(item.weather.first?.description.capitalized ?? "")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
                
                HStack(spacing: 8) {
                    Text("\(Int(item.main.tempMax))°")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                    
                    Text("\(Int(item.main.tempMin))°")
                        .font(.headline)
                        .foregroundColor(.white.opacity(0.6))
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }
}
