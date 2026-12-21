//
//  ContentView.swift
//  LearnToday
//
//  Created by Eline Tagsip on 11/15/26.
//

import SwiftUI

// MARK: - Home

struct ContentView: View {

    @AppStorage("appAppearance") private var appAppearance = "System"
    @State private var showAppearanceSettings = false
    @State private var featuredTerm: TechnicalVocabularyTerm?
    @Environment(\.scenePhase) private var scenePhase

    private var selectedColorScheme: ColorScheme? {
        switch appAppearance {
        case "Light": return .light
        case "Dark": return .dark
        default: return nil
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 36) {

                    Text("What do you want to learn?")
                        .font(.system(size: 32, weight: .semibold))
                        .tracking(-1)
                        .foregroundStyle(LearnTodayTheme.primaryText)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 28)

                    VStack(spacing: 0) {
                        NavigationLink(destination: EnglishView()) {
                            learningRow(
                                title: "English",
                                subtitle: "Vocabulary, grammar & writing"
                            )
                        }
                        .buttonStyle(.plain)

                        NavigationLink(destination: SwiftView()) {
                            learningRow(
                                title: "Swift",
                                subtitle: "Programming & technical concepts"
                            )
                        }
                        .buttonStyle(.plain)
                    }

                    if let term = featuredTerm {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("DID YOU KNOW?")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .tracking(1)
                                .foregroundStyle(LearnTodayTheme.mutedText)

                            NavigationLink(destination: TechnicalVocabularyView()) {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text(term.word)
                                        .font(.system(size: 26, weight: .semibold))
                                        .tracking(-0.5)
                                        .foregroundStyle(LearnTodayTheme.primaryText)

                                    Text(term.meaning)
                                        .font(.subheadline)
                                        .foregroundStyle(LearnTodayTheme.secondaryText)
                                        .multilineTextAlignment(.leading)

                                    HStack {
                                        Spacer()
                                        Image(systemName: "arrow.up.right")
                                            .font(.footnote)
                                            .foregroundStyle(LearnTodayTheme.green)
                                    }
                                }
                                .padding(.vertical, 16)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .overlay(alignment: .top) {
                                    Rectangle()
                                        .fill(LearnTodayTheme.divider)
                                        .frame(height: 1)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
            .background(LearnTodayTheme.background.ignoresSafeArea())
            .navigationTitle("LearnToday")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAppearanceSettings = true
                    } label: {
                        Image(systemName: "ellipsis")
                            .foregroundStyle(LearnTodayTheme.primaryText)
                    }
                }
            }
            .sheet(isPresented: $showAppearanceSettings) {
                NavigationStack {
                    VStack(alignment: .leading, spacing: 24) {
                        Text("Appearance")
                            .font(.title2.weight(.semibold))
                            .foregroundStyle(LearnTodayTheme.primaryText)

                        Picker("Appearance", selection: $appAppearance) {
                            Text("System").tag("System")
                            Text("Light").tag("Light")
                            Text("Dark").tag("Dark")
                        }
                        .pickerStyle(.segmented)

                        Spacer()
                    }
                    .padding(24)
                    .background(LearnTodayTheme.background.ignoresSafeArea())
                    .navigationTitle("Settings")
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Done") {
                                showAppearanceSettings = false
                            }
                        }
                    }
                }
                .presentationDetents([.medium])
            }
            .task {
                refreshFeaturedTerm()
            }
            .onChange(of: scenePhase) {
                // Pick up the new day's term when the app comes back
                // to the foreground after midnight.
                if scenePhase == .active {
                    refreshFeaturedTerm()
                }
            }
        }
        .preferredColorScheme(selectedColorScheme)
    }

    // MARK: - Term of the Day

    private func refreshFeaturedTerm() {
        let terms = TechnicalVocabularyLoader.load()
        featuredTerm = TechnicalVocabularyLoader.termOfTheDay(from: terms)
    }

    // MARK: - Learning Row

    private func learningRow(
        title: String,
        subtitle: String
    ) -> some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 5) {
                    Text(title)
                        .font(.system(size: 22, weight: .medium))
                        .foregroundStyle(LearnTodayTheme.primaryText)

                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(LearnTodayTheme.mutedText)
                }

                Spacer()

                Image(systemName: "arrow.up.right")
                    .font(.footnote)
                    .foregroundStyle(LearnTodayTheme.green)
            }
            .padding(.vertical, 22)

            Rectangle()
                .fill(LearnTodayTheme.divider)
                .frame(height: 1)
        }
        .contentShape(Rectangle())
    }
}

