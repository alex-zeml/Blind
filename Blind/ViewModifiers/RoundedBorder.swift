//
//  RoundedBorder.swift
//  Blind
//
//  Created by Alex on 3/13/26.
//

import SwiftUI

struct RoundedBorder: ViewModifier {
    var color: Color
    var radius: CGFloat
    var lineWidth: CGFloat

    func body(content: Content) -> some View {
        content
            .clipShape(RoundedRectangle(cornerRadius: radius))
            .overlay(
                RoundedRectangle(cornerRadius: radius)
                    .stroke(color, lineWidth: lineWidth)
            )
    }
}

extension View {
    func roundedBorder(_ color: Color, radius: CGFloat = 8, lineWidth: CGFloat = 1) -> some View {
        modifier(RoundedBorder(color: color, radius: radius, lineWidth: lineWidth))
    }
}
