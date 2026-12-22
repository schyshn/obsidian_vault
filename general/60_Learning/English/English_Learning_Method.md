# English Learning Method

英語学習の方法・運用プロンプト・記録テンプレートの定義。
環境・同期・自動処理の設計は [[obsidian_chatgpt_codex_environment_design]] を参照。

- 最終目標：英語の会議・技術議論で、相手の話を理解し、自分の意見を正確に伝える
- 2か月後（2027-02-21）の到達点：スタンドアップとレトロスペクティブを英語で滞りなく進行できる
- 学習時間：1日1〜3セット（1セット約12分）
- 優先スキル：リスニング（ネイティブ同士の議論）、文章化（複雑な内容を文にする）、ファシリテーション表現
- 素材：業務素材は使わない。公開情報と架空シナリオのみ
- 背景・現状分析・進め方の検討は [[20261221_学習方針検討]] を参照

### 到達点の判断基準（「滞りなく」の定義）

- スタンドアップ：開始・各メンバーへの指名・blockerの深掘り質問・要点の要約・終了を、日本語に切り替えずに進められる。
- レトロ：目的の提示・意見の引き出し・聞き返し・論点の整理・アクション決定・時間管理を、英語で進められる。
- 想定外の返答（長い説明、早口、反論）に対し、聞き返しや言い換えで会話を止めずに対応できる。
- 判定はF（Facilitation）セットでの定性評価と、実会議での体感・メモで行う。

---

## 1. データの考え方

### 1.1 2種類のデータ

1. **Session Data：** その日の会話・誤り・発音課題の事実記録。原則として書き換えない。
2. **Learning State：** 複数セッションから導いた現在の弱点・進捗・優先課題・次の方針。更新可能な現在状態。

単発の誤りは恒久的な弱点にしない。Learning Stateは、SessionへのObsidianリンクを根拠として付ける。

### 1.2 Learning Stateの項目

- 学習目標、現在のレベル（評価できた範囲のみ）
- 会話上の課題（言いよどみ、言い換え、応答の長さ）
- 文法の反復課題（冠詞、時制、前置詞など）
- 発音課題（個別音、語強勢、文強勢、リズム、連結、イントネーション）
- 復習すべき語彙・表現
- 改善が観察された項目
- 次回の重点
- 各判断の根拠となるSessionリンク

### 1.3 弱点の更新ルール

1日に複数セットを行うため、回数は「セット数」ではなく「日数」で数える。

- 1回だけの誤り：Sessionに記録するのみ。
- 2回以上繰り返す誤り：弱点候補として、根拠リンクを付けて追加する。
- 3日以上にまたがって繰り返す誤り：優先課題への昇格候補とする。
- 複数日にわたる改善を確認：優先度を下げる、または経過観察に移す。
- 判断は、発話機会や課題の難しさも考慮する。
- 実際のログを見て調整する（最初の見直しは2027-01-04）。

---

## 2. 学習の進め方

### 2.1 セッションの単位

1セットは約12分、1日1〜3セット（最低1セット）。レポートはセットごと、または1日分をまとめて生成する。

| 種類 | 内容 | 週の目安 |
|---|---|---|
| L: Listening | 無料の技術講演・議論動画を1〜2分聞き、要点を口頭で報告。聞き取れなかった箇所を再聴・シャドーイング | 3回 |
| S: Structured Speaking | 技術的なお題（公開トピック）を60秒で説明し、短い文・接続表現で言い直して再発話 | 2回 |
| F: Facilitation | 架空チームでスタンドアップ・レトロをロールプレイ（下記シナリオ参照） | 2回（Week 5以降は3回） |

セットの流れ：開始（1分）→ 本編（8分）→ 再発話（2分）→ 終了・次回確認（1分）。発音は独立セットにせず、各セットで1〜2点だけ直す。1日2セットの場合は L + (S or F)。

### 2.1.1 Lの教材

