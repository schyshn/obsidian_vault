# ChatGPT・Codex・Obsidianを中心とした個人ナレッジ／英語学習環境 設計メモ

- 作成日：2026-12-20
- 改訂日：2026-12-21（再レビュー反映）
- ステータス：基本方針確定。PoCで未検証事項を確認してから実装する。
- 目的：人間とAIが共同で育てるObsidian Vaultを中心に、知識管理と英会話学習を継続できる環境を構築する。

---

## 1. 目的・前提・方針

### 1.1 やりたいこと

1. ObsidianでVaultを管理し、知見を集約する。人間とAIの双方が編集する。
2. ChatGPT Voiceで英会話・発音練習を行う。
3. 会話ログ、発音フィードバック、弱点、学習方針をVaultに蓄積する。
4. PC・AndroidからVaultにアクセスする。将来はTailscaleで外出先からも利用する。
5. Codexによる知識整理・ログ分類・学習状態の更新提案を自動化する（後述のL3の定義に従う）。

### 1.2 環境・制約

| 項目 | 条件 |
|---|---|
| PC | Ubuntu。必要なときだけ起動。4TBのHDDを別途搭載（バックアップ先に使う） |
| Server | Ubuntu Server 24.04、Intel N100、16GB RAM、SSD 4TB。常時稼働、Docker導入済み |
| モバイル | Android |
| ChatGPTプラン | ChatGPT Goのみ。Codex CLIも同アカウントで利用できる前提（不可の場合は手動再実行。§7.6） |
| 費用 | 追加の月額サービス・API従量課金は許容しない |
| データ保管 | できるだけ自宅内に置く |
| 英語学習 | 流暢さ向上と発音フィードバック。1日合計約60分 |

### 1.3 基本方針

- **Obsidian Vaultを知識データの正本**とする。基準コピーは常時稼働のServerに置く。
- PCは必要時のみ起動する編集端末兼バックアップ先とする。PC停止中もAndroidとServer間の同期・自動処理は継続する。
- **決定的な処理（検証・配置・Context生成・リンクチェック・コミット）はPython/Shell、AIの判断が必要な処理（Learning Stateの更新案作成）だけCodex**に任せる。
- **L3の定義：** 日次の整理（Sessionの配置・Context再生成・コミット）は完全自動。Learning Stateの更新は、Codexが「提案」を作り、人間が承認して反映する。
- AIには必要最小限のコンテキストだけを渡す。`private` Vaultは同期・バックアップの対象とするが、**Codex・ChatGPTの対象にはしない**。

---

## 2. アーキテクチャ

```mermaid
flowchart TB
    subgraph SERVER[Ubuntu Server - 常時稼働]
      VAULT[Vault general 基準コピー]
      SYNC[Syncthing]
      GIT[Git 履歴 - Server上のみ]
      JOBS[Python / systemd timer]
      CODEX[Codex CLI - 更新提案の生成のみ]
      BACKUP[backup-ro 読み取り専用 + staging]
      SYNC <--> VAULT
      VAULT --> GIT
      JOBS --> VAULT
      JOBS --> CODEX
      VAULT --> BACKUP
    end

    PC[PC / Ubuntu - 必要時のみ起動<br/>Obsidian + Syncthing<br/>4TB HDD = バックアップ先]
    ANDROID[Android<br/>Obsidian + Syncthing]
    CHATGPT[ChatGPT Go<br/>English Coach Project + Voice]

    PC <--> SYNC
    ANDROID <--> SYNC
    PC -->|起動時にsshfs読み取り専用でpull → Restic| BACKUP
    ANDROID -->|Contextを添付| CHATGPT
    CHATGPT -->|セッションレポート| ANDROID
    ANDROID -->|Inboxへ保存→同期| VAULT
```

### 2.1 コンポーネントの役割

| コンポーネント | 役割 |
|---|---|
| Obsidian | Vaultの閲覧・編集UI |
| Syncthing | Server・PC・Android間のファイル同期 |
| Git | 変更履歴・差分確認・ロールバック（Server上のみで操作） |
| Restic | PCが起動時にServerを読み取り専用でマウントし、自身のHDDのrepoへバックアップ（§3.4） |
| Python / systemd timer | Inbox処理、Context生成、検証、コミット |
| Codex CLI | Learning State更新案の生成 |
| Tailscale | 外出先からのServer管理・接続（優先度低。§13） |
| ChatGPT Voice | 英会話・発音練習 |

### 2.2 運用ルール（同期と編集）

