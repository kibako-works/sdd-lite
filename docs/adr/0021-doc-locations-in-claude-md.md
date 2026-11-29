# 0021. デザインドキュメントと ADR の置き場所を CLAUDE.md で指定できるようにする

- Status: Accepted
- 日付: 2026-11-29
- 関連: docs/design/2026-11-doc-locations.md、docs/adr/0018-vision-and-retirement-keep-release.md、docs/adr/0001-record-architecture-decisions.md、docs/adr/0019-principles-reviewed-warning.md、docs/adr/0020-language-without-readme-translation.md

## Context（背景）
- ADR 0018 は「今後の予定」の 2 つ目として、デザインドキュメントと ADR の置き場所を CLAUDE.md で指定できるようにし、指定が無ければ docs/ のまま、git の外も指定できるようにすると決めた。作者は実案件で、これらを共有のリポジトリに残したくない場合がある。
- スキルとエージェントは `docs/design/` と `docs/adr/` を決め打ちしている。`/sdd:ship` の区分 B は「差分が ADR を足したか」で判定しており、git の外に置いた ADR は差分に出ない。
- ADR 0001 は「docs/adr/ に連番の ADR を起票する」と決めている。ADR 0020（0010・0003 から引き継ぎ）は「スキルから `..` を含むパスやシェル展開で、スキルのディレクトリの外を読まない」と決めている。
- ADR 0020 は、プラグインに設定（`userConfig`）を持たせず、言語を CLAUDE.md の規約に任せると決めている。

## Decision（決定）
- 指定の形: CLAUDE.md の雛形の「Design decisions」に `- Design docs: docs/design/` と `- ADRs: docs/adr/` の 2 行を置くこと。スキルとエージェントは、CLAUDE.md（または AGENTS.md）の中の同じ役目の行（言語を問わない）が示す場所を使い、無ければ `docs/design/` と `docs/adr/` を使うこと。設定を解析する仕組みやプラグインの設定は作らないこと。
- パスは、プロジェクトのルートからの相対パス、絶対パス、`~/` で始まるパスのどれでもよいこと。リポジトリの外のディレクトリは、純正の `/add-dir` か `permissions.additionalDirectories` で読めるようにするよう案内すること。
- 「外」の定義: 絶対パスがプロジェクトの git の作業ツリー（`git rev-parse --show-toplevel`）の下に無い場所、または git に無視される（`git check-ignore`）場所とすること。
- 現在地と区分の判定:
  - Status と未チェックのタスクを grep する判定（`/sdd:ask`、`/sdd:ship` の区分 A）は、場所によらず同じ方法で行うこと。
  - `/sdd:ship` の区分 B は、ADR の場所が外でなければ今までどおり差分で判定すること。外なら、基準のコミット（既定のブランチとの merge-base。既定のブランチの上なら upstream、upstream が無ければ HEAD）の時刻より後に更新された ADR があるかで判定し、見つけた ADR を全文読むこと。
- 外に置いた文書とコミット・PR: `/sdd:ship` は、外の場所にあるファイルをステージもコミットもしないこと。コミットメッセージと PR の本文に、そのパス・リンク・題名・引用を書かず、変更の内容だけを書くこと。外の場所が別の git リポジトリでも、そこへコミットや push をしないこと。リポジトリの中の文書は、今までどおり PR の本文にリンクを書くこと。
- ADR 0001 との関係: ADR 0001 はこのリポジトリの決定であり、このリポジトリは docs/adr/ のまま使うので矛盾しない。利用者のプロジェクトに作る ADR 0001 は、雛形（`plugins/sdd/skills/init/adr-0001.md`）で場所を「CLAUDE.md で指定した ADR の場所（既定は docs/adr/）」と書く。ADR 0001 は Superseded にしない。
- ADR 0020 との関係: スキルのディレクトリの外を読まない決定は、スキル自身の補助ファイルの読み方の決定と解すること。デザインドキュメントと ADR は、今も docs/ にあるとおりプロジェクトのデータであり、利用者が CLAUDE.md で指定した場所を読むのはこの決定の対象外とする。プラグインのファイルには、今までどおり `..` を含むパスもシェル展開も書かないこと。ADR 0020 は Superseded にしない。

## Consequences（結果）
- CLAUDE.md の 2 行で、デザインドキュメントと ADR を共有のリポジトリの外に置ける。指定が無いプロジェクトの振る舞いは変わらない。
- 外の ADR の判定は更新日時に頼るので、同じ時期の別の作業で更新した ADR を拾うことがある。その場合も区分は重い側（B）に寄るだけで、軽くなることは無い。
- 外の文書は PR に出ないので、レビューする人は設計の根拠を PR から辿れない。外に置く理由（共有のリポジトリに残したくない）を優先する。
- 外の文書の版の管理と共有は、利用者が自分で行う。
- リポジトリの外のディレクトリを読み書きするたびに、権限の確認が出ることがある。純正の設定で許可する。
- 検討した代替案と、採らなかった理由:
  - 外のときの区分 B を毎回たずねる: 確実だが `/sdd:ship` の途中で止まり、軽さ（ADR 0019 の原則 1）に反する。
  - 会話で `/sdd:adr` を使ったかで判断する: コンテキストが要約されると落ちる。
  - 外の文書の題名だけを PR に書く: 外に置く理由に反しうる。
  - 専用の見出し（`# SDD locations`）で指定する: 雛形が長くなる。
  - プラグインの設定（`userConfig`）で指定する: ADR 0020 と同じ理由で、純正の CLAUDE.md に任せる。

## 検証方法（任意）
- `grep -n 'Design docs:' plugins/sdd/skills/init/claude-md-template.md` と `grep -n 'ADRs:' plugins/sdd/skills/init/claude-md-template.md` の結果がそれぞれ 1 件であること。
- `grep -n 'outside the repository' plugins/sdd/skills/ship/SKILL.md` の結果が 1 件以上であること。
- `` grep -rnE '\.\./|!`|\$\(' plugins/ `` の結果が 0 件であること（ADR 0020）。
- `bash .github/scripts/check-principles.sh` が 0 で終わること（ADR 0019）。