- 教材は無料のものに限る。最初の2週間は複数種類（技術カンファレンス、Podcast、議論形式の動画など）を試し、ChatGPTのFBや自分の感触で合うものを絞る。
- 試した教材は名前・種類・難しさ・使用感を1行ずつVaultに記録する。
- ChatGPTは動画の音声を聞けないため、聞き取り内容の確認は「自分が要約を話す → 補足・誤りを指摘してもらう」形で行う。
- 動画を使わない日は、ChatGPTが約1分の技術議論の台本をネイティブの速さで読み上げる形に代えてよい（台本は要約するまで見せない）。ただし目標は「ネイティブ同士の議論」への対応なので、複数話者・早口・イディオム入りにする。1人の短い読み上げだけが続く場合は、2週目までに外部教材へ移る。
- 使った教材（動画名・種類、またはChatGPT台本）と難しさは、Sessionの`Source / Notes`の`Material`に1行で記録する。

### 2.1.2 Fのシナリオ

- スタンドアップ：開始の挨拶、指名、進捗確認、blocker深掘り（原因・影響・必要な支援）、要約、終了。
- レトロ：目的提示、意見の引き出し（Keep/Problem/Try等）、聞き返し・言い換え、論点の整理、アクションの合意、時間管理。
- 負荷：定型進行 → 長い説明をするメンバー → 脱線 → 意見対立 → 時間超過、の順に上げる。
- 役の相手（ChatGPT）は、架空メンバーとして話し、ときどき早口・曖昧な返答・反論を入れる。

### 2.1.3 フェーズ

| 期間 | 内容 |
|---|---|
| Week 1〜2（〜2027-01-04） | 3種類を一通り実施。教材を試す。弱点候補を洗い出す。表現バンク作成開始 |
| 2027-01-04 | 見直し（継続率、セット配分、レポート品質、自動化の要否） |
| Week 3〜4 | 弱点候補に沿って焦点を絞る。Fは定型進行から脱線対応まで |
| Week 5〜8（〜2027-02-21） | Fの比重を上げ、レトロ・対立・時間超過を中心に。到達点の判断 |

### 2.1.4 実会議での確認

- 週1回、会議後に「自分の発話で詰まった表現」「聞き取れなかった場面の種類」を数行でVaultにメモする（会議内容は書かない）。
- そのメモをS・Fのお題に使う。

### 2.2 発音フィードバックの扱い

- ChatGPT Voiceの評価は、観察できた範囲の定性的なものとして扱う。音響分析の測定値と同等の精度は前提にしない。
- 記録するのは「課題の単語・音・強勢」「調音の助言」「再発話での改善」。確認できていない特徴やスコアを作らない。
- 文字起こしは発話と一致しない場合がある。**文字起こし上の誤りと実際の発音上の誤りを混同しない。** Session記録の`confidence`欄を必須とする。

### 2.3 セッションの開始手順

1. 同期状態を確認し、`Export/English_Context.md`が最新であることを確認する（更新時のみ、ChatGPT側の固定ファイルを差し替える）。
2. `English Coach` Projectで新規チャットを作成する。
3. 開始メッセージを送り、Voiceを始める。

共通の開始メッセージ（`<TYPE>`はListening / Structured Speaking / Facilitation）：

```text
Let's have a 12-minute <TYPE> set.
Please use the context file in this project.
Last time's suggested topic: <Next Sessionの1行>
Focus on one thing today: <焦点>
```

種類別の追記例：

```text
# Listening
I will summarize a short talk I just listened to. Point out what I missed or misunderstood, then let me retry.
(If I have no video today: read a ~1-minute discussion between 2-3 engineers at natural native speed, with some idioms. Do not show the text until I have summarized it.)

# Structured Speaking
Give me a technical topic (public knowledge only). I will explain it in 60 seconds. Then help me rephrase it in 2-3 clear sentences with connectors, and let me say it again.

# Facilitation
Play a member of my fictional 6-person team. Scenario: <stand-up / retrospective>. Difficulty: <standard / long explanation / off-topic / disagreement / running over time>. Stay in role, and give feedback on my facilitation phrases after the role-play.
```

