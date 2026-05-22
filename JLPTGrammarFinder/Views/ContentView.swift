import SwiftUI
import PhotosUI

struct ContentView: View {
    @StateObject private var viewModel = AnalyzeViewModel()
    @State private var showCamera = false
    @State private var photoItem: PhotosPickerItem?
    @FocusState private var inputFocused: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    inputSection
                    levelSection
                    actionButtons

                    if let message = viewModel.errorMessage {
                        Label(message, systemImage: "exclamationmark.triangle")
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }

                    if let result = viewModel.result {
                        Divider().padding(.vertical, 4)
                        ResultView(result: result, targetLevel: viewModel.targetLevel)
                    }
                }
                .padding()
            }
            .navigationTitle("JLPT 文法偵測")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("清除", action: viewModel.clear)
                        .disabled(viewModel.inputText.isEmpty && viewModel.result == nil)
                }
            }
            .sheet(isPresented: $showCamera) {
                CameraPicker { image in
                    viewModel.recognizeText(from: image)
                }
                .ignoresSafeArea()
            }
            .onChange(of: photoItem) { _, newItem in
                guard let newItem else { return }
                Task {
                    if let data = try? await newItem.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        viewModel.recognizeText(from: image)
                    }
                    photoItem = nil
                }
            }
        }
    }

    private var inputSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("輸入或辨識日文句子")
                .font(.headline)
            ZStack(alignment: .topLeading) {
                if viewModel.inputText.isEmpty {
                    Text("例：明日までに宿題をしなければならない。")
                        .foregroundStyle(.tertiary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 10)
                }
                TextEditor(text: $viewModel.inputText)
                    .frame(minHeight: 110)
                    .focused($inputFocused)
                    .scrollContentBackground(.hidden)
            }
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 10))

            if viewModel.isProcessing {
                HStack(spacing: 8) {
                    ProgressView()
                    Text("辨識中…").font(.footnote).foregroundStyle(.secondary)
                }
            }
        }
    }

    private var levelSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("目標等級")
                .font(.headline)
            Picker("目標等級", selection: $viewModel.targetLevel) {
                ForEach(JLPTLevel.allCases) { level in
                    Text(level.displayName).tag(level)
                }
            }
            .pickerStyle(.segmented)
        }
    }

    private var actionButtons: some View {
        VStack(spacing: 10) {
            Button {
                inputFocused = false
                viewModel.analyze()
            } label: {
                Label("分析句子", systemImage: "sparkles.rectangle.stack")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(viewModel.inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

            HStack(spacing: 10) {
                PhotosPicker(selection: $photoItem, matching: .images) {
                    Label("從相簿", systemImage: "photo")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)

                if UIImagePickerController.isSourceTypeAvailable(.camera) {
                    Button {
                        showCamera = true
                    } label: {
                        Label("拍照辨識", systemImage: "camera")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