// MARK: - English Learning

struct EnglishView: View {

    @AppStorage("grammarQuizCompleted")
    private var grammarQuizCompleted = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 30) {

                Text("English")
                    .font(.system(size: 32, weight: .semibold))
                    .tracking(-1)
                    .foregroundStyle(LearnTodayTheme.primaryText)
                    .padding(.top, 24)

                VStack(spacing: 0) {

                    NavigationLink(destination: VocabularyView()) {
                        englishRow(
                            title: "Vocabulary",
                            subtitle: "Learn new words"
                        )
                    }
                    .buttonStyle(.plain)

                    NavigationLink(destination: GrammarView()) {
                        englishRow(
                            title: "Grammar",
                            subtitle: "Practice sentence structure",
                            isCompleted: grammarQuizCompleted
                        )
                    }
                    .buttonStyle(.plain)

                    NavigationLink(destination: WritingPracticeView()) {
                        englishRow(
                            title: "Writing",
                            subtitle: "Practice expressing your thoughts"
                        )
                    }
                    .buttonStyle(.plain)

                    NavigationLink(destination: InterviewView()) {
                        englishRow(
                            title: "Interview Practice",
                            subtitle: "Practice common interview questions"
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
        .background(LearnTodayTheme.background.ignoresSafeArea())
        .navigationTitle("English")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - English Row

    private func englishRow(
        title: String,
        subtitle: String,
        isCompleted: Bool = false
    ) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(title)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(LearnTodayTheme.primaryText)

                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(LearnTodayTheme.mutedText)
                }

                Spacer()

                if isCompleted {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(LearnTodayTheme.green)
                } else {
                    Image(systemName: "arrow.up.right")
                        .font(.footnote)
                        .foregroundStyle(LearnTodayTheme.green)
                }
            }
            .padding(.vertical, 22)

            Rectangle()
                .fill(LearnTodayTheme.divider)
                .frame(height: 1)
        }
        .contentShape(Rectangle())
    }
}


// MARK: - Reusable Lesson Row

func lessonCard(
    emoji: String,
    title: String,
    description: String,
    color: Color = LearnTodayTheme.blue,
    isCompleted: Bool = false
) -> some View {
    HStack(spacing: 16) {
        Text(emoji)
            .font(.system(size: 26))
            .frame(width: 36)

        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.headline)
                .foregroundStyle(LearnTodayTheme.primaryText)

            Text(description)
                .font(.subheadline)
                .foregroundStyle(LearnTodayTheme.mutedText)
                .multilineTextAlignment(.leading)
        }

        Spacer(minLength: 8)

        if isCompleted {
            Image(systemName: "checkmark.circle.fill")
                .font(.title3)
                .foregroundStyle(LearnTodayTheme.green)
        } else {
            Image(systemName: "chevron.right")
                .font(.caption.weight(.medium))
                .foregroundStyle(color)
        }
    }
    .padding(.vertical, 20)
    .frame(maxWidth: .infinity, alignment: .leading)
    .overlay(alignment: .bottom) {
        Rectangle()
            .fill(LearnTodayTheme.divider)
            .frame(height: 1)
    }
    .contentShape(Rectangle())
}

// MARK: - Interview Practice

struct WritingPracticeView: View {

    @AppStorage("writingAnswers") private var savedAnswersData = Data()
    @AppStorage("lastWritingPrompt") private var lastWritingPrompt = 0
    @AppStorage("writingSubmitted") private var submittedAnswersData = Data()

    @State private var answer = ""
    @State private var prompts: [WritingPrompt] = []
    @State private var errorMessage: String?
    @State private var currentIndex = 0
    @State private var isSubmitted = false
    @State private var savedAnswers: [Int: String] = [:]
    @State private var submittedAnswers: [Int: Bool] = [:]
    @State private var showResetConfirmation = false

    private var wordCount: Int {
        answer.split(whereSeparator: { $0.isWhitespace }).count
    }
    
    private var completedPromptCount: Int {
        submittedAnswers.filter {
            prompts.indices.contains($0.key) && $0.value
        }.count
    }