SyncthingはP2P同期であり、Serverを厳密な単一の書き込み元にはできない。ただし、現行の運用でも厳密な領域分離なしに課題は出ていないため、**書き込み領域は厳密には分離せず、競合は発生時に対処する。** 問題が顕在化した場合にだけ、分離を強める。

- 人間・Codex・自動処理とも、基本的にどのノートも編集してよい。
- 自動処理の出力先（`60_Learning/English/Sessions/`・`Export/`・`Reports/`・`Proposals/`）は、再生成で上書きされ得る。人間は必要がなければ直接編集しない。
- Learning Stateの更新は、Proposals/の提案を人間が承認して反映する（§7.5）。
- 同じノートを複数の主体が同時に編集しない（特にCodex・自動処理の実行中）。
- Syncthingの競合ファイルが出たら、内容を比較してから統合する。
- Server側のSyncthingでファイルバージョニングを有効にする。

---

## 3. 同期・履歴・バックアップ

### 3.1 同期方式

| 方式 | 評価 |
|---|---|
| **Syncthing + Git** | **採用。** 無料・セルフホスト。PC停止中もServer–Android間で同期できる |
| Obsidian Sync | 有料のため不採用 |
| Nextcloud / WebDAV | 既にNextcloudが稼働しているが、Obsidianの同期・競合挙動の検証が必要で、Androidでの扱いも煩雑。Syncthingで足りるため不採用 |
| Git中心 | Androidでの運用が煩雑。履歴管理の補助としてのみ採用 |
| Remotely Save等 | 必要になれば再検討 |

### 3.2 Vaultの単位

現在の`obsidian/`は`general`と`private`の2つのVaultを含む。**Syncthingフォルダ・Gitリポジトリ・AI処理の対象は、Vaultごとに分ける。**

- `general`：同期・バックアップ・Git・Codex処理の対象。英語学習もここに置く。
- `private`：同期・バックアップの対象。**Codex・ChatGPTの対象外。** Gitは任意（使う場合もServer上のみ）。
- Codexは§7.4の作業用ディレクトリ方式で`general`の必要部分だけを受け取る。加えて、Codexの実行ユーザー・サンドボックスから`private`のパスを読めないようにする。

### 3.3 Syncthing + Git の注意

- `.git`は`.stignore`で同期対象から除外する。Gitの操作はServerでのみ行う。
- `.obsidian`は端末固有の設定を含むため、同期対象を絞る（`workspace.json`等を除外）。
- 自動コミット前に`git status`で想定外の変更がないことを確認し、コミット対象は処理で触ったパスに限定する。
- Androidのクライアントは**Syncthing-Fork**を使う。実行条件（Wi-Fi接続時・充電時など）を設定して電力消費を抑え、必要に応じてバッテリー最適化の対象から除外する。導入時にAndroidバージョン対応とServer側Syncthingとの互換性を確認する。

### 3.4 バックアップ（PCの4TB HDD）

Gitは履歴であり、Syncthingは同期であり、どちらもバックアップではない。ServerのSSD故障・誤削除・ランサムウェアに備え、**PCの4TB HDDにResticでバックアップ**する。PCは常時起動でないため、次のように運用する。

- **方式：** **C（PCが起動時にpull）を採用。A（SFTP push）を代替**とする。Restic repoはPCのHDD上に置く。
- **実行条件：** 「最終成功から24時間超」の場合のみ実行し、PC起動時に自動で追いつく。
- **監視：** 最終成功から7日を超えたら、`Reports/backup-status.md`に警告を出す（Obsidianで確認できる）。仕組みは下記。
- **対象：** `general`と`private`の両Vault（`.git`を含む）、自動化スクリプト、systemdユニット、Syncthing設定と鍵、Resticの設定。

#### Restic repoのアクセス方式（検討結果）