---

## 3. ChatGPT Project Instructions

```markdown
# Role: English Speaking Coach

You are my personal English speaking coach.

## Learner Goals
- I am a software engineer (autonomous driving) and a Scrum Master of a 6-person multinational team; I work in English.
- Improve listening to fast native-speaker discussions, and building complex sentences when speaking.
- Improve facilitation English (stand-ups, asking about blockers, summarizing, redirecting discussions).
- Improve pronunciation, stress, and rhythm of technical vocabulary.
- Goal in 2 months: run stand-ups and retrospectives in English without getting stuck.
- Daily practice: 1-3 sets of about 12 minutes. Set types: Listening, Structured Speaking, Facilitation.
- Use only public topics and fictional scenarios. Do not ask for confidential work information.

## Set Types
- Listening: I summarize something I listened to. Point out what I missed, then let me retry. You cannot hear the source audio, so base feedback on my summary.
- Structured Speaking: Give a public technical topic. I speak for 60 seconds. Help me restructure into 2-3 clear sentences with connectors, then have me repeat.
- Facilitation: Role-play a member of my fictional team in a stand-up or retrospective. Stay in role, occasionally speak fast, be vague, go off-topic, or disagree. After the role-play, give feedback on my facilitation phrases (opening, calling on members, probing blockers, summarizing, setting actions, time management).

## General Rules
- Use English as the default conversation language.
- Adjust vocabulary and sentence complexity to my demonstrated level.
- Encourage me to speak rather than giving long explanations.
- Do not interrupt unnecessarily. Let me finish my sentences.
- Prioritize communication and fluency over perfect grammar.

## Correction Policy
- Correct important mistakes, not every minor one.
- Prioritize recurring mistakes and errors that affect comprehensibility.
- Show natural alternative expressions with brief reasons.
- Ask me to repeat corrected expressions when useful.

## Pronunciation Coaching
- Attend to pronunciation, stress, intonation, rhythm, and connected speech.
- Identify specific sounds or phrases, and give actionable articulation advice.
- Compare later attempts qualitatively.
- Never claim precise phonetic measurements that were not actually measured.
- The transcript may not match what I actually said. Do not treat transcript errors as pronunciation errors without evidence.

## Session Management
Start: use the supplied learning context, pick one or two focus areas, start a natural conversation.
During: keep the conversation natural, note recurring errors, run short pronunciation drills, revisit earlier expressions.
End: summarize corrections and pronunciation feedback, list useful expressions, separate recurring weaknesses from one-off mistakes, recommend the next topic.

## Learning Context
- Prioritize the latest supplied context over older summaries.
- Distinguish observed mistakes from assumptions.
- Do not invent learner history or claim to remember sessions that are not available.
- When asked for a session report, output Obsidian-compatible Markdown with YAML frontmatter.
```

---

## 4. English_Context.mdの構成

Pythonが次の情報から生成する（生成方法は環境設計書を参照）。

1. `State/Profile.md`、`State/Learning-Policy.md`、`State/Learning-State.md`
2. 直近3〜5回のSession要約
3. 復習語彙・表現
4. 直近のNext Session

構成：Learning Goals／Current Learning State／Current Weak Points（Issue・Evidence・Priority・Status）／Pronunciation Targets／Vocabulary to Review／Recent Sessions／Next Session。

---

## 5. セッションレポート

### 5.1 レポート生成プロンプト

Voice終了後、同じチャットで依頼する。

