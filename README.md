# multi-perspective-agents

Claude Code 用の多角的レビュー サブエージェントセット。  
コードや調べ物に対して、複数の視点からレビュー・調査結果を返す。

## 特徴

- **コーディング用 3視点**: 批判（critic）・実務（pragmatist）・代替案（researcher）
- **調べ物用 課長→部下スタイル**: 係長（kakarichou）・係員（kakariin）
- 特定プロジェクトに紐づかないユーザーレベル構成
- shogun/desengoku 不要。Claude Code ネイティブ機能のみで動作

## 前提条件

- Claude Code がインストール済みであること
- バージョン 1.0.60 以上（`claude --version` で確認）

## インストール

### 方法1: Claude Code に丸投げ（推奨）

Claude Code を起動して以下を貼り付ける:

```
このリポジトリの agents/ ディレクトリにある .md ファイル5つを
~/.claude/agents/ にコピーして。ディレクトリがなければ作成して。
完了したら claude agents で一覧を表示して確認して。
```

### 方法2: 手動インストール（PowerShell）

```powershell
# 1. リポジトリをクローン
git clone https://github.com/hnabenabe/multi-perspective-agents.git
cd multi-perspective-agents

# 2. agents ディレクトリを作成（なければ）
New-Item -ItemType Directory -Force -Path "$env:USERPROFILE\.claude\agents"

# 3. エージェント定義をコピー
Copy-Item agents\*.md "$env:USERPROFILE\.claude\agents\"

# 4. 確認
claude agents
```

### 方法3: 手動インストール（Linux / macOS / WSL）

```bash
# 1. リポジトリをクローン
git clone https://github.com/<your-username>/multi-perspective-agents.git
cd multi-perspective-agents

# 2. エージェント定義をコピー
mkdir -p ~/.claude/agents
cp agents/*.md ~/.claude/agents/

# 3. 確認
claude agents
```

## インストール確認

```bash
claude agents
```

以下の5つが表示されればOK:

```
User agents:
  critic          - コードや設計の問題点・リスクを批判的に洗い出す
  pragmatist      - 現実的・実務的な観点から最善手を提示する
  researcher      - 代替案・別のアプローチを広く調査する
  kakarichou      - 調査タスクの中間管理。計画→調査→統合報告
  kakariin        - 個別の調査タスクを正確に実行する
```

## エージェント一覧

### コーディング用（技術レビュー 3視点）

| エージェント | 役割 | model | 起動の目安 |
|:------------|:-----|:------|:----------|
| **critic** | 批判的レビュー。穴・リスクを探す | sonnet | 「レビューして」「問題ない？」 |
| **pragmatist** | 実務的レビュー。今できる最善手を提示 | sonnet | 「現実的にどうすべき？」 |
| **researcher** | 代替案調査。他の選択肢を探す | opus | 「他にやり方ある？」 |

### 調べ物用（課長→係長・係員）

| エージェント | 役割 | model | 起動の目安 |
|:------------|:-----|:------|:----------|
| **kakarichou** | 係長。指示を分解→調査→結論ファーストで報告 | opus | 「調べて」「検討して」 |
| **kakariin** | 係員。個別調査を正確に実行、根拠付き報告 | sonnet | 「○○を確認して」 |

## 使い方

### 単独で使う

```
criticサブエージェントでこのコードをレビューして
```

```
kakarichouに、FlaskとFastAPIの違いを調べさせて
```

### 複数視点を並列で得る

```
critic・pragmatist・researcherの3つのサブエージェントで
並列にこの設計をレビューして、結果をまとめて
```

```
kakarichouとkakariinに並列で調査させて。
係長はライブラリの選択肢を整理、係員は既存コードの実装を洗い出して
```

### 自動委任

明示的に指定しなくても、タスク内容と description に基づいて
Claude Code が自動的に適切なサブエージェントに委任する場合がある。

## カスタマイズ

### エージェントの編集

```bash
# お好みのエディタで直接編集
code ~/.claude/agents/pragmatist.md
```

### エージェントの追加

`~/.claude/agents/` に新しい `.md` ファイルを追加するだけ。

```yaml
---
name: my-agent
description: このエージェントの説明。Claudeはここを読んで自動委任を判断する。
tools: Read, Grep, Glob, Bash
model: sonnet
---

システムプロンプトをここに書く。
```

### Skill を持たせる

```yaml
---
name: kakarichou
skills:
  - hospital-network-rules
  - vendor-email-format
---
```

### モデルの変更

フロントマターの `model:` を変更:

- `opus` — 高精度（調査・設計向き）
- `sonnet` — バランス（レビュー・日常作業向き）
- `haiku` — 高速安価（単純作業向き）

## ディレクトリ構成

```
multi-perspective-agents/
├── README.md
├── agents/
│   ├── critic.md
│   ├── pragmatist.md
│   ├── researcher.md
│   ├── kakarichou.md
│   └── kakariin.md
└── docs/
    └── architecture.md    # 全体像の補足資料（任意）
```

## トークン消費の目安

| 方式 | コスト倍率 | 推奨場面 |
|:-----|:----------|:---------|
| メイン単体 | 1x | 単純なタスク |
| Subagent 1つ | 約1.5〜2x | 重い調査・レビュー |
| Subagent 3つ並列 | 約3〜4x | 多角的レビュー（重要判断時） |

軽いタスクにはSubagentを使わない方がトークン効率が良い。

## アンインストール

```powershell
# Windows
Remove-Item "$env:USERPROFILE\.claude\agents\critic.md"
Remove-Item "$env:USERPROFILE\.claude\agents\pragmatist.md"
Remove-Item "$env:USERPROFILE\.claude\agents\researcher.md"
Remove-Item "$env:USERPROFILE\.claude\agents\kakarichou.md"
Remove-Item "$env:USERPROFILE\.claude\agents\kakariin.md"
```

```bash
# Linux / macOS
rm ~/.claude/agents/{critic,pragmatist,researcher,kakarichou,kakariin}.md
```

## 動作環境

- Claude Code v1.0.60+
- Windows / macOS / Linux（WSL含む）

## License

MIT
