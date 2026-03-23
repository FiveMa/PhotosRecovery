//
//  SelectionCard.swift
//  PhotosRecovery
//
//  Created by FiveMa on 17/03/2026.
//

import SwiftUI

struct SelectionCard: View {
    let title: String
    let icon: String
    let url: URL?
    let action: () -> Void
    
    @State private var isHovered = false
    @State private var isPressed = false
    
    var body: some View {
        HStack(spacing: 20) {
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.accentColor.opacity(0.1))
                    .frame(width: 64, height: 64)
                
                Image(systemName: icon)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.accentColor)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                
                Text(url?.lastPathComponent ?? NSLocalizedString("none_selected", comment: ""))
                    .font(.system(size: 15, weight: .regular, design: .rounded))
                    .foregroundColor(url != nil ? .primary : .secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.accentColor.opacity(0.3))
        }
        .padding(.all, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            ZStack {
                if #available(macOS 12.0, *) {
                    Color.clear.background(.regularMaterial)
                } else {
                    Color(NSColor.windowBackgroundColor).opacity(0.8)
                }
            }
        )
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(isHovered ? Color.accentColor.opacity(0.5) : Color.gray.opacity(0.1), lineWidth: 2)
        )
        .contentShape(Rectangle())
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.2)) {
                isHovered = hovering
            }
        }
        .scaleEffect(isPressed ? 0.98 : (isHovered ? 1.01 : 1.0))
        .onTapGesture {
            isPressed = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isPressed = false
                action()
            }
        }
        .shadow(color: Color.black.opacity(isHovered ? 0.1 : 0.05), radius: isHovered ? 10 : 4, x: 0, y: isHovered ? 5 : 2)
    }
}
