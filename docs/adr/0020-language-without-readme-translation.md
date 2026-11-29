# 0020. 言語は純正の language 設定と CLAUDE.md の規約に任せ、README の訳は置かない

- Status: Accepted
- 日付: 2026-11-29
- 関連: docs/design/2026-11-trim-rituals.md、docs/adr/0010-native-language.md（これを置き換える）、docs/adr/0018-vision-and-retirement-keep-release.md

## Context（背景）
- ADR 0010 は、言語を純正の `language` 設定と CLAUDE.md の規約に任せると決め、ADR 0006 から引き継いだ規約の 1 つとして、README の日本語訳 README.ja.md を置き、正本と同じ変更で更新するとした。訳を保守する対象は README.ja.md だけになっていた。
- README.md を変えるたびに訳を直す手間は、PR テンプレートの確認項目や CONTRIBUTING.md の案内にも広がっている。
- ADR 0018 は、作者の道具として役に立たない運営の儀式を削る方向にすると決め、その例として README.ja.md の削除を予定に挙げた。作者は README.md（英語）を読める。

## Decision（決定）
- README の訳（README.ja.md）を置かないこと。README.md は英語だけで書くこと。
- ADR 0010 の決定のうち、次をそのまま引き継ぐこと。
  - プラグインは言語の設定（`userConfig`）を持たないこと。スキルとエージェントは、会話の言語を指定しないこと。会話の言語は、本体の `language` 設定と Claude の既定の振る舞いに任せること。
  - スキルが生成するファイル（CLAUDE.md・デザインドキュメント・ADR）とコミットメッセージ・PR の本文は、プロジェクトの CLAUDE.md（または AGENTS.md）の規約の言語で書くこと。規約が無ければ会話の言語で書くこと。
  - テンプレートなどスキルの補助ファイルは、英語の 1 本だけを置くこと。言語ごとの補助ファイル（`.ja.md`）を置かないこと。生成するときは見出しを書く言語に訳してよいが、現在地の判定に使う記法（`- Status: Draft | Approved | Implemented`、`- [ ]` / `- [x]`）は訳さないこと。
  - SKILL.md とエージェント定義（本文・description・argument-hint）は英語で書くこと。
  - 利用者向けの文書（README.md・CHANGELOG.md・guide.md・マニフェストの description）は英語で書くこと。
  - 開発用の文書（CLAUDE.md・docs/design/・docs/adr/）は日本語で書くこと。
  - `/sdd:ask` の判断基準の正本は `plugins/sdd/skills/ask/guide.md` の 1 か所に置くこと。
  - スキルは補助ファイルを `${CLAUDE_SKILL_DIR}` の下から Read ツールで読むこと。`..` を含むパスやシェル展開で、スキルのディレクトリの外を読まないこと。
  - README には guide の表や手順を重複させず、guide へのリンクだけを置くこと。
  - 各スキルの実行手順の正本はそれぞれの SKILL.md とし、guide には使い分けと流れを書くこと。

## Consequences（結果）
- 訳を保守する対象が無くなる。README.md を変えるときに訳を直す手間と、訳の更新の漏れが無くなる。
- 日本語だけを読む利用者には、README が読みにくくなる。ADR 0018 のとおり、利用者を増やすための作業は目的にしない。
- 既存の README.ja.md へのリンク（外部のページなど）は切れる。
- スキルのディレクトリの外を読まない決定は、純正の機能でスキルのディレクトリの外を安全に読めるようになったら見直す（ADR 0010 から引き継ぐ）。
- ADR 0010 は Superseded になる。

## 検証方法（任意）
- `test ! -e README.ja.md` が成功すること。
- `grep -rnE 'user_config|\.ja\.md' plugins/` の結果が 0 件であること。
- `grep -c userConfig plugins/sdd/.claude-plugin/plugin.json` の結果が 0 であること。
- `grep -n 'Status: Draft | Approved | Implemented' plugins/sdd/skills/design/template.md` の結果が 1 件であること。
- `` grep -rnE '\.\./|!`' plugins/ `` の結果が 0 件であること（ADR 0010 から引き継ぐ）。
