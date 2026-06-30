# MDM 検索キーワード地図（Device Management ランドスケープ）

このファイルは **`DocumentationSearch` でどの英語キーワードを使えばよいか** を素早く決めるための
ナビゲーション用メモ。**ここに書かれた仕様値・キー・対応OSは「検索の手がかり」であって回答の根拠ではない。**
実際の構造・型・対応プラットフォーム・権限は必ず `DocumentationSearch` で取得した内容を根拠にすること
（バージョンで変わる・非推奨化される・記憶が古い可能性があるため）。

## 目次
- [全体構成](#全体構成)
- [MDMコマンド（代表例）](#mdmコマンド代表例)
- [MDMクエリ / 情報取得](#mdmクエリ--情報取得)
- [構成プロファイル / ペイロード](#構成プロファイル--ペイロード)
- [宣言型デバイス管理 (DDM)](#宣言型デバイス管理-ddm)
- [アクセス権・登録・監視](#アクセス権登録監視)
- [検索のコツ](#検索のコツ)

## 全体構成

Apple Developer Documentation の Device Management は概ね次のカテゴリに分かれる。
カテゴリ名そのものも検索語として有効。

- **Commands and queries** … サーバーからデバイスへ送る命令と情報取得。
- **Profile-specific payload keys** … 構成プロファイルの各ペイロード（Wi-Fi, VPN, Restrictions など）。
- **Check-in protocol** … 登録時のデバイス⇄サーバーのやり取り（Authenticate, TokenUpdate, CheckOut など）。
- **Declarative management (DDM)** … 宣言型デバイス管理（declarations, status, activations）。
- **MDM protocol / payload** … MDMペイロード本体（サーバーURL, アクセス権など登録設定）。

## MDMコマンド（代表例）

検索時は PascalCase の正式名称が当たりやすい。対になるコマンド（Install↔Remove 等）も併せて検索。

- デバイス制御: `DeviceLock`, `EraseDevice`, `RestartDevice`, `ShutDownDevice`, `ClearPasscode`
- 紛失モード: `EnableLostMode`, `DisableLostMode`, `PlayLostModeSound`, `DeviceLocation`
- プロファイル: `InstallProfile`, `RemoveProfile`, `ProfileList`
- アプリ: `InstallApplication`, `RemoveApplication`, `InstalledApplicationList`,
  `ManagedApplicationList`, `InstallEnterpriseApplication`
- 設定変更: `Settings`（Wallpaper, Bluetooth, データローミング 等のサブ設定を含む）
- アカウント/証明書: `InstallProvisioningProfile`, `CertificateList`, `AccountConfiguration`
- OS更新: `ScheduleOSUpdate`, `ScheduleOSUpdateScan`, `OSUpdateStatus`, `AvailableOSUpdates`
- セキュリティ: `RotateFileVaultKey`, `SetFirmwarePassword`, `DeviceLock`（PIN付き）
- アクティベーションロック: `ActivationLockBypassCode`, `ClearActivationLockBypassCode`

## MDMクエリ / 情報取得

- `DeviceInformation`（多数の Queries キーを持つ。`DeviceInformation queries` で詳細）
- `SecurityInfo`, `CertificateList`, `InstalledApplicationList`, `ProfileList`,
  `ProvisioningProfileList`, `ManagedApplicationList`, `OSUpdateStatus`

## 構成プロファイル / ペイロード

- 共通: `PayloadType`, `PayloadIdentifier`, `PayloadUUID`, `PayloadVersion`,
  `PayloadDisplayName`, `Common payload keys`
- 代表ペイロード: `Wi-Fi payload`, `VPN payload`, `Restrictions payload`, `Email payload`,
  `Passcode payload`, `Certificate payload`, `SCEP payload`, `Web Clip payload`,
  `Managed Settings`, `Privacy Preferences Policy Control`（PPPC）
- ファイル形式: `.mobileconfig`, property list, configuration profile

## 宣言型デバイス管理 (DDM)

- 概念: `Declarative device management`, `declaration`, `configuration`, `activation`,
  `status report`, `predicate`
- 検索例: `Declarative management configurations`, `status items`, `management declaration`

## アクセス権・登録・監視

- アクセス権: `MDM access rights`, `AccessRights`（MDMペイロードのビットマスク）
- 登録種別: `Device Enrollment`, `User Enrollment`, `Automated Device Enrollment`,
  `Account-Driven User Enrollment`
- 監視: `supervised`, `supervision`（多くの強力なコマンドは監視必須）
- チェックイン: `Authenticate`, `TokenUpdate`, `CheckOut`, `DeclarativeManagement`

## 検索のコツ

- まず正式名称（例: `EraseDevice`）。次に `<名称> keys` / `<名称> command` で構造を深掘り。
- 対応OSは各コマンドページの **Availability** 欄にあることが多い。無ければ
  `<名称> availability` / `<名称> supervised` を追加検索。
- レスポンス構造は `<名称>Response` または `<名称> response keys` で探す。
- 日本語キーワードしか分からないときは、自然文の英語（例: `command to wipe a device`）で
  検索し、ヒットした正式名称で再検索する。
- 1観点1検索を基本に、コマンド本体／キー詳細／対応OS／アクセス権の最低4観点を埋める。
