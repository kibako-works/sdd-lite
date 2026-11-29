# 運営の儀式を削る（README の訳の廃止と reviewed の期限切れの警告化）

- Status: Implemented
- 作成日: 2026-11-29
- 関連 ADR: docs/adr/0018-vision-and-retirement-keep-release.md（ADR 0017 を置き換えたビジョンの ADR）、docs/adr/0009-design-principles.md（T1 で Superseded にする）、docs/adr/0010-native-language.md（T2 で Superseded にする）、docs/adr/0015-github-release.md（続ける）、docs/adr/0019-…（T1 で起票）、docs/adr/0020-…（T2 で起票）

## 1. 背景と目的
- ADR 0018（ADR 0017 を置き換えたビジョンの ADR）は「今後の予定」の 1 つ目として、運営の儀式を削ると決めた。この設計ではそのうち 2 つを行う。
  - README.ja.md を削除する。訳を README.md と同じ変更で直す手間は、作者の道具として役に立っていない（ADR 0010 の規約）。
  - reviewed の 60 日の期限切れでは CI を失敗にせず、警告にする。期限切れのせいで、関係の無い PR まで赤になっている（ADR 0009）。
- GitHub Release の作成は、ADR 0018 のとおり続ける（ADR 0015）。リリースの手順を、見直しの関門に使う（4 を参照）。
- 警告にすると、見直しを強制する仕組み（ADR 0009 の原則 3）が弱まる。代わりに次の 2 つを置く。
  - 通知：週次の見直し Routine（docs/review-routine.md）が、警告を見つけたら Issue を立てる。
  - 関門：`release-notes.sh --create` は、reviewed の期限切れがあると Release を作らずに止まる。
- 成功の定義：
  - reviewed が 60 日を超えても CI は成功し、警告が出る。
  - スキル数と guide.md の行数の予算を超えたら、今までどおり CI が失敗する。
  - reviewed が期限切れのままではリリースできない。期限切れは週次の Issue で作者に届く。
  - README.ja.md と、それを前提にした規約がリポジトリから無くなる。

## 2. スコープ
- やること：
  - ADR 0019（0009 を置き換える）と ADR 0020（0010 を置き換える）の起票。0009・0010 の Status の更新と、ビジョンの ADR 0018 への追記。
  - `.github/scripts/check-principles.sh`：期限切れを WARN にし、`--strict` を足す。
  - `.github/scripts/release-notes.sh`：`--create` のときに `check-principles.sh --strict` を先に実行する。
  - `docs/review-routine.md`：WARN があれば Issue を立てる。正本の参照を 0019 にする。
  - `.github/workflows/validate.yml`：ステップの名前の ADR 番号だけを直す。
  - README.ja.md の削除と、README.md・CONTRIBUTING.md・PR テンプレート・CLAUDE.md から訳の規約を消す。
  - plugin.json を 0.7.2 にし、CHANGELOG.md に追記する。
- やらないこと（Non-goals）：
  - GitHub Release の廃止（ADR 0015 は続ける）。
  - デザインドキュメントと ADR の置き場所の指定（ADR 0018 の予定の 2 つ目。別のデザインドキュメントで扱う）。
  - スキル・エージェントの追加と削除、予算の数値（6・160 行・60 日）の変更。
  - Routine（scheduled task）の設定の変更。プロンプトは「docs/review-routine.md に従う」だけなので、手順書を直せば済む。
  - タグ付けと Release の作成（マージの後に作者が行う）。
  - 過去のデザインドキュメントと CHANGELOG の過去の節の書き換え。

