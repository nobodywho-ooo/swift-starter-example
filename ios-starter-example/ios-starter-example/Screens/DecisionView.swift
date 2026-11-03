import NobodyWho
import SwiftUI

private let defaultDiaryEntry =
    "What a lovely Saturday! Went for a long bike ride along the river with "
        + "Sam, then we had a picnic in the park and the sun came out just in time. "
        + "Finished the evening baking a lemon cake with mum."

private let topicCriteria: OrderedFields<JSONValue> = [
    "work": .string("job, colleagues, deadlines, career"),
    "relationships": .string("family, friends, partner"),
    "health": .string("sleep, exercise, food, illness"),
    "leisure": .string("hobbies, travel, going out"),
]

private let moodCriteria = ["bad", "okay", "great"]

private struct DecisionResult {
    var topics: [String: Double]
    var stressed: Double
    var moodScore: Double
    var duration: Duration
}

struct DecisionView: View {
    private var aiService = AiService.shared

    var body: some View {
        ModelLoadingContainer(
            state: aiService.decisionState,
            load: { await aiService.loadDecision() }
        ) {
            DecisionContent()
        }
        .navigationTitle("Decision")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct DecisionContent: View {
    private var aiService = AiService.shared
    @State private var diaryEntry = defaultDiaryEntry
    @State private var isProcessing = false
    @State private var result: DecisionResult?
    @State private var hasResults = false
    @State private var errorMessage: String?

    init(result: DecisionResult? = nil) {
        _result = State(initialValue: result)
        _hasResults = State(initialValue: result != nil)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("This example simulates a diary app.")
                    .foregroundStyle(.secondary)

                sectionTitle("Diary entry")
                TextField("Write an entry...", text: $diaryEntry, axis: .vertical)
                    .lineLimit(3 ... 8)
                    .padding(12)
                    .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
                    .disabled(isProcessing)

                ZStack {
                    Button(hasResults ? "Get insights again" : "Get insights") {
                        Task { await classify() }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(diaryEntry.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .opacity(isProcessing ? 0 : 1)

                    if isProcessing {
                        ProgressView()
                    }
                }
                .frame(maxWidth: .infinity)

                if let errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }

                sectionTitle("What is the entry about?")
                PillGroup(options: topicCriteria.entries.map { topic, _ in
                    PillOption(label: topic, probability: result?.topics[topic])
                })

                sectionTitle("Is the user stressed?")
                PillGroup(options: [
                    PillOption(label: "yes", probability: result?.stressed),
                    PillOption(label: "no", probability: result.map { 1 - $0.stressed }),
                ])

                sectionTitle("Mood")
                ScoreAxis(levels: moodCriteria, score: result?.moodScore)

                if let result {
                    let seconds = Double(result.duration.components.seconds)
                        + Double(result.duration.components.attoseconds) / 1e18
                    Text("Decided in \(seconds, format: .number.precision(.fractionLength(2))) s")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
        }
        .padding(.vertical, 12)
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.title3)
            .bold()
            .padding(.top, 12)
    }

    private func classify() async {
        guard let decision = aiService.decision else { return }

        result = nil
        errorMessage = nil
        isProcessing = true
        defer { isProcessing = false }

        do {
            let start = ContinuousClock.now
            let response = try await decision.decide(
                state: .object(["message": .string("Diary entry: \(diaryEntry)")]),
                questions: [
                    "topics": .choice(
                        instructions: .string("Choose the main topic of this diary entry"),
                        criteria: topicCriteria
                    ),
                    "stressed": .noul(instructions: .string("Does the writer sound stressed?")),
                    "mood": .score(
                        instructions: .string("How is the writer's overall mood?"),
                        criteria: moodCriteria.map { .string($0) }
                    ),
                ]
            )

            let duration = start.duration(to: .now)

            guard case let .choice(_, topics, _) = response.answers["topics"],
                  case let .noul(stressed) = response.answers["stressed"],
                  case let .score(moodScore, _, _, _) = response.answers["mood"]
            else {
                throw DecisionDecodingError.malformedResponse
            }

            result = DecisionResult(
                topics: topics,
                stressed: stressed,
                moodScore: moodScore,
                duration: duration
            )
            hasResults = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview("Empty") {
    NavigationStack {
        DecisionContent()
            .navigationTitle("Decision")
    }
}

#Preview("With results") {
    NavigationStack {
        DecisionContent(result: DecisionResult(
            topics: ["work": 0.02, "relationships": 0.31, "health": 0.05, "leisure": 0.62],
            stressed: 0.04,
            moodScore: 1.91,
            duration: .milliseconds(840)
        ))
        .navigationTitle("Decision")
    }
}
