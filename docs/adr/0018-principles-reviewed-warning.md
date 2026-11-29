# 0018. 設計原則と予算を守り、reviewed の期限切れは CI では警告にしてリリースで止める

- Status: Accepted
- 日付: 2026-11-29
- 関連: docs/design/2026-11-trim-rituals.md、docs/adr/0009-design-principles.md（これを置き換える）、docs/adr/0015-github-release.md、docs/adr/0017-vision-and-retirement.md

## Context（背景）
- ADR 0009 は、原則 1〜4（軽さ・純正優先・速やかな撤去・ツール非依存）と予算を決め、予算を CI（push と PR）で機械的に確かめるとした。予算の 1 つ「reviewed は実行日から 60 日以内」が切れると、関係の無い PR も赤になる。ADR 0009 はこれを、見直しを強制するための意図した挙動としていた。
- ADR 0017 は、作者の道具として役に立たない運営の儀式を削る方向にすると決め、その例として、reviewed の期限切れで CI を失敗にしないこと（警告だけにすること）を予定に挙げた。スキル数と guide.md の行数の予算は、今までどおり CI で止める。
- ADR 0017 は同時に、警告にすると見直しの強制が弱まり、撤去が遅れるおそれがあると書き、その代わりの仕組みをデザインドキュメントで決めるとした。
- 週 1 回の見直しの Routine（docs/review-routine.md）がすでに動いている。予算チェックを実行し、0 以外で終わったときなどに Issue を立てる。
- ADR 0017 は GitHub Release の作成をやめることも予定に挙げていた。リリースのたびに作者が通る手順は、Release を続ければ、見直しの関門として使える。

## Decision（決定）
- ADR 0009 の原則 1〜4 を、そのまま引き継ぐこと。
  - 原則 1（軽さ）: 人間の承認は「設計の承認」と「PR」の 2 回までにすること。規模の判断に迷ったら軽い方を選び、必要になったら上げること。
  - 原則 2（純正優先）: 純正機能で代替できるものを作らないこと。スキル・エージェント・設定・補助ファイルを足すときは、デザインドキュメントに「純正で代替できない理由」と retire-when を書くこと。
  - 原則 3（速やかな撤去）: すべてのスキルとエージェントのフロントマターに `retire-when` と `reviewed` を持たせること。週 1 回の見直しで、純正機能の更新と突き合わせること。
  - 原則 4（ツール非依存）: 成果物（デザインドキュメント・ADR）は素の Markdown にし、特定のツールの形式に依存させないこと。
- 予算として、次を守ること。
  - スキル（`plugins/sdd/skills/*/SKILL.md`）とエージェント（`plugins/sdd/agents/*.md`）は合わせて 6 以下にすること。
  - `plugins/sdd/skills/ask/guide.md` は 160 行以下にすること。
  - `reviewed` の日付は、実行日から 60 日以内に保つこと。
- 予算は `.github/scripts/check-principles.sh` で機械的に確かめること。重さは次のとおりにすること。
  - CI（push と PR）: スキルとエージェントの数、guide.md の行数、`retire-when` と `reviewed` が無いこと、`reviewed` が日付として読めないことは、失敗にすること。`reviewed` の 60 日超えは警告（`WARN:` の行と、GitHub Actions の `::warning::` の注釈）にとどめ、失敗にしないこと。
  - リリース: `release-notes.sh --create` は、`check-principles.sh --strict` で警告も違反として確かめ、違反があれば Release を作らずに止まること。
  - 週 1 回の見直し: 予算チェックの出力に `WARN:` があれば、Issue を立てる（か追記する）こと。
- GitHub Release の作成（ADR 0015）は続けること。ADR 0017 の予定の「Release の作成をやめる」は行わない。
- 原則と予算を変えるときは、新しい ADR でこの ADR を Superseded にすること。予算の超過を、この ADR を変えずに認めないこと。

## Consequences（結果）
- `reviewed` が切れても、関係の無い PR は赤にならない。見直しの結果は、今までどおり `reviewed` の日付を更新する 1 行の変更で反映する。
- 期限切れは、週 1 回の Issue で作者に届く。直さないとリリースできないので、見直しが無期限に遅れることは無い。ただし、リリースしない期間が長いと、Issue だけが頼りになる。
- Release を続けるので、リリースの手順（Release の作成）は残る。作者の道具として、見直しの関門という役目を持つ。
- スキル数と guide.md の行数の予算は、今までどおり CI で止まる。
- リリースの関門は、版によらず、実行した時点の作業ツリーの `reviewed` で判定する。古いタグに Release をさかのぼって作るときも、`reviewed` が期限内である必要がある。`--create` は、タグを付けたコミットで、未コミットの変更が無い状態で実行する。
- ADR 0009 の Consequences にある既知の違反は、ADR 0010・0011 で解消済みであり、引き継ぐものは無い。
- ADR 0009 は Superseded になる。CLAUDE.md の設計原則の正本は、この ADR になる。
- 検討した代替案と、採らなかった理由:
  - 週 1 回の Issue だけ: 知らせは届くが、放っておいても何も止まらず、撤去が遅れうる。
  - リリースの関門だけ: リリースしない間は気づけない。
  - 期限切れを CI の失敗のままにする: 関係の無い PR が赤になる儀式が残る（ADR 0017）。
  - Release をやめる（ADR 0017 の予定どおり）: 作者が必ず通る関門が無くなり、見直しの強制を別に作る必要がある。

## 検証方法（任意）
- `bash .github/scripts/check-principles.sh` が 0 で終わること。
- `CHECK_TODAY=2027-03-01 bash .github/scripts/check-principles.sh` が `WARN:` を出して 0 で終わり、`--strict` を付けると 1 で終わること。
- `grep -n 'check-principles.sh --strict' .github/scripts/release-notes.sh` の結果が 1 件以上であること。
- `grep -n 'WARN' docs/review-routine.md` の結果が 1 件以上であること。
- `grep -n '0018' CLAUDE.md` の結果が 1 件以上であること。
