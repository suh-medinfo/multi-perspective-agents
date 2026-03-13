# multi-perspective-agents

Claude Code 用の多角的レビュー＆調査チーム サブエージェントセット。  
コーディングには複数視点レビュー、調べ物には課長→部下の自動パイプラインで対応。

## 特徴

- **コーディング用 3視点**: 批判（critic）・実務（pragmatist）・代替案（researcher）
- **調査チーム**: 係長が計画 → 係員が並列実行 → 監査員がチェック
- **自動オーケストレーション**: 「調べて」の一言でパイプライン全体が回る
- shogun/desengoku 不要。Claude Code ネイティブ機能のみで動作

## アーキテクチャ

### コーディング用

```
あなた → critic / pragmatist / researcher（並列レビュー）
```

### 調査チーム

```
あなた（課長）
  ↓ 「○○を調べて」
メインClaude（オーケストレーター）
  ↓
kakarichou（係長）→ 調査計画を出力
  ↓
kakariin（係員）× N → 並列で調査実行
  ↓
auditor（監査員）→ 結果の整合性・抜け漏れチェック
  ↓
メインClaude → 最終報告
```

## 前提条件

- Claude Code v1.0.60 以上（`claude --version` で確認）

## インストール

### 方法1: Claude Code に丸投げ（推奨）

Claude Code を起動して以下を貼り付ける:

```
このリポジトリの agents/ にある .md ファイル6つを ~/.claude/agents/ にコピーして。
次に skills/team-investigation/ を ~/.claude/skills/team-investigation/ にコピーして。
ディレクトリがなければ作成して。
完了したら claude agents で一覧を表示して確認して。
```

### 方法2: インストールスクリプト（PowerShell）

```powershell
git clone https://github.com/<your-username>/multi-perspective-agents.git
cd multi-perspective-agents
.\install.ps1
```

### 方法3: インストールスクリプト（bash）

```bash
git clone https://github.com/<your-username>/multi-perspective-agents.git
cd multi-perspective-agents
chmod +x install.sh && ./install.sh
```

### 方法4: 手動コピー

```bash
mkdir -p ~/.claude/agents ~/.claude/skills/team-investigation
cp agents/*.md ~/.claude/agents/
cp skills/team-investigation/SKILL.md ~/.claude/skills/team-investigation/
```

### 確認

```bash
claude agents
```

6つのエージェントが表示されればOK。

## エージェント一覧

### コーディング用（技術レビュー 3視点）

| エージェント | 役割 | model |
|:------------|:-----|:------|
| **critic** | 批判的レビュー。穴・リスクを探す | sonnet |
| **pragmatist** | 実務的レビュー。今できる最善手を提示 | sonnet |
| **researcher** | 代替案調査。他の選択肢を探す | opus |

### 調査チーム

| エージェント | 役割 | model |
|:------------|:-----|:------|
| **kakarichou** | 係長。調査計画の立案（実行しない） | opus |
| **kakariin** | 係員。個別調査タスクの正確な実行 | sonnet |
| **auditor** | 監査員。結果の整合性・抜け漏れチェック | sonnet |

### Skills

| スキル | 役割 |
|:------|:-----|
| **team-investigation** | 調査チームの自動オーケストレーション手順 |

## 使い方

### コーディング用

```
# 単独
criticサブエージェントでこのコードをレビューして

# 3視点並列
critic・pragmatist・researcherで並列にこの設計をレビューして
```

### 調査チーム（自動パイプライン）

一番シンプルな使い方。これだけで係長→係員→監査員のパイプラインが自動で回る:

```
チームで調べて: モバイルバッテリーを買いたい。
スマホとノートPC（USB-C PD）を充電したい。おすすめを教えて。
```

### 調査チーム（カスタマイズ）

```
# 監査なしで高速に
チームで調べて（監査なし）: FlaskとFastAPIの違い

# 係長だけ使う（計画だけ見たい）
kakarichouに、HISバックアップ戦略の調査計画を立てさせて

# 係員に直接指示（単純な調査）
kakariinに、requirements.txt のバージョン固定状況を確認させて
```

