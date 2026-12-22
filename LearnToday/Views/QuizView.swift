//
//  QuizView.swift
//  LearnToday
//
//  Created by Eline Tagsip on 11/15/26.
//

import SwiftUI

struct QuizQuestion: Decodable {
    let question: String
    let answer: String
    let explanation: String
    /// When present, the question is answered by picking a choice
    /// instead of typing.
    var choices: [String]? = nil
}

struct QuizView: View {

    let title: String
    let questions: [QuizQuestion]
    var onCompletion: (() -> Void)? = nil

    @State private var currentIndex = 0
    @State private var answer = ""
    @State private var answers: [String] = []
    @State private var showFeedback = false
    @State private var showResults = false

    private let backgroundColor = LearnTodayTheme.background
    private let cardColor = LearnTodayTheme.cardBackground
    private let primaryText = LearnTodayTheme.primaryText
    private let secondaryText = LearnTodayTheme.secondaryText
    private let blueColor = LearnTodayTheme.blue
    private let greenColor = LearnTodayTheme.green
    private let yellowColor = LearnTodayTheme.yellow
    private let coralColor = LearnTodayTheme.coral

    private var currentQuestion: QuizQuestion {
        questions[currentIndex]
    }

    private var isCorrect: Bool {
        answer.trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased() == currentQuestion.answer.lowercased()
    }

    private var score: Int {
        answers.indices.filter {
            answers[$0].trimmingCharacters(in: .whitespacesAndNewlines)
                .lowercased() == questions[$0].answer.lowercased()
        }.count
    }

