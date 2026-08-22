# agent-scaffold

Claude Code と一緒に「仕様駆動・ADR駆動」で開発するためのプロジェクト雛形。

[cdentaku](https://github.com/) プロジェクトで実際に運用して有効だった型
（文書体系＋ADR＋Issue駆動＋Gitワークフロー自動化）を、ドメインに依存しない形に一般化したもの。

## 思想

- **仕様はコードではなく文書が真実（SSOT）を持つ。** `docs/DOMAIN.md` を書き換えてから実装する。逆はしない。
- **設計判断は残す。** 後から「なぜそうしたか」を追えるように、変更のたびに1ファイル1判断でADRを書く。
- **ADRを書く前にIssueで承認を取る。** 思いつきでSSOTや設計を変えない。合意形成のログをGitHub Issueに残す。
- **Gitワークフローの定型作業はフックに任せる。** 「マージした」と毎回伝える手間をなくす。

## 構成

```text
agent-scaffold/
├── CLAUDE.md.template             # プレースホルダ入りのCLAUDE.md雛形
├── docs/
│   ├── MASTER.md.template         # 文書索引・ディレクトリ構造・重要な制約
│   ├── PROJECT.md.template        # ビジョン・ターゲット・機能スコープ・非機能要件
│   ├── ARCHITECTURE.md.template   # システム構成図・技術スタック表・ADR一覧
│   ├── DOMAIN.md.template         # ドメイン仕様のSSOT（中身は空、役割だけ定義）
│   ├── TESTING.md.template        # テスト・検証手段
│   └── adr/
│       ├── README.md              # ADR運用ルール（起票にはIssue承認が先）
│       └── ADR-000-template.md    # ADR単票テンプレ（コンテキスト/決定/選定理由/影響/参照）
└── .claude/
    ├── settings.json              # UserPromptSubmitフックの登録
    ├── hooks/
    │   └── sync-merged-branch.sh  # PRマージ済み検知→main同期→ブランチ削除の自動化
    └── skills/
        └── create-issue/
            └── SKILL.md           # 仕様駆動Issue作成スキル
```

## 使い方

1. このリポジトリの `docs/`・`.claude/`・`CLAUDE.md.template` を新規プロジェクトにコピーする。
2. `*.template` ファイルを拡張子を外してリネームする（例: `CLAUDE.md.template` → `CLAUDE.md`）。
3. 各ファイル中の `{{...}}` プレースホルダを埋める。特に以下は最初に決めること：
   - `{{PROJECT_NAME}}` / `{{PROJECT_ONE_LINER}}`（CLAUDE.md・MASTER.md）
   - `docs/DOMAIN.md` の「仕様の一次情報源」（実機／規格書／既存システム観察／ゼロから設計、のどれか）
   - `docs/ARCHITECTURE.md` の「重要な制約」（後からの実装で崩されがちな不変条件）
4. `.claude/hooks/sync-merged-branch.sh` に実行権限を付ける：
   ```bash
   chmod +x .claude/hooks/sync-merged-branch.sh
   ```
5. `docs/ARCHITECTURE.md` に最初のADR（技術選定の理由など）を1つ以上書き、`docs/adr/ADR-001.md` を作る。
6. `git init` してコミットし、以降は `CLAUDE.md` のGitワークフロー章に従う（`main`に直接コミットしない、PR前に`/code-review`、等）。

意図的に自動置換スクリプトは同梱していない。プレースホルダを埋める作業自体がプロジェクトの骨格を考える工程を兼ねるため、手で埋めることを推奨する。

## 前提にしていること

- Claude Codeの `/code-review`・`create-issue` Skill・`gh` CLIが使える環境であること。
- `.claude/hooks/sync-merged-branch.sh` は `gh pr view` を使うため、GitHub上にリポジトリがあり`gh auth login`済みであること（無くても静かにexit 0するだけで、他の動作に影響しない）。