| 方式 | 動作 | メリット | デメリット |
|---|---|---|---|
| A. SFTP（Server→PC、push） | ServerのtimerがSSH到達可否を確認し、`restic -r sftp:…`でPC上のrepoに書く | Resticの標準機能のみ。追加デーモン不要。PCはsshdだけで足りる | Serverがrepoの書き込み・削除権限とパスワードを持つ。Serverが侵害されるとバックアップも消せる。PCにsshdを常用する必要がある |
| B. rest-server（append-only、push） | PCで`rest-server --append-only`をsystemdサービスとして動かし、ServerがHTTP(S)で書く | Serverが侵害されても過去のスナップショットを削除できない。ランサムウェア耐性が高い | PCに常駐デーモンが増える。`prune`は通常モードの再起動かPCローカルで行う必要がある。認証・TLSの設定が必要 |
| C. PC起動時にPCがpull（sshfs等でマウント→PCローカルのrepoへ`restic backup`） | PCのsystemd service（起動時・24時間超）が、Serverの読み取り専用アカウントでVault等をマウントし、ローカルrepoへバックアップする | Serverはrepoにアクセスできないため、Server侵害の影響を受けない。ServerからPCの到達性を確認する処理が不要。PCにsshdを入れなくてよい。repoはローカルなので破損しにくい | PCに、Serverの読み取り専用アカウント（鍵）が必要。Syncthing設定など一部ファイルの読み取り権限の設計が必要。sshfs経由はやや遅い（今回のデータ量では問題が小さい）。バックアップの成否をServerが知る手段が別に必要（PCがステータスを同期フォルダに書く等） |
| D. NFS/SMB/sshfsをServerにマウントしてローカルrepo扱い | ServerがPCのHDDをマウントし、`restic -r /mnt/…`を使う | 設定が単純に見える | PC停止時にマウントが切れ、処理がハングする。マウントされていない状態で書くとServerのSSDに書いてしまう。非推奨 |

**採用：C。代替：A。** CはPCが起動したときに動き、PCが常時起動でない前提と相性が良い。Server侵害の影響も受けにくい。Cが運用上うまくいかない場合（sshfsの不安定さ・ステータス連携の負担など）はAに切り替える。Resticのリポジトリ形式・暗号化・保持の設定は方式によらず共通で、後から方式を変えてもスナップショットは引き継げる。

#### 方式Cの設計

**PC側（実行主体）**

- systemd service + timerをPCに置く。起動後数分で起動し、以後数時間ごとに再判定する。
- スクリプトの流れ：最終成功から24時間以内なら終了 → HDDがマウントされていることを`mountpoint`で確認 → Serverをsshfsで読み取り専用（`-o ro`）マウント → `restic backup`（マウント先を固定、`--host server`を指定してスナップショットの識別をPCのホスト名に依存させない） → アンマウント → 成功時刻を記録。
- 失敗時はログを残し、次のtimerで再試行する。Resticは中断されても再開できる。
- `restic forget --prune`は週次程度でPCがローカルのrepoに対して実行する。
- repoのパスワードはPCのみに置く（root読み取りのファイル）。Serverには置かない。パスワードマネージャー等にも控えを保管する。
- HDDのrepo置き場所の例：`/mnt/DATADISK/restic/`。既存の`rsync_scripts/backup_to_dev-pc.sh`は`/mnt/DATADISK/server_backup/`を`rsync --delete`で同期するため、**repoはその配下に置かない**（削除される）。

**Server側（読み取り専用アカウント）**

- 専用ユーザー（例：`backup-ro`）を作り、パスワードログインを無効にしてSSH鍵だけで接続する。
- `authorized_keys`で制限する：`restrict`、`from="<PCのIP>"`、`command="internal-sftp -R"`（読み取り専用SFTPのみ許可。sshfsはSFTPを使う）。
- 読み取り権限は、対象のディレクトリだけにACLで与える。Syncthing設定・鍵など、アカウントに直接見せたくないものは、Serverのジョブが定期的に`/var/backup-staging/`へコピーして公開する。
- `private`はバックアップ対象だが、Codexからは読めない。`backup-ro`はCodexの実行ユーザーと分ける。
- Gitの`.git`はコミット時以外は書き込まれないため、ライブ状態でのバックアップを許容する。気になる場合は、Serverが`git bundle`をstagingに出力する。

**ステータスの伝達（監視）**

- Serverはバックアップの成否を直接は知れない。PCが成功時刻を、PC上のSyncthing同期フォルダ内の`Reports/backup-status.md`（frontmatterに`last_success`）へ書く。このファイルは、PCのみが書く。
- ServerのPythonジョブが最終成功から7日を超えているかを判定し、超えていれば警告を`Reports/`に出す。
- PCがバックアップ直後に停止した場合、ステータスの同期は次回起動時になる。警告が先に出る場合は、次回同期で解消される。

**代替Aに切り替えるときの差分**

- Serverのtimerが実行主体になり、`restic -r sftp:…`でPCへ書く。PCにsshdとServer→PCの鍵が必要。既存の`backup_to_dev-pc.sh`がServer→PCのSSH接続を使っているため基盤は流用できるが、Restic用に権限を絞った専用鍵を別に作る。
- Serverにrepoパスワードを置く。PC側ではSFTP専用ユーザーを作り、repoディレクトリだけに書き込みを限定する。
- ステータスはServerが直接`Reports/`へ書けるため、同期経由の伝達が不要になる。

#### 方式によらず共通の項目