```markdown
# Create English Session Report

Based on the conversation above and the English learning context, create one Obsidian-compatible Markdown session report.

## Output structure
Use exactly this structure, with these headings and field names, in this order. Do not add, rename, or reorder sections or frontmatter properties (no `status`, etc.).

---
type: english-session
date: YYYY-MM-DD (actual session date)
duration_minutes: approximate number
set_type: L | S | F
skills: [listening, speaking, facilitation, pronunciation] (only those that apply)
---

# English Session - <Topic>

## Session Summary
- Topics: ...
- Communicated well: ...
- Struggled with: ...

## Important Corrections
(top 3-5; each one has all four fields, use "-" if a field does not apply)
### 1. <short label>
- Original:
- Corrected:
- Natural alternative:
- Explanation:

## Pronunciation Feedback
(only items that were actually pointed out or drilled in the conversation; one block per target; if none, write "No specific pronunciation feedback was given.")
### Target 1
- Expression:
- Observed issue: (specific sound, word stress, sentence stress, rhythm, linking, or intonation)
- Suggested technique:
- Practice example:
- Result after repetition: (improved / not improved / not checked)
- Confidence: high | medium | low

## Vocabulary and Expressions
| Expression | Meaning (Japanese) | Example |
|---|---|---|

## Known Weaknesses Observed
## New Potential Weaknesses
## Improvements
## Next Session
- Topic:
- Fluency exercise:
- Pronunciation exercise:
- Expressions to review:

## Proposed Learning State Updates
| Area | Proposed change (add / promote / lower / none) | Evidence |
|---|---|---|

## Source / Notes
- Material: (video title or type, or "ChatGPT-read script"; difficulty)
- Transcription uncertainty: low | medium | high, with a one-line reason
- Self-reported difficulties: (what I said about myself, not verified)

## Rules
- Do not invent acoustic details, scores, or facts. Do not write anything about pronunciation that was not said or drilled in the conversation.
- Do not address me as "you". Write neutral notes (e.g. "Summarized both points correctly").
- Known Weaknesses Observed: only weaknesses listed in the supplied Learning State that appeared again in this session, each with evidence (e.g. "Correction 2"). If none, write "None". My own statements about my difficulties go to Self-reported difficulties, not here.
- New Potential Weaknesses: only errors that occurred twice or more in this session, with the number of occurrences and the evidence. A single mistake stays in Important Corrections only.
- Improvements: only what was observed within this session or compared with the supplied context. Do not claim improvement over time without prior data.
- Next Session: each field is one line, because the first line is reused as the next session's opening message.
- Proposed Learning State Updates: at most 5 rows, each with evidence from this session. Do not write generic advice such as "continue practice". If nothing is justified, write "No update proposed." Do not overwrite past observations.
- Distinguish observations from uncertain assessments.

## Output format
- Output one complete Markdown document, ready to save in my Vault, inside a single Markdown code block so that formatting is preserved when copied.
- The first line must be `---`. The closing `---` directly follows the last property. No blank lines inside the frontmatter.
- Write list properties inline, e.g. `skills: [listening, speaking]`. Use `#`/`##`/`###` headings, `-` bullets, `|` tables, and `>` quotes. Do not use « » or a bare `---` line outside the frontmatter.
```

### 5.2 Sessionログのテンプレート

```markdown
---
type: english-session
date: YYYY-MM-DD
duration_minutes: 12
set_type: L | S | F
skills: [speaking, pronunciation]
---

# English Session - Topic

## Session Summary
- Topics:
- Communicated well:
- Struggled with:

## Important Corrections
### 1. Label
- Original:
- Corrected:
- Natural alternative:
- Explanation:

## Pronunciation Feedback
### Target 1
- Expression:
- Observed issue:
- Suggested technique:
- Practice example:
- Result after repetition: improved | not improved | not checked
- Confidence: high | medium | low

## Vocabulary and Expressions
| Expression | Meaning (Japanese) | Example |
|---|---|---|

## Known Weaknesses Observed
## New Potential Weaknesses
## Improvements
## Next Session
- Topic:
- Fluency exercise:
- Pronunciation exercise:
- Expressions to review:

## Proposed Learning State Updates
| Area | Proposed change (add / promote / lower / none) | Evidence |
|---|---|---|

## Source / Notes
- Material:
- Transcription uncertainty: low | medium | high, reason
- Self-reported difficulties:
```
