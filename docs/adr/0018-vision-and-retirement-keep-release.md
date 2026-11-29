# 0018. sdd-lite は作者の道具を第一にし、純正が追いついたら規約と雛形だけを残して撤去する（GitHub Release は続ける）

- Status: Accepted
- 日付: 2026-11-29
- 関連: docs/adr/0017-vision-and-retirement.md（この ADR で Superseded）、docs/adr/0009-design-principles.md、docs/adr/0001-record-architecture-decisions.md、docs/adr/0002-distribute-as-plugin.md、docs/adr/0008-main-protection-and-distribution.md、docs/adr/0010-native-language.md、docs/adr/0015-github-release.md

## Context（背景）
- ADR 0017 は、sdd-lite のビジョンと終わり方を決めた。その「今後の予定」には、運営の儀式を削る例として「GitHub Release の作成をやめる（ADR 0015）」が入っていた。
- 作者は、GitHub Release をリリースの管理に使っており、続けたい。Release は作者の道具として役に立っているので、削るべき儀式ではない。
- ADR 0001 により、Accepted の ADR の Decision は書き換えられない。そのため、Release の項目だけを外した内容で 0017 を置き換える。
- 0017 の他の背景は、そのまま引き継ぐ。ADR 0009 は「どう作るか」を決めたが、「何のために作り、どこで終えるか」は書かれていなかった。そのため、README の日本語訳（ADR 0010）や、reviewed の期限切れによる CI の失敗（ADR 0009）のような運営の作業が、作者の道具として要るかを判断する物差しが無かった。
- 作者は sdd-lite を、個人のリポジトリと実案件で使っている。リポジトリによっては、デザインドキュメントと ADR を git の外に置きたい場合がある。

## Decision（決定）
- 目的: sdd-lite は、まず作者自身の道具とすること。個人のリポジトリと実案件で使えることを優先すること。公開は「助かる人がいるならよい」という位置づけにとどめ、利用者を増やすための作業を目的にしないこと。
- 終わり方: 純正機能が追いついたら、スキルとエージェントを撤去すること（ADR 0009 の原則 3 と retire-when に沿う）。最後に残すのは、デザインドキュメントと ADR の規約、CLAUDE.md の雛形だけにすること。
- 守りと儀式の区別:
  - セキュリティの守りは、個人の公開 OSS でも残すこと。具体的には、Ruleset（ADR 0008）、Actions の設定と fork からの PR の実行承認、公開物のチェック（`.github/scripts/check-public-files.sh`）である。
  - 作者の道具として役に立たない運営の儀式は削る方向にすること。新しく足さないこと。
  - GitHub Release の作成（ADR 0015）は、作者のリリース管理に使うので儀式に含めず、続けること。
- 外部の PR と要望: ADR 0009 の原則と予算に沿っていれば、作者が使わない機能でも受け入れてよい。原則か予算に反するものは受け入れないこと。
- 今後の予定（この ADR では実施しない。既存の ADR の Status も変えない。それぞれ別のデザインドキュメントで扱い、必要ならそこで新しい ADR を起こして既存の ADR を Superseded にする）:
  - 運営の儀式を削る。
    - README.ja.md を削除する（ADR 0010 などにある README の訳の規約）。
    - reviewed の 60 日の期限切れでは CI を失敗にせず、警告だけにする（ADR 0009）。スキル数と guide.md の行数の予算は、今までどおり CI で止める。
  - デザインドキュメントと ADR の置き場所を、CLAUDE.md で指定できるようにする。指定が無ければ docs/ のままにする。git の外も指定できるようにする。

## Consequences（結果）
- 機能や作業を足すかどうかを、「作者の道具として要るか」「セキュリティの守りか」で判断できる。ADR 0009 の「どう作るか」と、この ADR の「何のために作り、どこで終えるか」の 2 つが物差しになる。
- 公開の利用者向けの作業（訳・告知など）は、優先度が下がる。作者が使わない機能は、外部の PR があれば入るが、作者からは足さない。
- GitHub Release は、ADR 0015 と CLAUDE.md の手順のとおりに続ける。0017 にあった「Release をやめる」という予定は無くなる。0017 の検証方法は、この ADR の検証方法に引き継ぐ。
- 撤去の最終形では、プラグイン（スキル・エージェント・マニフェスト）が無くなる。その時点で、配布の方法（ADR 0002・0008）と Release の扱いを見直す ADR が要る。今はスキルの中にある規約と雛形（design・adr のテンプレート、init の CLAUDE.md の雛形）の置き場所も、その ADR で決める。
- reviewed の期限切れを警告だけにすると、見直しを強制する仕組み（ADR 0009 の原則 3）が弱まり、撤去が遅れるおそれがある。代わりの仕組みは、そのデザインドキュメントで決める。
- この ADR を起票した時点では、ADR 0010・0009 は Accepted のままであり、これまでどおり守る。今後の予定は、別のデザインドキュメントが承認されるまで実施しない。
- 置き場所を git の外にできるようにすると、`/sdd:ask` と `/sdd:ship` の現在地の判定（docs/design/ の Status など）や、ADR 0001 の「docs/adr/ に連番の ADR がある」という前提に影響が出る。これはそのデザインドキュメントで扱う。
- 追記（2026-11-29）: 今後の予定の 1 つ目（運営の儀式を削る）は、docs/design/2026-11-trim-rituals.md で扱った。README.ja.md の削除は ADR 0020 で、reviewed の期限切れの警告化と、その代わりの仕組み（週 1 回の見直しの Issue と、Release の作成の関門）は ADR 0019 で行った。
- 追記（2026-11-29）: 今後の予定の 2 つ目（置き場所の指定）は、docs/design/2026-11-doc-locations.md と ADR 0021 で行った。ADR 0001 と ADR 0020 は Superseded にせず、0021 で関係を書いた。

## 検証方法（任意）
- `grep -n '0018' CLAUDE.md` の結果が 1 件以上であること。
- `grep -n '^- Status: Superseded by 0018' docs/adr/0017-vision-and-retirement.md` の結果が 1 件であること。
- `bash .github/scripts/check-principles.sh` が 0 で終わること（この ADR で予算は変えない）。