## 3. 要件
- REQ-1：`check-principles.sh` は、reviewed が 60 日を超えたスキル・エージェントを `WARN:` の行で出し、それ以外に違反が無ければ 0 で終わること。GitHub Actions の中（`GITHUB_ACTIONS=true`）では、同じ内容を `::warning::` の注釈でも出すこと。
- REQ-2：スキルとエージェントの合計数、guide.md の行数、retire-when と reviewed が無いこと、reviewed が日付として読めないことは、今までどおり `NG:` にして 1 で終わること。
- REQ-3：`check-principles.sh --strict` は、WARN も違反として数え、1 で終わること。
- REQ-4：`release-notes.sh --create X.Y.Z` は、Release を作る前に `check-principles.sh --strict` を実行し、0 以外なら `gh` を呼ばずに 0 以外で終わること。表示だけ（`--create` なし）のときは実行しないこと。
- REQ-5：docs/review-routine.md の手順で、予算チェックの出力に `WARN:` があるときも Issue を立てる（か追記する）こと。
- REQ-6：README.ja.md が無いこと。README.md・CONTRIBUTING.md・`.github/pull_request_template.md`・CLAUDE.md に README.ja.md と README の訳の規約が残っていないこと。
- REQ-7：ADR 0019 が ADR 0009 の原則 1〜4 と予算を引き継ぎ、reviewed の扱い（CI では警告、リリースでは止める、週次の Issue）と、Release の作成を関門に使う理由を書いていること。ADR 0009 の Status が `Superseded by 0019` であること。
- REQ-8：ADR 0020 が ADR 0010 の決定を、README の訳の規約を除いて引き継いでいること。ADR 0010 の Status が `Superseded by 0020` であること。
- REQ-9：CLAUDE.md の設計原則の正本が ADR 0019 を指し、予算の書き方が REQ-1〜4 と合っていること。
- 非機能要件：
  - validate.yml のセキュリティの制約（トリガー、権限、SHA の固定）を変えないこと。
  - shellcheck を通ること。bash 3.2（macOS）でも動くこと（既存の配慮を崩さない）。
  - `check-public-files.sh` を通ること。

## 4. 設計
- 全体の方針：
  - 期限切れの判定は check-principles.sh の 1 か所に置いたまま、重さだけを呼び出し側で変える。CI は既定（警告）、リリースは `--strict`（止める）、週次の Routine は出力の `WARN:` を見て Issue を立てる。
  - リリースを関門にするのは、Release を続ける（ADR 0015）ので、作者が必ず通る手順だからである。期限切れを直すまでリリースできないが、日々の PR は止まらない。
- check-principles.sh：
  - `warn()` を足す。`WARN: <パス>: reviewed N days ago (...)` を出し、`warnings` を数える。`GITHUB_ACTIONS=true` なら `::warning file=<パス>::...` も出す。
  - 引数は `[--strict] [リポジトリのルート]`。`--strict` なら、終わりで `warnings` を `failures` に足す。
  - 終わりの表示：違反があれば今までどおり件数と ADR 0019 への案内を出して 1。警告だけなら件数と「update reviewed after checking retire-when」の案内を出して 0。
- release-notes.sh：
  - `--create` の分岐で、`topmost` の計算より前に `bash .github/scripts/check-principles.sh --strict` を実行する。失敗したら「Release not created」を出して 1 で終わる。
- review-routine.md：4 の Issue を立てる条件に「1 の出力に `WARN:` の行がある」を足し、「予算チェックが 0 以外で終わった」と並べる。冒頭の正本を 0019 にする。
- ADR：
  - 0019「設計原則と予算を守り、reviewed の期限切れは CI では警告にしてリリースで止める」。0009 の Decision を引き継ぎ、予算の reviewed の項と「予算は CI で確かめる」の項を書き換える。Release の作成（ADR 0018 で続けると決めた）を見直しの関門に使うことを書く。
  - 0020「言語は純正の language 設定と CLAUDE.md の規約に任せる（README の訳は置かない）」。0010 の Decision を引き継ぎ、README.ja.md の項を「README は英語だけにする」に替える。
  - ビジョンの ADR 0018 には、追記として「予定の 1 つ目を 0019・0020 で行った」を足す。0018 の Status は Accepted のまま。
- 検討した代替案と採らなかった理由（ADR 0019 に書く）：
  - 週次の Routine の Issue だけ：知らせは届くが、放っておいても何も止まらず、撤去が遅れうる。
  - リリースの関門だけ：リリースしない間は気づけない。
  - 期限切れを CI の失敗のままにする：関係の無い PR が赤になる儀式が残る（ADR 0018）。
  - 0009 と 0010 を 1 本の ADR で置き換える：原則と言語という別の主題が混ざる。