    var body: some View {
        ZStack {
            backgroundColor
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 28) {
                if showResults {
                    resultsView
                } else {
                    questionView
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 24)
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Question View

    private var questionView: some View {
        VStack(alignment: .leading, spacing: 0) {

            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("YOUR PROGRESS")
                        .font(.caption)
                        .fontWeight(.bold)
                        .tracking(1.5)
                        .foregroundStyle(secondaryText)

                    Spacer()

                    Text("\(currentIndex + 1) / \(questions.count)")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(greenColor)
                }

                ProgressView(
                    value: Double(currentIndex + 1),
                    total: Double(questions.count)
                )
                .tint(greenColor)
            }
            .padding(.bottom, 28)

            VStack(alignment: .leading, spacing: 22) {
                Text("QUESTION \(currentIndex + 1)")
                    .font(.caption)
                    .fontWeight(.bold)
                    .tracking(1.5)
                    .foregroundStyle(blueColor)

                Text(currentQuestion.question)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(primaryText)
                    .fixedSize(horizontal: false, vertical: true)

                if let choices = currentQuestion.choices, !choices.isEmpty {
                    choiceList(choices)
                } else {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("YOUR ANSWER")
                            .font(.caption)
                            .fontWeight(.bold)
                            .tracking(1)
                            .foregroundStyle(secondaryText)

                        TextField(
                            "Type your answer here...",
                            text: $answer,
                            axis: .vertical
                        )
                        .font(.body)
                        .foregroundStyle(primaryText)
                        .lineLimit(3...5)
                        .tint(blueColor)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .disabled(showFeedback)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        cardColor,
                        in: RoundedRectangle(cornerRadius: 14)
                    )
                }

                if showFeedback {
                    VStack(alignment: .leading, spacing: 14) {

                        HStack(spacing: 8) {
                            Image(systemName: isCorrect
                                  ? "checkmark.circle.fill"
                                  : "xmark.circle.fill")

                            Text(isCorrect ? "Correct!" : "Not quite!")
                                .fontWeight(.semibold)
                        }
                        .foregroundStyle(isCorrect ? greenColor : coralColor)

                        if !isCorrect {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("CORRECT ANSWER")
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .tracking(1)
                                    .foregroundStyle(yellowColor)

                                Text(currentQuestion.answer)
                                    .fontWeight(.semibold)
                                    .foregroundStyle(primaryText)
                            }
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("EXPLANATION")
                                .font(.caption)
                                .fontWeight(.bold)
                                .tracking(1)
                                .foregroundStyle(secondaryText)

                            Text(currentQuestion.explanation)
                                .font(.subheadline)
                                .foregroundStyle(secondaryText)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(.top, 8)
                }
            }
            .padding(.top, 28)

            Spacer(minLength: 32)

            if showFeedback {
                Button(currentIndex == questions.count - 1
                       ? "See Results"
                       : "Next Question") {
                    nextQuestion()
                }
                .buttonStyle(.borderedProminent)
                .tint(blueColor)
                .foregroundStyle(.white)
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)

            } else {
                Button("Check Answer") {
                    answers.append(answer)
                    showFeedback = true
                }
                .buttonStyle(.borderedProminent)
                .tint(blueColor)
                .foregroundStyle(.white)
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
                .disabled(answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
    }

    // MARK: - Multiple Choice

    private func choiceList(_ choices: [String]) -> some View {
        VStack(spacing: 10) {
            ForEach(choices, id: \.self) { choice in
                Button {
                    answer = choice
                } label: {
                    HStack(spacing: 12) {
                        Text(choice)
                            .font(.body)
                            .fontWeight(.medium)
                            .multilineTextAlignment(.leading)

                        Spacer()

                        Image(systemName: choiceIcon(for: choice))
                    }
                    .foregroundStyle(choiceColor(for: choice))
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        cardColor,
                        in: RoundedRectangle(cornerRadius: 14)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(
                                choiceColor(for: choice),
                                lineWidth: isEmphasized(choice) ? 1.5 : 0
                            )
                    )
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(showFeedback)
            }
        }
    }

    private func isCorrectChoice(_ choice: String) -> Bool {
        choice.lowercased() == currentQuestion.answer.lowercased()
    }

    private func isEmphasized(_ choice: String) -> Bool {
        choice == answer || (showFeedback && isCorrectChoice(choice))
    }

    private func choiceColor(for choice: String) -> Color {
        if showFeedback {
            if isCorrectChoice(choice) { return greenColor }
            if choice == answer { return coralColor }
            return secondaryText
        }
        return choice == answer ? blueColor : primaryText
    }

    private func choiceIcon(for choice: String) -> String {
        if showFeedback {
            if isCorrectChoice(choice) { return "checkmark.circle.fill" }
            if choice == answer { return "xmark.circle.fill" }
            return "circle"
        }
        return choice == answer ? "largecircle.fill.circle" : "circle"
    }

    // MARK: - Results View

    private var resultsView: some View {
        VStack(alignment: .leading, spacing: 0) {

            Spacer()

            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 48))
                .foregroundStyle(greenColor)
                .padding(.bottom, 24)

            Text("Quiz Completed!")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundStyle(primaryText)
                .padding(.bottom, 8)

            Text("You've finished all the questions.")
                .font(.subheadline)
                .foregroundStyle(secondaryText)
                .padding(.bottom, 36)

            VStack(alignment: .leading, spacing: 12) {
                Text("YOUR SCORE")
                    .font(.caption)
                    .fontWeight(.bold)
                    .tracking(1.5)
                    .foregroundStyle(secondaryText)

                Text("\(score)/\(questions.count)")
                    .font(.system(size: 58, weight: .bold))
                    .foregroundStyle(greenColor)

                Text(score == questions.count
                     ? "Perfect score! Great job!"
                     : "Keep practicing. You're making progress!")
                    .font(.subheadline)
                    .foregroundStyle(score == questions.count ? greenColor : yellowColor)
            }
            .padding(.vertical, 28)

            Button("Try Again") {
                restartQuiz()
            }
            .buttonStyle(.borderedProminent)
            .tint(blueColor)
            .foregroundStyle(.white)
            .fontWeight(.semibold)
            .frame(maxWidth: .infinity)
            .padding(.top, 28)

            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Actions

    private func nextQuestion() {
        if currentIndex + 1 < questions.count {
            currentIndex += 1
            answer = ""
            showFeedback = false
        } else {
            showResults = true
            onCompletion?()
        }
    }

    private func restartQuiz() {
        currentIndex = 0
        answer = ""
        answers = []
        showFeedback = false
        showResults = false
    }
}
