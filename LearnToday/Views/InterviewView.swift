//
//  InterviewView.swift
//  LearnToday
//

import SwiftUI

// MARK: - Interview Practice

struct InterviewView: View {

    @AppStorage("interviewAnswers") private var savedAnswersData = Data()
    @AppStorage("interviewPracticed") private var practicedData = Data()
    @AppStorage("lastInterviewQuestion") private var lastQuestionIndex = 0

    @State private var questions: [InterviewQuestion] = []
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var currentIndex = 0
    @State private var answer = ""
    @State private var savedAnswers: [String: String] = [:]
    @State private var practicedIDs: Set<String> = []
    @State private var showTip = false

    private var currentQuestion: InterviewQuestion? {
        questions.indices.contains(currentIndex) ? questions[currentIndex] : nil
    }

    private var wordCount: Int {
        answer.split(whereSeparator: { $0.isWhitespace }).count
    }

    private var practicedCount: Int {
        questions.filter { practicedIDs.contains($0.id) }.count
    }

    private var isCurrentPracticed: Bool {
        guard let id = currentQuestion?.id else { return false }
        return practicedIDs.contains(id)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                if let errorMessage {
                    ContentUnavailableView(
                        "Unable to Load Interview Questions",
                        systemImage: "exclamationmark.triangle",
                        description: Text(errorMessage)
                    )
                } else if isLoading {
                    ProgressView("Loading interview questions...")
                } else if let question = currentQuestion {
                    questionContent(for: question)
                } else {
                    ContentUnavailableView(
                        "No Interview Questions",
                        systemImage: "text.bubble",
                        description: Text("Interview questions will appear here.")
                    )
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 24)
        }
        .background(LearnTodayTheme.background.ignoresSafeArea())
        .navigationTitle("Interview Practice")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()

                Button("Done") {
                    UIApplication.shared.sendAction(
                        #selector(UIResponder.resignFirstResponder),
                        to: nil,
                        from: nil,
                        for: nil
                    )
                }
                .tint(LearnTodayTheme.green)
            }
        }
        .task {
            loadQuestions()
        }
    }

    // MARK: - Question Content

    @ViewBuilder
    private func questionContent(for question: InterviewQuestion) -> some View {

        Text("Interview Practice")
            .font(.system(size: 32, weight: .semibold))
            .tracking(-1)
            .foregroundStyle(LearnTodayTheme.primaryText)

        HStack {
            Text("Question \(currentIndex + 1) of \(questions.count)")
                .font(.caption)
                .foregroundStyle(LearnTodayTheme.mutedText)

            Spacer()

            Text(question.suggestedLength)
                .font(.caption)
                .foregroundStyle(LearnTodayTheme.mutedText)
        }

        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("YOUR PROGRESS")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .tracking(1)
                    .foregroundStyle(LearnTodayTheme.mutedText)

                Spacer()

                Text("\(practicedCount)/\(questions.count)")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(LearnTodayTheme.green)
            }

            ProgressView(
                value: Double(practicedCount),
                total: Double(max(questions.count, 1))
            )
            .tint(LearnTodayTheme.green)
        }
        .padding(.vertical, 8)

        Text("QUESTION")
            .font(.caption)
            .fontWeight(.bold)
            .tracking(1.5)
            .foregroundStyle(LearnTodayTheme.blue)

        Text(question.question)
            .font(.title2)
            .fontWeight(.bold)
            .foregroundStyle(LearnTodayTheme.primaryText)
            .fixedSize(horizontal: false, vertical: true)

        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                showTip.toggle()
            }
        } label: {
            Label(
                showTip ? "Hide tip" : "Show tip",
                systemImage: "lightbulb"
            )
            .font(.subheadline)
            .fontWeight(.medium)
            .foregroundStyle(LearnTodayTheme.yellow)
        }
        .buttonStyle(.plain)

        if showTip {
            Text(question.tip)
                .font(.subheadline)
                .foregroundStyle(LearnTodayTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    LearnTodayTheme.cardBackground,
                    in: RoundedRectangle(cornerRadius: 14)
                )
        }

        Rectangle()
            .fill(LearnTodayTheme.divider)
            .frame(height: 1)

        TextEditor(text: $answer)
            .font(.body)
            .foregroundStyle(LearnTodayTheme.primaryText)
            .frame(minHeight: 200)
            .scrollContentBackground(.hidden)
            .background(Color.clear)
            .tint(LearnTodayTheme.green)
            .onChange(of: answer) {
                guard let id = currentQuestion?.id else { return }
                savedAnswers[id] = answer
                saveAnswers()
            }

        Rectangle()
            .fill(LearnTodayTheme.divider)
            .frame(height: 1)

        HStack {
            Text("WORD COUNT")
                .font(.caption)
                .tracking(1)
                .foregroundStyle(LearnTodayTheme.mutedText)

            Spacer()

            Text("\(wordCount)")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(LearnTodayTheme.green)
        }

        Button {
            togglePracticed(question.id)
        } label: {
            Label(
                isCurrentPracticed ? "Practiced" : "Mark as Practiced",
                systemImage: isCurrentPracticed ? "checkmark.circle.fill" : "checkmark.circle"
            )
            .fontWeight(.semibold)
            .frame(maxWidth: .infinity)
            .padding()
            .background(isCurrentPracticed ? LearnTodayTheme.cardBackground : LearnTodayTheme.green)
            .foregroundStyle(isCurrentPracticed ? LearnTodayTheme.green : .white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .disabled(
            !isCurrentPracticed
            && answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        )

        HStack {
            Button("Previous") {
                changeQuestion(to: currentIndex - 1)
            }
            .disabled(currentIndex == 0)

            Spacer()

            Button(
                currentIndex == questions.count - 1
                ? "Start Again"
                : "Next Question"
            ) {
                changeQuestion(
                    to: currentIndex == questions.count - 1
                    ? 0
                    : currentIndex + 1
                )
            }
        }
        .font(.subheadline)
        .fontWeight(.medium)
        .tint(LearnTodayTheme.green)
    }

    // MARK: - Actions

    private func loadQuestions() {
        do {
            questions = try InterviewQuestionLoader.load()
            savedAnswers = decode([String: String].self, from: savedAnswersData) ?? [:]
            practicedIDs = decode(Set<String>.self, from: practicedData) ?? []

            if !questions.isEmpty {
                currentIndex = min(max(lastQuestionIndex, 0), questions.count - 1)
                answer = savedAnswers[questions[currentIndex].id] ?? ""
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    private func changeQuestion(to index: Int) {
        guard questions.indices.contains(index) else { return }

        currentIndex = index
        lastQuestionIndex = index
        showTip = false
        answer = savedAnswers[questions[index].id] ?? ""
    }

    private func togglePracticed(_ id: String) {
        if practicedIDs.contains(id) {
            practicedIDs.remove(id)
        } else {
            practicedIDs.insert(id)
        }
        if let data = try? JSONEncoder().encode(practicedIDs) {
            practicedData = data
        }
    }

    private func saveAnswers() {
        if let data = try? JSONEncoder().encode(savedAnswers) {
            savedAnswersData = data
        }
    }

    private func decode<T: Decodable>(_ type: T.Type, from data: Data) -> T? {
        guard !data.isEmpty else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }
}

#Preview {
    NavigationStack {
        InterviewView()
    }
}
