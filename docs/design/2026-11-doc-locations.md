# デザインドキュメントと ADR の置き場所を CLAUDE.md で指定できるようにする

- Status: Implemented
- 作成日: 2026-11-29
- 関連 ADR: docs/adr/0018-vision-and-retirement-keep-release.md（今後の予定の 2 つ目。T1 で追記）、docs/adr/0001-record-architecture-decisions.md（このリポジトリでは変えない）、docs/adr/0020-language-without-readme-translation.md（スキルのディレクトリの外を読まない決定。変えない）、docs/adr/0019-principles-reviewed-warning.md（予算）、docs/adr/0021-…（T1 で起票）

## 1. 背景と目的
- ADR 0018 は「今後の予定」の 2 つ目（最後の項目）として、デザインドキュメントと ADR の置き場所を CLAUDE.md で指定できるようにし、指定が無ければ docs/ のまま、git の外も指定できるようにすると決めた。作者は実案件で、これらを共有のリポジトリに残したくない場合がある。
- 今のスキルは `docs/design/` と `docs/adr/` を決め打ちしている（ask・ship の現在地と区分の判定、init の雛形、design・adr の保存先と連番、verifier）。
- 成功の定義：
  - CLAUDE.md に 2 行を書くだけで、全スキルとエージェントがその場所を使う。書かなければ今までどおり docs/ を使う。
  - リポジトリの外（または git に無視された場所）に置いても、ask の現在地の判定と ship の区分の判定が働く。
  - 外に置いた文書は、ship のコミットにも PR の本文にも一切出ない。
  - このリポジトリは docs/ のまま変わらない。

## 2. スコープ
- やること：
  - ADR 0021 の起票と、ADR 0018 への追記（予定の 2 つ目を実施した）。
  - スキル（ask・init・design・adr・ship）とエージェント（verifier）、その補助ファイル（guide.md・claude-md-template.md・adr-0001.md・design と adr の template.md）の決め打ちのパスを「CLAUDE.md で指定した場所（既定は docs/…）」にする。
  - README.md の該当箇所、CHANGELOG.md の 0.8.0、plugin.json の version を 0.8.0 にする。
- やらないこと（Non-goals）：
  - このリポジトリの置き場所の変更と、このリポジトリの CLAUDE.md への置き場所の行の追加（既定で docs/ になる）。
  - 外の場所が別の git リポジトリだったときに、そこへコミット・push すること（利用者が自分で管理する）。
  - 既存の文書を新しい置き場所へ移すこと（利用者が自分で移す。手順も書かない）。
  - 権限の設定の自動化（`permissions.additionalDirectories` や `/add-dir` は純正なので、案内だけにする）。
  - スキル・エージェントの追加と削除、予算の数値の変更、過去のデザインドキュメントと CHANGELOG の過去の節の書き換え。

## 3. 要件
- REQ-1（指定の形）：init の CLAUDE.md の雛形の「Design decisions」に `- Design docs: docs/design/` と `- ADRs: docs/adr/` の 2 行を置くこと。スキルは、CLAUDE.md（または AGENTS.md）の中の同じ役目の行（言語を問わない）が示す場所を使い、無ければ `docs/design/` と `docs/adr/` を使うこと。パスはプロジェクトのルートからの相対パス、絶対パス、`~/` で始まるパスのどれでもよいこと。
- REQ-2（init）：init は、雛形の 2 行（既存の CLAUDE.md に無ければ追記の差分に含める）と、その場所へのディレクトリと ADR 0001 の作成を下書きに含めること。利用者が下書きの確認で場所を書き換えたら、書き換えた場所に作ること。ADR の場所にすでにディレクトリがあれば、今までどおり作らずに報告すること。adr-0001.md の雛形は、場所を「CLAUDE.md で指定した ADR の場所（既定は docs/adr/）」と書くこと。
- REQ-3（design・adr）：design はデザインドキュメントの場所に保存し、T0 にはその場所を含む具体的なパスを書くこと。場所が無ければ init へ案内すること。adr は ADR の場所の最大の番号 + 1 で連番を決め、そこに保存すること。Accepted な ADR の確認も、その場所の ADR で行うこと。
- REQ-4（ask）：ask は、CLAUDE.md と、指定した 2 つの場所の有無、その場所のデザインドキュメントの Status と未チェックのタスク数で、今までどおり現在地を判定すること。
- REQ-5（ship の区分）：ship の区分 A は、デザインドキュメントの場所の Approved な文書で判定すること。区分 B は、ADR の場所がプロジェクトの git の作業ツリーの中で無視されていなければ今までどおり差分で、それ以外（リポジトリの外、または git に無視されている）なら、基準のコミット（既定のブランチとの merge-base。既定のブランチの上なら upstream、upstream が無ければ HEAD）の時刻より後に更新された ADR があるかで判定すること。見つけた ADR は、引き上げの判断のために全文を読むこと。
- REQ-6（ship のコミットと PR）：デザインドキュメントと ADR の場所がリポジトリの外か git に無視されているとき、ship はそこにあるファイルをステージもコミットもしないこと。コミットメッセージと PR の本文に、そのパス・リンク・題名・引用を書かず、変更の内容だけを書くこと。リポジトリの中にある文書は、今までどおり PR の本文にリンクを書くこと。
- REQ-7（verifier）：verifier は、ship から渡された ADR の場所の Accepted な ADR を読むこと（渡されなければ CLAUDE.md の指定、無ければ docs/adr/）。
- REQ-8（予算と既存の決定）：guide.md が 160 行以下のままであること（ADR 0019）。`` grep -rnE '\.\./|!`' plugins/ `` が 0 件のままであること（ADR 0020）。プラグインのファイルの例に個人環境の絶対パスを書かないこと（例は `~/notes/<project>/design/` の形にする）。
- 非機能要件：
  - `claude plugin validate --strict .`・`bash .github/scripts/check-public-files.sh`・`bash .github/scripts/check-principles.sh` が通ること。
  - 指定が無いプロジェクトの振る舞いを変えないこと（後方互換）。
  - 判定に使う記法（`- Status:`、`- [ ]` / `- [x]`）を変えないこと。

