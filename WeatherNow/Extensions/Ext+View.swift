//
//  Ext+View.swift
//  WeatherNow
//
//  Created by Omid Zaheri on 8/8/25.
//

import SwiftUI

extension View {
    func cardStyle() -> some View {
        self
            .padding()
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}
