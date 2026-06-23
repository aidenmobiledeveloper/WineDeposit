# iOS 本地寄酒管理系統

以 SwiftUI、SwiftData 與 CloudKit 建置的 iOS 17+ 本地優先寄酒管理 App，支援 iPhone、iPad、Split View 與深色模式。

## 已實作

- 首次啟動建立店長與簽名、操作時以 4 位數 PIN 簽核、SHA-256 雜湊
- 店長／員工角色與操作履歷
- SwiftData 本地儲存與 CloudKit 自動同步設定
- DataScanner 紙本文字掃描與人工覆核提示
- PencilKit 手寫簽名
- `#Predicate` 客戶／品項動態搜尋
- 品項過期規則、7 天內到期區、過期紅色警示
- 核銷、刪除與過期修改防呆
- Face ID／Touch ID 與 Keychain 主密碼覆核
- CSV 匯出與 Share Sheet
- XCTest 單元測試、GitHub Actions CI、unsigned archive delivery artifact
- Fastlane TestFlight lane（需配置簽章與 App Store Connect API）

## 開始使用

1. 使用 Xcode 開啟 `WineDeposit.xcodeproj`。
2. 在 WineDeposit target 的 Signing & Capabilities 選擇 Apple Developer Team。
3. 將 Bundle Identifier `com.localwinedeposit.app` 改成組織持有的唯一值。
4. Personal Team 可直接執行 Debug；此設定使用本機 SwiftData，不啟用 Push Notifications 或 iCloud。
5. 若使用付費 Apple Developer Program 團隊發佈 Release，請新增 iCloud capability、勾選 CloudKit，並建立／選擇對應的 iCloud Container。
6. 同步修改 `WineDeposit.entitlements` 內的 Container ID。
7. 建議先用實體 iPhone／iPad 驗證 DataScanner、Face ID／Touch ID；iCloud 同步需以 Release 設定及正式團隊驗證。

> SwiftData + CloudKit 不支援資料庫層級 unique constraint，因此員工編號由 ViewModel 在寫入前檢查唯一性。

## OCR 信心值

Apple 的 `DataScannerViewController.RecognizedItem.Text` 公開辨識文字與位置，但不公開底層 `VNRecognizedText.confidence`。本專案採安全優先策略：DataScanner 回傳的欄位一律標記為需要人工確認；欄位缺失也會顯示警告。若業務必須取得實際 `< 0.7` 數值，下一版應改用 `AVCaptureSession + VNRecognizeTextRequest` 的自訂掃描管線。

## 本地驗證

```sh
xcodebuild test \
  -project WineDeposit.xcodeproj \
  -scheme WineDeposit \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro,OS=latest' \
  CODE_SIGNING_ALLOWED=NO
```

## TestFlight CD

`fastlane beta` 需要：

- Apple Distribution certificate 與 provisioning profile
- `APP_STORE_CONNECT_KEY_ID`
- `APP_STORE_CONNECT_ISSUER_ID`
- Base64 格式的 `APP_STORE_CONNECT_KEY_CONTENT`

正式團隊可再選擇 Fastlane Match 或 GitHub encrypted secrets 管理簽章。