## 4. 設計
- 全体の方針：
  - 設定を解析する仕組みは作らない。CLAUDE.md はセッションの始めに読み込まれているので、各スキルの手順は「CLAUDE.md の Design docs / ADRs の行（同じ役目の行）が示す場所。無ければ docs/design/・docs/adr/」と書くだけにする。以下、手順の中では「the design doc directory」「the ADR directory」と呼ぶ。
  - 「外」の定義は 1 つにする：プロジェクトの git の作業ツリーの外にある、または `git check-ignore` で無視される場所。外の文書は git の差分に出ないので、差分を使う判定（ship の区分 B）だけを代わりの方法にし、Status を grep する判定（ask・ship の区分 A）はそのまま使う。
- 各ファイルの変更：
  - init：SKILL.md の description と手順 3 を「指定した場所（既定は docs/…）」にする。claude-md-template.md の「Design decisions」に 2 行を足し、開発フローの 1・5 と Design decisions の docs/ への言及を「the design doc directory」「the ADR directory」にする。2 行には「リポジトリの外に置くなら `~/` か絶対パスで書き、そこを `/add-dir` か `permissions.additionalDirectories` で読めるようにする」旨を添える。adr-0001.md の Decision と Verification の docs/adr/ を「the ADR directory named in CLAUDE.md (docs/adr/ by default)」にする。
  - design：SKILL.md の description・手順 0・1 と、template.md の T0 と Related ADRs のプレースホルダーを場所に合わせる。
  - adr：SKILL.md の手順 0・1・4 を ADR の場所にする。template.md の Related はそのまま（プレースホルダーなので）。
  - ask：SKILL.md の手順 2 のコマンドを、指定した場所に置き換える（`ls -d CLAUDE.md <design dir> <ADR dir>`、`grep -l '^- Status: Approved' <design dir>/*.md`）。
  - guide.md：0 の表の 2 行、セットアップの 3、2-A の 5、2-B の 3、6 の表の 1 行目を、行を増やさずに「the design doc directory (`docs/design/` by default)」のように直す。3 の区分の段落に、外の ADR は更新日時で見ることを短く足す。4 の表に「Design docs or ADRs outside the repository」の行を 1〜2 行足す（3-7 で何も含めないこと、外のディレクトリを読む許可）。合計 160 行以下に収める（今は 154 行）。
  - ship：手順 0 の区分 A・B に REQ-5 を、手順 1 の B に「verifier に ADR の場所を伝える」を、手順 5 に「外の文書のチェックボックスと Status も更新する（コミットはしない）」を、手順 6 に REQ-6 を書く。
  - verifier：「docs/adr/」を「the ADR directory you are given (or named in CLAUDE.md, docs/adr/ by default)」にする。