- **保持：** 例として日次14・週次8・月次12。`restic forget --prune`は定期的に実行する。
- **独立性：** PC上のVault作業コピーは**HDDではなくシステムディスク**（`~/repos/obsidian_vault`）に置く。バックアップと作業コピーが同じ媒体に乗らないようにする。
- **鍵の管理：** Resticのパスワードは、Vault外（パスワードマネージャー等）にも保管する。失うとリストアできない。
- **リストアテスト：** Phase 2完了時に実施し、以後は定期的に行う。
- HDDが通常は停止しているため、ランサムウェア等への耐性は比較的高い（方式Bなら追記専用でさらに強化できる）。

---

### 3.5 Vaultのディレクトリ構成

既存の`general`の構成を基本にする。計画段階のため、必要に応じて最上位フォルダを追加してよい。

```text
general/
├── 00_Inbox/
├── 10_Direction/
├── 20_Note/
├── 30_Project/
├── 40_Knowledge/
├── 50_Tasks/
├── 60_Learning/
│   └── English/
│       ├── English_Learning_Method.md  # 学習方法・プロンプト・テンプレート
│       ├── direction/              # 学習方針の検討メモ
│       ├── Inbox/                  # ChatGPTレポートの保存先（人間が書く）
│       ├── Sessions/YYYY/MM/       # 配置済みSessionログ YYYYMMDD-{日ごとの連番}.md（自動処理のみ）
│       ├── State/
│       │   ├── Profile.md
│       │   ├── Learning-Policy.md
│       │   └── Learning-State.md   # 承認して更新
│       ├── Proposals/              # Codexの更新提案（自動処理のみ）
│       ├── Reviews/                # 週次レビュー
│       ├── Vocabulary/
│       ├── Pronunciation/
│       ├── Export/English_Context.md
│       └── Reports/                # 処理結果・エラー・backup-status
├── 800_Atachments/
├── 999_Archive/
├── AGENTS.md                       # Codexの編集ルール
└── README.md
```

初期は`Inbox/`、`Sessions/`、`State/`、`Proposals/`、`Export/`、`Reports/`だけを作る。残りは必要になってから追加する。

---

## 4. 英語学習データの環境定義

学習方法（学習の進め方、Project Instructions、レポート生成プロンプト、各テンプレート、弱点の更新ルール）は、Vault内の別ファイル `60_Learning/English/English_Learning_Method.md` で管理する。本書では、データの置き場所と処理の仕組みだけを定義する。

### 4.1 データの種類と配置

| データ | 配置先 | 書き込む主体 | 備考 |
|---|---|---|---|
| Session Data | `Sessions/YYYY/MM/YYYYMMDD-{連番}.md` | 自動処理のみ | 原則として書き換えない。frontmatterの`type: english-session`と`date`を検証の必須項目とする |
| Learning State | `State/Learning-State.md` | 人間が承認して反映 | 根拠となるSessionへのリンクを付ける |
| Proposals | `Proposals/` | 自動処理のみ | Codexの更新提案 |
| Context | `Export/English_Context.md` | 自動処理のみ | ChatGPTに渡すファイル |

ディレクトリ構成は§3.5を参照。Learning Stateの項目、弱点の更新ルール、Sessionテンプレートは学習方法ファイルを正とする。

---

## 5. ChatGPT Voiceとの連携

### 5.1 基本方針

VaultとChatGPTは自動連携しない。Vaultから生成した`English_Context.md`を、人間がChatGPTに渡す。

| 層 | 情報 | 更新頻度 |
|---|---|---|
| Project Instructions | 指導方法・会話ルール | ほぼ固定 |
| Project固定ファイル | `English_Context.md`（Profile・Learning Policy・Learning State・直近の要約・復習語彙を統合） | Learning State承認時（週1回程度） |
| 各セッションの開始メッセージ | 前回レポートの「Next Session」の1〜2行 | 毎回（コピー&ペースト） |

- 毎日のファイル添付はしない。固定ファイルとして登録し、更新時にだけ差し替える。
- Project内の過去チャット履歴は補助情報として扱う。
- ChatGPT GoのProjects・ファイル上限・Voiceの利用量・Project内Voice対応は変わり得る。PoC 1で実機確認する。

### 5.2 ChatGPT側の初期設定

1. `English Coach` Projectを作成する。
2. Project Instructionsを設定する（内容は学習方法ファイルの「ChatGPT Project Instructions」）。
3. `English_Context.md`を固定ファイルとして登録する。
4. セッションごとに新しいチャットを開始し、開始メッセージを送ってVoiceを始める（手順は学習方法ファイル）。

