//
//  SwiftLessonView.swift
//  LearnToday
//
//  Created by Eline Tagsip on 11/16/26.
//

import SwiftUI

// MARK: - Swift Lesson View

struct SwiftLessonView: View {

    let topic: SwiftTopic

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 26) {

                VStack(alignment: .leading, spacing: 10) {
                    Text("SWIFT LESSON")
                        .font(.caption)
                        .fontWeight(.bold)
                        .tracking(1.5)
                        .foregroundStyle(LearnTodayTheme.blue)

                    Text(topic.title)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundStyle(LearnTodayTheme.primaryText)

                    Text(topic.lesson)
                        .font(.body)
                        .foregroundStyle(LearnTodayTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }

                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Image(systemName: "chevron.left.forwardslash.chevron.right")
                            .foregroundStyle(LearnTodayTheme.blue)

                        Text("CODE EXAMPLE")
                            .font(.caption)
                            .fontWeight(.bold)
                            .tracking(1.2)
                            .foregroundStyle(LearnTodayTheme.primaryText)

                        Spacer()

                        Text("SWIFT")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundStyle(LearnTodayTheme.blue)
                    }

                    Text(topic.example)
                        .font(.system(.body, design: .monospaced))
                        .foregroundStyle(LearnTodayTheme.primaryText)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(18)
                        .background(LearnTodayTheme.cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }

                if !topic.questions.isEmpty {
                    NavigationLink {
                        QuizView(
                            title: topic.title,
                            questions: topic.questions
                        )
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "checkmark.circle.fill")

                            Text("Take Quiz")
                                .fontWeight(.semibold)

                            Spacer()

                            Image(systemName: "arrow.right")
                        }
                        .font(.body)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 17)
                        .background(LearnTodayTheme.blue)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(24)
        }
        .background(LearnTodayTheme.background.ignoresSafeArea())
        .navigationTitle("Lesson")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        SwiftLessonView(
            topic: SwiftTopic(
                title: "Variables and Constants",
                subtitle: "Understand var and let",
                icon: "shippingbox",
                lesson: "Variables store values that can change.",
                example: "var name = \"Swift\"",
                questions: []
            )
        )
    }
}