    private var currentPrompt: WritingPrompt? {
        guard prompts.indices.contains(currentIndex) else {
            return nil
        }
        return prompts[currentIndex]
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {

                if let errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)

                } else if let prompt = currentPrompt {

                    Text("Writing Practice")
                        .font(.system(size: 32, weight: .semibold))
                        .tracking(-1)
                        .foregroundStyle(LearnTodayTheme.primaryText)

                    HStack {
                        Text("Prompt \(currentIndex + 1) of \(prompts.count)")
                            .font(.caption)
                            .foregroundStyle(LearnTodayTheme.mutedText)

                        Spacer()

                        Text(prompt.suggestedLength)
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

                            Text("\(completedPromptCount)/\(prompts.count)")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundStyle(LearnTodayTheme.green)
                        }

                        ProgressView(
                            value: Double(completedPromptCount),
                            total: Double(prompts.count)
                        )
                        .tint(LearnTodayTheme.green)

                        Text("\(completedPromptCount) completed · \(prompts.count - completedPromptCount) remaining")
                            .font(.caption)
                            .foregroundStyle(LearnTodayTheme.mutedText)
                    }
                    .padding(.vertical, 8)

                    Text(prompt.prompt)
                        .font(.body)
                        .foregroundStyle(LearnTodayTheme.primaryText)
                        .fixedSize(horizontal: false, vertical: true)

                    Rectangle()
                        .fill(LearnTodayTheme.divider)
                        .frame(height: 1)

                    TextEditor(text: $answer)
                        .font(.body)
                        .foregroundStyle(LearnTodayTheme.primaryText)
                        .frame(minHeight: 230)
                        .scrollContentBackground(.hidden)
                        .background(Color.clear)
                        .tint(LearnTodayTheme.green)
                        .disabled(isSubmitted)
                        .onChange(of: answer) {
                            savedAnswers[currentIndex] = answer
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

                    if isSubmitted {
                        Text("Your response is complete.")
                            .font(.subheadline)
                            .foregroundStyle(LearnTodayTheme.green)
                    }

                    Button {
                        isSubmitted = true
                        submittedAnswers[currentIndex] = true
                        saveSubmittedAnswers()
                    } label: {
                        Text(isSubmitted ? "Submitted" : "Finish Writing")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(LearnTodayTheme.green)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .disabled(
                        answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                        || isSubmitted
                    )

                    Button(role: .destructive) {
                        showResetConfirmation = true
                    } label: {
                        Label(
                            "Reset Answer",
                            systemImage: "arrow.counterclockwise"
                        )
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                    }
                    .disabled(answer.isEmpty && !isSubmitted)
                    .alert(
                        "Reset Answer?",
                        isPresented: $showResetConfirmation
                    ) {
                        Button("Cancel", role: .cancel) { }

                        Button("Reset", role: .destructive) {
                            resetAnswer()
                        }
                    } message: {
                        Text("This will permanently clear your saved answer for this prompt.")
                    }

                    HStack {
                        Button("Previous") {
                            changePrompt(to: currentIndex - 1)
                        }
                        .disabled(currentIndex == 0)

                        Spacer()

                        Button(
                            currentIndex == prompts.count - 1
                            ? "Start Again"
                            : "Next Prompt"
                        ) {
                            changePrompt(
                                to: currentIndex == prompts.count - 1
                                ? 0
                                : currentIndex + 1
                            )
                        }
                    }
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .tint(LearnTodayTheme.green)

                } else {
                    ProgressView("Loading writing prompt...")
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 24)
        }
        .background(LearnTodayTheme.background.ignoresSafeArea())
        .navigationTitle("Writing Practice")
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
            do {
                prompts = try WritingPromptLoader.load()
                loadAnswers()
                loadSubmittedAnswers()

                if !prompts.isEmpty {
                    currentIndex = min(
                        max(lastWritingPrompt, 0),
                        prompts.count - 1
                    )

                    answer = savedAnswers[currentIndex] ?? ""
                    isSubmitted = submittedAnswers[currentIndex] ?? false
                }
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    // MARK: - Change Prompt

    private func changePrompt(to index: Int) {
        guard prompts.indices.contains(index) else { return }

        savedAnswers[currentIndex] = answer
        saveAnswers()

        currentIndex = index
        lastWritingPrompt = index

        answer = savedAnswers[index] ?? ""
        isSubmitted = submittedAnswers[index] ?? false
    }

    // MARK: - Reset Answer

    private func resetAnswer() {
        answer = ""

        savedAnswers.removeValue(forKey: currentIndex)
        submittedAnswers.removeValue(forKey: currentIndex)

        isSubmitted = false

        saveAnswers()
        saveSubmittedAnswers()
    }

    // MARK: - Save Answers

    private func saveAnswers() {
        if let data = try? JSONEncoder().encode(savedAnswers) {
            savedAnswersData = data
        }
    }

    // MARK: - Load Answers

    private func loadAnswers() {
        if let decoded = try? JSONDecoder().decode(
            [Int: String].self,
            from: savedAnswersData
        ) {
            savedAnswers = decoded
        }
    }
    
    // MARK: - Save Submission Status

    private func saveSubmittedAnswers() {
        if let data = try? JSONEncoder().encode(submittedAnswers) {
            submittedAnswersData = data
        }
    }

    // MARK: - Load Submission Status

    private func loadSubmittedAnswers() {
        if let decoded = try? JSONDecoder().decode(
            [Int: Bool].self,
            from: submittedAnswersData
        ) {
            submittedAnswers = decoded
        }
    }
}

// MARK: - Swift Topic Placeholder

struct SwiftTopicView: View {