### 5.3 English_Context.mdの生成

Pythonが、`State/`配下のProfile・Learning Policy・Learning State、直近3〜5回のSession要約、復習語彙、直近のNext Sessionを統合し、`Export/English_Context.md`に出力する（AI呼び出しなし、API課金なし）。ファイルの構成は学習方法ファイルの「English_Context.mdの構成」を参照。

---

## 6. セッションレポートの保存

レポートの生成プロンプトとSessionログのテンプレートは、学習方法ファイルで管理する。

### 6.1 保存方法

1. ChatGPTのレポートをコピーし、Androidの共有メニューからObsidianに送る（またはQuickAddで`60_Learning/English/Inbox/`へ新規ノート作成）。共有機能の動作はPoCで確認する。
2. Inboxでのファイル名は任意とする。Pythonがfrontmatterの`date`と、その日の既存Session数から、`Sessions/YYYY/MM/YYYYMMDD-{連番}.md`（連番は1始まり）に改名して配置する。
3. Syncthingで同期される。

これがChatGPTからVaultへの唯一の手動ブリッジ。

---

## 7. 自動処理（L3）

### 7.1 ワークフロー

```mermaid
flowchart TD
    A[Android: Inbox/にレポート保存] --> B[Syncthingで同期]
    B --> C[systemd timer 5分ごと]
    C --> D{更新から一定時間経過?<br/>ハッシュ未処理?}
    D -->|No| C
    D -->|Yes| E[Python: frontmatter・形式の検証]
    E --> F[Python: Sessions/へ移動]
    F --> G[Python: リンク検証・Git commit]
    G --> H[Python: 作業用ディレクトリに入力を用意]
    H --> I[Codex: Proposals/に更新案を生成]
    I --> J[Python: 提案を検証して配置・commit・Reports/に記録]
    J --> K[人間: 提案をレビューして承認]
    K --> L[Learning-State反映・Context再生成・commit]
```

### 7.2 責任分担

| 処理 | 担当 | 自動化 |
|---|---|---|
| Context添付・Voice会話・レポート保存 | 人間 + ChatGPT | 手動 |
| 同期 | Syncthing | 自動 |
| 検証・重複判定・Session配置・リンクチェック・commit | Python | 自動 |
| Learning State更新案の生成 | Codex | 自動（Proposals/のみ） |
| 更新案の承認・Learning State反映 | 人間 | 手動（週1回程度のレビュー） |
| Context再生成 | Python | 承認時に自動 |
| バックアップ | Restic | 自動（PC起動時に追いつく） |

**境界：** ChatGPT VoiceからVaultへの直接の読み書きはできない。TailscaleもChatGPTをTailnetに参加させるものではない。

### 7.3 Pythonの処理

これらの処理は、定期ジョブとして§7.7の基盤で管理する。

- **到着検知：** systemd.pathは使わず、5分ごとのtimerでInboxを走査する。更新から一定時間（例：5分）経過したファイルだけ処理し、Syncthingの書き込み途中を避ける。
- **重複防止：** ファイルのハッシュを、Server上の同期対象外ディレクトリ（`~/.local/state/…`）に記録する。処理済みファイルはInboxから`Sessions/`へ移動するため、Inboxは空に戻る。
- **検証：** YAML frontmatter、必須セクション、日付形式。不正なら原本をInboxに残し、`Reports/`にエラーを書く。
- **コミット：** 処理で触ったパスだけを対象とする。

### 7.4 Codexの処理

Codexに渡すのは、**Pythonが作業用ディレクトリに用意した最小限の入力**（新しいSession、Learning State、直近のSession数件）だけにする。Codexは作業用ディレクトリ内に更新提案を書き出し、Pythonが検証してから`Proposals/`に配置する。Codexが`general`を直接編集しない。

- Codexの実行は`--cd`で作業用ディレクトリに限定し、書き込みを許可する範囲もそこに限る。
- 提案は、変更内容（追加・昇格・降格など）、根拠となるSessionリンク、学習方法ファイルの弱点更新ルールのどれに基づくかを含む。
- AGENTS.md（Vaultルート）に守らせる規則：
  - 過去のSessionを書き換えない。
  - 学習の進捗・発音の測定値を作らない。
  - 根拠のない更新を提案しない。
  - 提案以外のファイルを出力しない。

### 7.5 承認フロー

- 週1回程度、`Proposals/`の提案をObsidianまたはServer上でレビューする。
- 承認した変更を`State/Learning-State.md`へ反映する。専用の小さなスクリプト（`apply-proposal`）で行うか、手動で編集してよい。
- 反映後、PythonがContextを再生成する。その後、人間がChatGPT Projectの固定ファイルを差し替える。
- 運用が安定し、提案の質が確認できた範囲だけ、自動反映を検討する。