- ADR 0021「デザインドキュメントと ADR の置き場所を CLAUDE.md で指定できるようにする」に書くこと：
  - 指定の形（REQ-1）、外の定義、外のときの区分 B の判定（更新日時）と、それが重い側（B）にだけ寄る理由、外の文書をコミット・PR に一切出さないこと。
  - ADR 0001 との関係：0001 はこのリポジトリの決定であり、このリポジトリは docs/adr/ のままなので矛盾しない。利用者のプロジェクトに作る ADR 0001 は、雛形（adr-0001.md）で場所を一般化する。0001 は Superseded にしない。
  - ADR 0020 との関係：スキルのディレクトリの外を読まない決定は、スキル自身の補助ファイルの読み方の決定である。デザインドキュメントと ADR は、今も docs/ にあるプロジェクトのデータであり、利用者が CLAUDE.md で指定した場所を読むのはこの決定の対象外とする。プラグインのファイルには、今までどおり `..` もシェル展開も書かない。0020 は Superseded にしない。
  - 検討した代替案と採らなかった理由：
    - 外のときの区分 B を毎回たずねる：確実だが ship の途中で止まり、軽さ（ADR 0019 の原則 1）に反する。
    - 会話から判断する：コンテキストが要約されると落ちる。
    - 外の文書を PR に題名だけ書く：外に置く理由（共有のリポジトリに残したくない）に反しうる。
    - 専用の見出し（`# SDD locations`）や、プラグインの設定（`userConfig`）で指定する：雛形が長くなる／ADR 0020 の「プラグインは設定を持たない」と同じ理由で、純正の CLAUDE.md に任せる。
  - Superseded にする ADR：なし。
- ADR 0018 への追記：予定の 2 つ目を、このデザインドキュメントと ADR 0021 で行ったこと。0018 の Status は Accepted のまま。

## 5. 実装タスク
- [x] T0: この計画を docs/design/2026-11-doc-locations.md として保存し、Status を Approved にし、このタスクにチェックを付ける
- [x] T1: /sdd:adr で ADR 0021 を起票し（4 の内容。Superseded にする ADR はなし）、ADR 0018 の Consequences に追記する（要件：REQ-1・REQ-5・REQ-6・REQ-8）
- [x] T2: init（SKILL.md・claude-md-template.md・adr-0001.md）を直す（要件：REQ-1・REQ-2）
- [x] T3: design（SKILL.md・template.md）と adr（SKILL.md）を直す（要件：REQ-3）
- [x] T4: ask の SKILL.md と guide.md を直し、guide.md を 160 行以下に収める（要件：REQ-4・REQ-8）
- [x] T5: ship の SKILL.md と verifier を直す（要件：REQ-5・REQ-6・REQ-7）
- [x] T6: README.md（スキルの表の 2 行、plansDirectory の注意、置き場所の指定と外のディレクトリの許可の短い説明）を直し、plugin.json を 0.8.0 にし、CHANGELOG.md に 0.8.0 の節を足す

### After approval
- 承認は、ここに書いた変更と、/sdd:ship の push と PR の作成の直前までを、事前に許可したものとして扱う。
- 止まるのは次のときだけにする：承認が要る ADR の案（タスクに無い判断、または既存の ADR を Superseded にするもの）、Accepted な ADR とのぶつかり、要件の不足や矛盾と計画の外の作業（区分の引き上げを含む）、設計の変更が要るテストの失敗、戻しにくい操作や外から見える操作（公開など）、push と PR の作成の直前。
- タスクごとに確認を通したら、作業ブランチ（claude/epic-gauss-tqxy28）にローカルでコミットする。

## 6. テストと確認
- 全体：`claude plugin validate --strict .`、`bash .github/scripts/check-public-files.sh`、`bash .github/scripts/check-principles.sh` が通ること。
- REQ-8：`wc -l plugins/sdd/skills/ask/guide.md` が 160 以下。`` grep -rnE '\.\./|!`' plugins/ `` が 0 件。
- 決め打ちの残り：`grep -rn 'docs/design\|docs/adr' plugins/` の結果が、すべて「既定は」の文脈（by default）か、雛形の 2 行の既定値であること。
- REQ-1〜REQ-7（手で確かめる。`claude -p` が使えるなら `--plugin-dir ./plugins/sdd` で行う）：スクラッチに一時的な git リポジトリを 2 つ作る。
  - 指定なし：init の下書きが docs/design/・docs/adr/ を作り、ask が今までどおり「Before starting」を返すこと。
  - 外を指定（スクラッチの下の別ディレクトリを CLAUDE.md の 2 行で指定）：adr がそこに 0002 を作ること。ask が Approved な文書を見つけること。ship の手順 0 の判定コマンドで、基準の時刻より後に更新した外の ADR を見つけて区分 B になり、`git status --porcelain` に外のファイルが出ず、PR の本文の下書きにパスと題名が出ないこと。
- REQ-6 の文面：`grep -n 'outside the repository' plugins/sdd/skills/ship/SKILL.md` が 1 件以上。

## 7. 未決事項
- なし（外のときの PR は「何も入れない」、区分 B は「更新日時で判定」、指定の形は「雛形に 2 行」に決めた）。