    let title: String

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text(title)
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundStyle(LearnTodayTheme.primaryText)

            Text("Your lessons will be available here.")
                .foregroundStyle(LearnTodayTheme.mutedText)

            Spacer()
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(LearnTodayTheme.background.ignoresSafeArea())
        .navigationTitle(title)
    }
}

// MARK: - Technical Vocabulary

struct TechnicalVocabularyView: View {

    @State private var terms: [TechnicalVocabularyTerm] = []
    @State private var index = 0
    @State private var isLoading = true

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 26) {

                if isLoading {
                    ProgressView("Loading technical vocabulary...")

                } else if terms.isEmpty {
                    Text("No technical vocabulary available.")
                        .foregroundStyle(LearnTodayTheme.mutedText)

                } else {

                    Text("TECHNICAL VOCABULARY")
                        .font(.caption)
                        .fontWeight(.bold)
                        .tracking(1.5)
                        .foregroundStyle(LearnTodayTheme.green)

                    Text(terms[index].word)
                        .font(.system(size: 34, weight: .bold))
                        .foregroundStyle(LearnTodayTheme.primaryText)

                    VStack(alignment: .leading, spacing: 10) {
                        Text("MEANING")
                            .font(.caption)
                            .fontWeight(.bold)
                            .tracking(1)
                            .foregroundStyle(LearnTodayTheme.blue)

                        Text(terms[index].meaning)
                            .foregroundStyle(LearnTodayTheme.secondaryText)
                    }

                    Rectangle()
                        .fill(LearnTodayTheme.divider)
                        .frame(height: 1)

                    VStack(alignment: .leading, spacing: 10) {
                        Text("SWIFT EXAMPLE")
                            .font(.caption)
                            .fontWeight(.bold)
                            .tracking(1)
                            .foregroundStyle(LearnTodayTheme.yellow)

                        Text(terms[index].example)
                            .foregroundStyle(LearnTodayTheme.secondaryText)
                    }

                    Rectangle()
                        .fill(LearnTodayTheme.divider)
                        .frame(height: 1)

                    VStack(alignment: .leading, spacing: 10) {
                        Text("HOW TO USE IT IN AN EXPLANATION")
                            .font(.caption)
                            .fontWeight(.bold)
                            .tracking(1)
                            .foregroundStyle(LearnTodayTheme.green)

                        Text(terms[index].usage)
                            .foregroundStyle(LearnTodayTheme.secondaryText)
                    }

                    Button {
                        index = (index + 1) % terms.count
                    } label: {
                        HStack {
                            Text("Next Term")
                            Spacer()
                            Image(systemName: "arrow.right")
                        }
                        .fontWeight(.semibold)
                        .foregroundStyle(LearnTodayTheme.green)
                        .padding(.vertical, 16)
                        .overlay(alignment: .top) {
                            Rectangle()
                                .fill(LearnTodayTheme.divider)
                                .frame(height: 1)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 24)
        }
        .background(LearnTodayTheme.background.ignoresSafeArea())
        .navigationTitle("Technical Vocabulary")
        .task {
            terms = TechnicalVocabularyLoader.load()
            isLoading = false
        }
    }
}

#Preview {
    ContentView()
}