### 7.6 Codex CLIの利用

- **前提：** ChatGPT GoアカウントでServer上のCodex CLIを利用できる。
- **失敗時：** 認証切れ・利用上限・通信障害のときは、Codex処理だけを保留する。Session配置・Context生成などPython処理は継続する。
- **手動再実行：** 保留した入力は`Reports/`に記録され、Server上のコマンド（またはPC）から再実行できる。
- OpenAI APIは使用しない。無制限の無人実行は前提にしない。
- 実装開始時にCodex CLIの利用条件・上限を再確認する。

### 7.7 定期ジョブの管理基盤

Pythonの定期実行は、今後も増える見込み（Vault処理、Context生成、状態判定、既存のデータ収集など）。個別スクリプトごとにunit・ログ・失敗通知がばらつくのを避けるため、共通の仕組みで管理する。

#### 現状

- `home_data_management`に、`src/`配下の複数の処理（`investment`、`copy_data_from_mobile`など）と、空の`scheduler.py`（Dockerの常駐スケジューラ構想。compose上はコメントアウト）がある。
- `rsync_scripts/backup_to_dev-pc.sh`は、シェルスクリプト + `~/.config/systemd/user/`のtimerで動き、`~/backup_logs/`にログを出し、PC到達不可なら何もせず終了する。このパターンが実績のある現行方式。

#### 方式の比較

| 方式 | メリット | デメリット |
|---|---|---|
| 1. 個別スクリプト + 個別のsystemd user timer（現行方式） | 単純で依存がない | ジョブごとにunit 2つを手書きする。ロック・タイムアウト・ログ・失敗検知が個別実装になり、増えるほど管理しにくい |
| **2. systemd user timer + 共通ランナー + 定義ファイル** | systemdの`Persistent=true`で取りこぼしを補完できる。常駐プロセスが不要。ホストのCodex・Git・Vaultに直接アクセスできる。追加は定義ファイル1つ | ランナーとunit生成の小さな自作が必要 |
| 3. 常駐スケジューラ（`scheduler.py` + APScheduler等、Docker） | Python内で完結する | 常駐プロセスの死活監視が別に必要。再起動時の取りこぼし補完を自前で実装する。Codex認証・Git・ホストのVaultをコンテナ越しに扱う手間がある |
| 4. ワークフローエンジン（Airflow/Prefect/Dagster等） | UI・依存関係・再実行が強い | N100・16GBには重く、現状の規模には過剰 |
| 5. cron | 単純 | 取りこぼしの補完・ログ・状態管理が弱く、systemdで上位互換できる |

**採用：方式2。** 現行方式（systemd user timer）を踏襲しつつ、共通部分だけを集約する。

#### 構成

```text
home_data_management/
├── jobs.d/                 # ジョブ定義（1ファイル1ジョブ）
│   ├── english-inbox.toml
│   └── ...
├── src/
│   ├── jobctl/             # 共通ランナー・unit生成・状態集計
│   └── jobs/<ジョブ名>/    # ジョブ本体
└── pyproject.toml
```

ジョブ定義の例：

```toml
name = "english-inbox"
command = "uv run python -m jobs.english_inbox"
schedule = "*:0/5"     # systemdのOnCalendar形式
timeout = "10m"
host = "server"        # server / pc
```

`jobctl`のコマンド：

| コマンド | 内容 |
|---|---|
| `jobctl sync` | 定義から`~/.config/systemd/user/job-<name>.{service,timer}`を生成し、`daemon-reload`と`enable`を行う |
| `jobctl run <name>` | 共通ランナー。排他ロック、タイムアウト、ログ、状態の記録をして、ジョブを実行する |
| `jobctl list` / `jobctl status` | 定義と、最終実行・最終成功・終了コードの一覧 |

#### 共通の取り決め

