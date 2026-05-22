import SwiftUI

struct ResultView: View {
    let result: AnalysisResult
    let targetLevel: JLPTLevel
    @StateObject private var speech = SpeechService.shared

    private var matchesTarget: Bool {
        result.matches.contains { $0.grammar.level == targetLevel }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            readingSection
            targetLevelBanner

            if result.isEmpty {
                ContentUnavailableView(
                    "找不到已收錄的文法",
                    systemImage: "magnifyingglass",
                    description: Text("這句話沒有比對到資料庫中的文法點，試試其他句子。")
                )
            } else {
                matchedGrammarSection
            }

            if !result.similarGrammar.isEmpty {
                similarGrammarSection
            }
            if !result.suggestedVocabulary.isEmpty {
                vocabSection(title: "延伸學習單字", items: result.suggestedVocabulary)
            }
            if !result.extractedVocabulary.isEmpty {
                vocabSection(title: "句中單字（含讀音）", items: result.extractedVocabulary)
            }
        }
    }

    // MARK: - 讀音

    private var readingSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("讀音").font(.headline)
            Text(result.reading)
                .font(.title3)
                .textSelection(.enabled)
            Button {
                speech.speak(result.sentence)
            } label: {
                Label(speech.isSpeaking ? "朗讀中…" : "朗讀句子", systemImage: "speaker.wave.2.fill")
            }
            .buttonStyle(.bordered)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - 目標等級判定

    private var targetLevelBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: matchesTarget ? "checkmark.seal.fill" : "info.circle.fill")
                .font(.title2)
                .foregroundStyle(matchesTarget ? .green : .orange)
            VStack(alignment: .leading, spacing: 2) {
                Text(matchesTarget
                     ? "這句話有使用 \(targetLevel.displayName) 等級的文法"
                     : "這句話沒有使用 \(targetLevel.displayName) 等級的文法")
                    .font(.subheadline.bold())
                if let highest = result.highestLevel {
                    Text("整句涵蓋的最高等級：\(highest.displayName)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
        }
        .padding()
        .background((matchesTarget ? Color.green : Color.orange).opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - 命中文法

    private var matchedGrammarSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("使用到的文法（\(result.matches.count)）").font(.headline)
            ForEach(result.matches) { match in
                GrammarCard(grammar: match.grammar, matchedText: match.matchedText)
            }
        }
    }

    private var similarGrammarSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("相似／易混淆文法").font(.headline)
            ForEach(result.similarGrammar) { grammar in
                GrammarCard(grammar: grammar, matchedText: nil)
            }
        }
    }

    private func vocabSection(title: String, items: [VocabItem]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.headline)
            ForEach(items) { item in
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.word).font(.body.bold())
                        if !item.reading.isEmpty {
                            Text(item.reading).font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    Spacer()
                    if !item.meaning.isEmpty {
                        Text(item.meaning).font(.subheadline).foregroundStyle(.secondary)
                    }
                    if let level = item.level {
                        LevelBadge(level: level)
                    }
                    Text(item.category.displayName)
                        .font(.caption2)
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(Color(.tertiarySystemBackground))
                        .clipShape(Capsule())
                    Button {
                        SpeechService.shared.speak(item.word)
                    } label: {
                        Image(systemName: "speaker.wave.2")
                    }
                    .buttonStyle(.borderless)
                }
                .padding(.vertical, 4)
                Divider()
            }
        }
    }
}

// MARK: - 子元件

struct GrammarCard: View {
    let grammar: GrammarPoint
    let matchedText: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(grammar.pattern).font(.title3.bold())
                Spacer()
                LevelBadge(level: grammar.level)
            }
            Text(grammar.meaning).font(.subheadline)
            Text("接續：\(grammar.structure)")
                .font(.caption)
                .foregroundStyle(.secondary)

            if let matchedText {
                Text("命中：「\(matchedText)」")
                    .font(.caption2)
                    .foregroundStyle(.green)
            }

            ForEach(grammar.examples, id: \.japanese) { example in
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(example.japanese).font(.subheadline)
                        Spacer()
                        Button {
                            SpeechService.shared.speak(example.japanese)
                        } label: {
                            Image(systemName: "speaker.wave.2")
                        }
                        .buttonStyle(.borderless)
                    }
                    Text(example.reading).font(.caption).foregroundStyle(.secondary)
                    Text(example.chinese).font(.caption).foregroundStyle(.secondary)
                }
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.tertiarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct LevelBadge: View {
    let level: JLPTLevel

    var body: some View {
        Text(level.displayName)
            .font(.caption.bold())
            .padding(.horizontal, 8).padding(.vertical, 3)
            .background(color.opacity(0.2))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }

    private var color: Color {
        switch level {
        case .n5: return .green
        case .n4: return .teal
        case .n3: return .blue
        case .n2: return .purple
        case .n1: return .red
        }
    }
}