### 実行の流れ（調査チーム）

```
あなた: 「チームで調べて: モバイルバッテリーのおすすめ」

Claude Code:
  → kakarichou（係長）を起動... 調査計画を立案中
  
  【計画】
  Step 1: 充電規格（PD/QC）の整理      ← 並列
  Step 2: 飛行機持ち込み制限の確認      ← 並列
  Step 3: 条件に合う製品の選定・比較    ← Step 1,2 に依存

  → kakariin を2つ並列起動（Step 1, 2）
  → 完了後、kakariin で Step 3 を実行
  → auditor（監査員）で結果をチェック

  ## 調査報告
  ### 要旨
  ...（最終報告）
```

## トリガーテスト

スキル・エージェントが正しいタイミングで起動するか確認するためのテストケース。

### 起動すべきケース

```
✅ 「チームで調べて: モバイルバッテリーのおすすめ」  → team-investigation + kakarichou
✅ 「調査チームで検討して: FlaskとFastAPI」          → team-investigation + kakarichou
✅ 「criticでこのコードをレビューして」              → critic
✅ 「現実的にどうすべき？」                          → pragmatist
✅ 「他にやり方ある？」                              → researcher
✅ 「結果を検証して」                                → auditor
✅ 「このファイルの実装を確認して」                  → kakariin
```

### 起動すべきでないケース

```
❌ 「Pythonでforループの書き方は？」                 → どのエージェントも不要
❌ 「今日の天気は？」                                → どのエージェントも不要
❌ 「このバグを直して」                              → メインで対応（criticではない）
❌ 「調べて」（単純な1回質問）                       → kakarichouは不要、メインで対応
```

## ディレクトリ構成

```
multi-perspective-agents/
├── README.md
├── LICENSE
├── install.ps1
├── install.sh
├── agents/
│   ├── critic.md          # コーディング: 批判的レビュー
│   ├── pragmatist.md      # コーディング: 実務的レビュー
│   ├── researcher.md      # コーディング: 代替案調査
│   ├── kakarichou.md      # 調査チーム: 係長（計画立案）
│   ├── kakariin.md        # 調査チーム: 係員（調査実行）
│   └── auditor.md         # 調査チーム: 監査員（品質チェック）
├── skills/
│   └── team-investigation/
│       └── SKILL.md       # オーケストレーション手順
└── docs/
```

インストール後の配置:

```
~/.claude/
├── agents/
│   ├── critic.md
│   ├── pragmatist.md
│   ├── researcher.md
│   ├── kakarichou.md
│   ├── kakariin.md
│   └── auditor.md
└── skills/
    └── team-investigation/
        └── SKILL.md
```

## トークン消費の目安

| 方式 | コスト倍率 | 場面 |
|:-----|:----------|:-----|
| メイン単体 | 1x | 単純なタスク |
| Subagent 1つ | 約1.5〜2x | 単独レビュー・単独調査 |
| コーディング3視点並列 | 約3〜4x | 重要な設計判断 |
| 調査チーム（係長+係員+監査） | 約4〜6x | 本格的な調査 |
| 調査チーム（監査なし） | 約3〜5x | 軽めの調査 |

軽いタスクにはサブエージェントを使わない方が効率的。

## カスタマイズ

### エージェントの編集

```bash
code ~/.claude/agents/pragmatist.md   # お好みのエディタで
```

### モデルの変更

各 `.md` のフロントマター `model:` を変更:
- `opus` — 高精度（計画立案・深い調査向き）
- `sonnet` — バランス（レビュー・実行向き）
- `haiku` — 高速安価（単純作業向き）

### auditor の起動制御

デフォルトでは毎回起動。不要な場合は指示に「監査なし」を含める。  
team-investigation Skill を編集して既定動作を変更することも可能。

## アンインストール

```bash
# エージェント
rm ~/.claude/agents/{critic,pragmatist,researcher,kakarichou,kakariin,auditor}.md

# スキル
rm -rf ~/.claude/skills/team-investigation/
```

## License

MIT
