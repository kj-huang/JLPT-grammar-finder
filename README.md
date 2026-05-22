# JLPT 文法偵測 App (JLPTGrammarFinder)

一個 iOS App：輸入或用相機 OCR 辨識日文句子後，比對句子用到哪些 JLPT 文法、
判斷是否符合指定等級，並延伸列出相似文法、值得學習的考試／日常單字，以及整句的假名讀音與朗讀。

## 功能

- **輸入 / OCR**：手動輸入，或用相機拍照／相簿選圖，透過 Apple Vision（裝置端）辨識日文。
- **文法比對**：以本地規則庫（`Resources/grammar.json`）比對句中使用到的文法點。
- **等級判定**：選擇目標等級（N5–N1），顯示句子是否使用該等級文法，以及整句最高等級。
- **相似文法**：列出與命中文法相關／易混淆的文法點。
- **單字學習**：擷取句中單字（含讀音），並建議延伸的考試／日常單字。
- **讀音與朗讀**：整句轉假名讀音，並可用系統語音（ja-JP）朗讀句子、例句與單字。

## 技術架構

- SwiftUI（iOS 17+），App 生命週期。
- 全程裝置端、離線運作，無需後端或 API 金鑰。
- `Vision`：日文 OCR。
- `CFStringTokenizer` + `CFStringTransform`：斷詞與漢字→假名讀音轉寫。
- `AVSpeechSynthesizer`：日文朗讀。

## 專案結構

```
JLPTGrammarFinder/
  JLPTGrammarFinderApp.swift     App 進入點
  Models/Models.swift            資料模型（等級、文法、單字、分析結果）
  Services/
    GrammarDatabase.swift        載入 grammar.json
    GrammarAnalyzer.swift        句子文法比對與單字／相似文法延伸
    JapaneseReadingService.swift 斷詞與假名讀音
    SpeechService.swift          日文語音朗讀
    OCRService.swift             Vision 日文文字辨識
  Views/                         SwiftUI 畫面與 ViewModel
  Resources/grammar.json         文法規則庫（目前收錄 18 個文法點）
```

## 在 Mac 上開啟

1. 用 Xcode 16 以上開啟 `JLPTGrammarFinder.xcodeproj`。
2. 將 `PRODUCT_BUNDLE_IDENTIFIER` 與簽署團隊改成你自己的。
3. OCR 相機功能需在實機測試（模擬器無相機）。

## 擴充方向

- 在 `grammar.json` 增加更多文法點與 `markers`、`related`、`vocabulary`。
- 之後可把本地分析改接 AI（例如 Claude API，建議透過自建後端代理金鑰）。