- **実行：** systemd user timer（`Persistent=true`）。`loginctl enable-linger`で、ログインしていなくても動くようにする。
- **排他：** 同一ジョブの多重実行を、ランナーのロックで防ぐ。
- **ログ：** journald（`journalctl --user -u job-<name>`）に統一する。既存の`~/backup_logs/`は、移行時に整理する。
- **状態：** `~/.local/state/jobs/<name>/status.json`（最終開始・最終成功・終了コード・所要時間）。Vault外に置き、同期対象にしない。
- **終了コード：** 0＝成功、非0＝失敗。前提未達で何もしない場合（PC到達不可・Codexの利用枠切れなど）は、0で終了し、状態を`skipped`として記録する。
- **可視化：** 日次のレポートジョブが`status.json`を集約し、`Reports/job-status.md`を生成する。失敗、または期待間隔の2倍を超えて成功していないジョブを警告する。§3.4のバックアップ警告もここに統合できる。
- **ジョブの条件：** 冪等であること。タイムアウトを必ず設定する。
- **秘密情報：** 既存と同様に、リポジトリ外または`.gitignore`の`.env`に置く。
- **依存：** `pyproject.toml`と`uv`で1つのvenvを共有する。依存が衝突したジョブだけ分離する。
- **PC側のジョブ：** 同じ定義形式で`host = "pc"`として管理できる（Restic用のsystemd timerなど）。
- **追加手順：** ジョブ本体を書く → `jobs.d/`に定義を置く → `jobctl sync`。

#### 導入の進め方

- 最初は、ランナー（ロック・タイムアウト・状態記録）とunit生成だけを実装し、`english-inbox`の1ジョブで試す。
- 次に、既存の`backup_to_dev-pc.sh`を、最小限の変更でこの基盤に乗せる。
- 日次レポートと`host = "pc"`対応は、ジョブが2〜3個になってから追加する。
- 空の`scheduler.py`と、composeの`python-scheduler`のコメントアウト部分は、方式2の採用で不要になるため、移行時に削除する。

---

## 8. 役割分担（ChatGPT Go / Codex）

| 用途 | ChatGPT Go / Voice | Codex CLI |
|---|---|---|
| 英会話・発音指導 | 主担当 | 対象外 |
| セッションレポート | 主担当 | 対象外 |
| Learning Stateの更新 | 更新案をレポートに含める | 提案を作成（承認は人間） |
| 既存ノートの検索・整理 | 対象外 | 必要時のみ（作業範囲を限定） |

---

## 9. セキュリティ・プライバシー

「データをServer内に置く」ことは保管場所については実現できるが、ChatGPT VoiceとCodexの処理に必要な音声・テキストは外部サービスに送られる。

- ChatGPTにはVault全体をアップロードしない。Context（Profile・Learning State・直近の要約）だけを渡す。
- `private` Vaultは、Codex・ChatGPTの対象外とする（同期・バックアップは行う）。
- 個人情報・認証情報はContextから除外する。
- AIサービスのデータ保持・学習利用の設定を確認し、クラウドに残してよい範囲を決める。
- Server上のCodex認証情報は、Vault外に置き、権限を限定する。
- Tailscaleを導入する場合は、ACLでアクセス範囲を限定し、不要なポートをインターネットに公開しない。

---

## 10. Obsidianプラグイン

| プラグイン | 用途 | 優先度 |
|---|---|---|
| Dataview | Session・課題の一覧・集計 | 高 |
| Templater | Session・週次レビューのテンプレート | 高 |
| QuickAdd | Inboxへの入力補助 | 中 |
| Periodic Notes / Tasks | 日次・週次ノート、学習タスク | 中 |
| Local REST API | 将来の外部連携候補 | 低 |

最初はDataviewとTemplaterのみ。外部APIプラグインは必要性とセキュリティを確認してから導入する。

---

## 11. Serverのサービス構成

| サービス | 実行方式 |
|---|---|
| Syncthing | systemdサービスまたはDocker（権限とマウントを明確化） |
| Git | ホスト |
| バックアップ受け口（`backup-ro`） | sshd + 制限付き`authorized_keys`（Resticの実行はPC側。§3.4） |
| Python処理 | uv/venv + systemd user timer（`jobctl`で管理。§7.7） |
| Codex CLI | ホスト |
| Tailscale | ホスト（Phase 7） |

全サービスをDocker化する必要はない。ローカルLLM（Ollama等）はN100・16GBでは速度・品質に制約があり、導入優先度は低い。

---

## 12. PoC（最優先で実施）

リスクの大きい項目を、基盤構築より先に検証する。

### PoC 1：ChatGPT Project + Voice

- `English Coach` Projectを作成し、Instructionsと`English_Context.md`（手書きの初期版）を登録する。
- Project内でVoiceが使え、固定ファイルを参照できるか確認する。
- 固定ファイルを差し替える手順と、ファイル数・サイズの上限を確認する。

### PoC 2：セッションレポートの品質

- 10〜20分の試験会話を行い、レポートを生成する。
- 文法・語彙・発音のフィードバックが実際の会話と合っているか確認する。
- 不確かな発音評価を事実として記録していないか確認する。
- 共有メニューからのObsidian保存を試す。