## 5. 実装タスク
- [x] T0: この計画を docs/design/2026-11-trim-rituals.md として保存し、Status を Approved にし、このタスクにチェックを付ける
- [x] T1: /sdd:adr で ADR 0019 を起票し、ADR 0009 の Status を `Superseded by 0019` にする（要件：REQ-7）
- [x] T2: /sdd:adr で ADR 0020 を起票し、ADR 0010 の Status を `Superseded by 0020` にする。ビジョンの ADR 0018 に追記する（要件：REQ-8）
- [x] T3: check-principles.sh に WARN と `--strict` を入れ、validate.yml のステップ名を 0019 にする（要件：REQ-1・REQ-2・REQ-3）
- [x] T4: release-notes.sh の `--create` で `check-principles.sh --strict` を先に実行する（要件：REQ-4）
- [x] T5: docs/review-routine.md の Issue の条件と正本の参照を直す（要件：REQ-5）
- [x] T6: README.ja.md を削除し、README.md（先頭のリンク、ADR 0010 へのリンクを 0020 に、How to retire の「English and Japanese」）、CONTRIBUTING.md の Language、PR テンプレートの README.ja の行を直す（要件：REQ-6）
- [x] T7: CLAUDE.md の設計原則の正本・予算・よく使うコマンド・コーディング規約を 0019・0020 に合わせる（要件：REQ-6・REQ-9）
- [x] T8: plugin.json を 0.7.2 にし、CHANGELOG.md に 0.7.2 の節（README.ja.md の削除、期限切れの警告化、リリース時の確認）を足す

### 承認後の進め方
- 承認は、ここに書いた変更と、/sdd:ship の push と PR の作成の直前までを、事前に許可したものとして扱う。
- 止まるのは次のときだけにする：承認が要る ADR の案、Accepted な ADR とのぶつかり、要件の不足や矛盾と計画の外の作業、設計の変更が要るテストの失敗、戻しにくい操作や外から見える操作（公開など）、push と PR の作成の直前。
- タスクごとに確認を通したら、作業ブランチ（claude/festive-knuth-feqbnd）にローカルでコミットする。

## 6. テストと確認
- REQ-1・REQ-2・REQ-3：
  - `bash .github/scripts/check-principles.sh` が `OK` で 0。
  - `CHECK_TODAY=2027-03-01 bash .github/scripts/check-principles.sh` が `WARN:` を出して 0。`GITHUB_ACTIONS=true` を付けると `::warning` も出る。
  - `CHECK_TODAY=2027-03-01 bash .github/scripts/check-principles.sh --strict` が 1。
  - スクラッチにリポジトリを写し、スキルを 7 つにする・guide.md を 161 行にする・reviewed を消す、のそれぞれで、既定でも 1 になる。
- REQ-4：スクラッチの PATH に呼ばれたら記録するだけの偽の `gh` を置き、`CHECK_TODAY=2027-03-01 bash .github/scripts/release-notes.sh --create 0.7.2` が 1 で終わり `gh` が呼ばれないこと。期限内の日付では偽の `gh` が呼ばれること。`--create` なしでは期限切れでも本文が表示されること。
- REQ-5：`grep -n 'WARN' docs/review-routine.md` が 1 件以上。
- REQ-6：`test ! -e README.ja.md` と、`grep -rn 'README.ja' --exclude-dir=.git . | grep -v '^./docs/'` の結果が CHANGELOG の過去の節だけであること。
- REQ-7・REQ-8・REQ-9：`grep -n 'Status' docs/adr/0009-*.md docs/adr/0010-*.md` が Superseded を示すこと。`grep -n '0019' CLAUDE.md` が 1 件以上。
- 全体：`shellcheck .github/scripts/*.sh`、`bash .github/scripts/check-public-files.sh`、`claude plugin validate --strict .` が通ること。

## 7. 未決事項
- なし（代わりの仕組みは「週次の Issue とリリースの関門の両方」、ADR は「0019 と 0020 の 2 本」に決めた）。
