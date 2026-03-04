//
//  AchievementBannerView.swift
//  Spezitracker
//
//  Created by Anthony on 04.03.26.
//

import SwiftUI

struct AchievementBannerView: View {
    let achievement: Achievement
    @Binding var isPresented: Bool
    
    var categoryColor: Color {
        switch achievement.category {
        case "tracking": return .blue
        case "reduction": return .green
        case "zero": return .mint
        case "streak": return .orange
        default: return .gray
        }
    }
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon mit Animation
            ZStack {
                Circle()
                    .fill(categoryColor.gradient)
                    .frame(width: 60, height: 60)
                
                Image(systemName: achievement.icon)
                    .font(.system(size: 28))
                    .foregroundStyle(.white)
            }
            .shadow(color: categoryColor.opacity(0.5), radius: 8, x: 0, y: 4)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("🏆 Achievement freigeschaltet!")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                Text(achievement.title)
                    .font(.headline.bold())
                
                Text(achievement.achievementDescription)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            Button {
                withAnimation {
                    isPresented = false
                }
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .foregroundStyle(.secondary)
                    .font(.title3)
            }
            .buttonStyle(.plain)
        }
        .padding()
        .background(
            .regularMaterial,
            in: RoundedRectangle(cornerRadius: 16)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(categoryColor.opacity(0.5), lineWidth: 2)
        )
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        .padding(.horizontal)
        .transition(.move(edge: .top).combined(with: .opacity))
    }
}

// MARK: - Achievement Banner Modifier
struct AchievementBannerModifier: ViewModifier {
    @Binding var achievement: Achievement?
    
    func body(content: Content) -> some View {
        ZStack(alignment: .top) {
            content
            
            if let achievement = achievement {
                AchievementBannerView(
                    achievement: achievement,
                    isPresented: Binding(
                        get: { self.achievement != nil },
                        set: { if !$0 { self.achievement = nil } }
                    )
                )
                .padding(.top, 16)
                .zIndex(999)
                .onAppear {
                    // Auto-dismiss nach 5 Sekunden
                    DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                        withAnimation {
                            self.achievement = nil
                        }
                    }
                }
            }
        }
    }
}

extension View {
    func achievementBanner(_ achievement: Binding<Achievement?>) -> some View {
        modifier(AchievementBannerModifier(achievement: achievement))
    }
}

#Preview {
    let testAchievement = Achievement(
        achievementId: "test",
        title: "Erster Spezi 🎉",
        achievementDescription: "Du hast deinen ersten Spezi getrackt!",
        icon: "cup.and.saucer.fill",
        category: "tracking"
    )
    testAchievement.unlock()
    
    return VStack {
        Spacer()
    }
    .achievementBanner(.constant(testAchievement))
}