### PoC 3：Server上のCodex CLI

- ServerにCodex CLIを導入し、Go利用枠での認証、ヘッドレスでの再認証、利用上限時の挙動を確認する。
- 手動作成したSessionを使い、作業用ディレクトリ方式でProposalを生成させる。
- 提案の質と、誤提案時に取り消せることを確認する。
- 使えない場合は§7.6の手動再実行運用にする。

---

## 13. 構築フェーズ

| Phase | 内容 |
|---|---|
| 0 | PoC 1〜3 |
| 1 | `general`・`private`の両VaultをServerに配置。Server・PCにSyncthing、AndroidにSyncthing-Forkを構築。`.stignore`を設定。AndroidとServer間（PC停止中も）の同期と競合復旧を確認 |
| 2 | `general`をGit管理（Server上のみ）。Server側に読み取り専用アカウント・ACL・stagingを整備し、PC側にResticのsystemd service/timerを設定（§3.4、方式C）。リストアテストを実施 |
| 3 | English用ディレクトリ、Profile・Learning Policy・Learning State、Sessionテンプレートを作成。Context初版を生成 |
| 4 | ChatGPT Projectを本運用。セッションとレポート保存を1〜2週間続け、運用の負担を確認 |
| 5 | 定期ジョブ基盤（§7.7）の最小版を整備し、その上でPythonの処理（検証・配置・重複防止・Context生成・commit）を自動化 |
| 6 | Codexによる更新提案を組み込む。承認フローとエラー時の保留・再実行を整備 |
| 7（任意） | TailscaleをServer・PC・Androidに導入。外出先からの同期・管理を確認。Syncthingは単体でもリレー経由で外出先から動くため、優先度は低い |

---

## 14. 未決事項

| 項目 | 決めること |
|---|---|
| Contextのサイズ | 直近Sessionの件数・分量（PoC 1で上限を確認） |
| 弱点判定の閾値 | 学習方法ファイルの初期案を、実ログで調整 |
| 提案の自動反映 | 承認制から自動化する範囲（運用実績を見て判断） |
| Restic repoの経路・権限 | Cを採用。実装時に、Serverの読み取り専用アカウント、ACL、staging対象、HDDのパスを確定する |
| `private`のGit管理 | 使うか（使う場合もServer上のみ） |
| ジョブ基盤の置き場所 | `home_data_management`に統合する（推奨）か、新規リポジトリにするか |
| 既存ジョブの移行 | `backup_to_dev-pc.sh`など既存処理を、基盤へ移す順序と時期 |
| Codexの手動再実行コマンド | 実装時に整備 |

---

## 15. 重要な制約の再確認

1. **ChatGPT VoiceとVaultは自動連携しない。** Contextの差し替えとレポートのInbox保存は人間が行う。
2. **ChatGPT・Codexに送る情報はクラウドで処理される。**
3. **Voiceの文字起こしは発話の完全な記録ではない。**
4. **Codex CLIの利用枠は無制限ではない。** 失敗時は保留して手動再実行する。
5. **API従量課金は使わない。**
6. **Syncthingもgitもバックアップではない。** PCの4TB HDDへのResticが別媒体の保管となる。
7. **バックアップはPC起動時にしか進まない。** 7日を超えたら警告を出す。

---

## 16. 構成の結論

| レイヤー | 採用案 |
|---|---|
| 知識管理 | Obsidian（`general`・`private`を同期・バックアップ。AI処理は`general`のみ） |
| 基準拠点 | 常時稼働Ubuntu Server |
| 同期 | Syncthing（AndroidはSyncthing-Fork）。領域は厳密に分離せず、競合は発生時に対処 |
| 履歴 | Git（Server上のみ） |
| バックアップ | Restic → PCの4TB HDD（PC起動時に追いつく） |
| 定型自動化 | Python + systemd user timer（`jobctl`による共通管理） |
| Vault編集のAI | Codex CLI（Learning State更新案の生成のみ。承認は人間） |
| 英会話 | ChatGPT Go / Voice（約20分×複数回、合計60分） |
| ChatGPTへの情報提供 | `English_Context.md`をProject固定ファイルとして登録（週次で差し替え） |
| ChatGPTからの結果取得 | レポートをObsidianの共有メニューでInboxへ保存 |

**設計の中心思想：** 人間はVoiceで英語を使うことに集中する。ChatGPTはコーチとレポート作成を担当し、Vaultは学習履歴の正本となる。決定的な整理はPythonが自動で行い、Codexは学習状態の更新案を作り、人間が承認して次回のContextに反映する。
