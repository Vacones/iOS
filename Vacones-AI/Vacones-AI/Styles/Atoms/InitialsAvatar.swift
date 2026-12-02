//
//  InitialsAvatar.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Avatar circular con las iniciales del usuario.
struct InitialsAvatar: View {
    private typealias CT = ColorTokens

    var name: String
    var size: CGFloat = 36

    private var initials: String {
        name.split(separator: " ")
            .prefix(2)
            .compactMap { $0.first.map(String.init) }
            .joined()
            .uppercased()
    }

    var body: some View {
        Text(initials.isEmpty ? "?" : initials)
            .font(.system(size: size * 0.38, weight: .bold))
            .foregroundStyle(CT.textBrandStrong)
            .frame(width: size, height: size)
            .background(CT.surfaceInfo, in: Circle())
            .overlay(Circle().stroke(CT.textBrandStrong.opacity(0.2), lineWidth: 2))
    }
}

#Preview {
    InitialsAvatar(name: "Carlos Mendoza", size: 72)
}
