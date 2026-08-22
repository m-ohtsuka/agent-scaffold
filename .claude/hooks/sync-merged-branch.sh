#!/bin/bash
# UserPromptSubmit hook.
#
# Gitワークフロー（CLAUDE.mdの「Gitワークフロー」参照）：作業前にブランチを
# 切る→PR作成→ユーザーがGitHub上でマージ→mainに戻してfetch/pull、という
# 流れのうち最後の「mainに戻す」を自動化する。ユーザーがGitHubで直接マージ
# した場合、このセッションはそれを知らないままになる。毎回のプロンプト
# 送信時に「今のブランチのPRがマージ済みか」を確認し、マージ済みなら
# 自動的にmainへ切り替えてpullし、ローカルブランチを削除する。これにより
# 「マージした」とユーザーが毎回伝える必要がなくなる。
#
# 何もすることが無ければ（main上にいる／PRがまだマージされていない／gh・git
# が使えない等）静かにexit 0する。ネットワークエラーなどで失敗しても黙って
# 諦める（このチェックはあくまで補助であり、失敗してユーザー操作を妨げては
# ならない）。

cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0

git rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0

branch=$(git branch --show-current 2>/dev/null)
[ -z "$branch" ] && exit 0
[ "$branch" = "main" ] && exit 0

state=$(gh pr view "$branch" --json state -q .state 2>/dev/null)
[ "$state" != "MERGED" ] && exit 0

git checkout main >/dev/null 2>&1 || exit 0
git pull origin main >/dev/null 2>&1 || exit 0

# ここでは既に`gh pr view`でPRがMERGED済みと確認済みなので、force delete（-D）で
# 削除する。safe delete（-d）だとGitHub側でsquash/rebaseマージされたブランチを
# gitがローカルの履歴からは「マージ済み」と判定できず削除に失敗することがあり、
# それを無視すると「削除しました」という後続メッセージが虚偽になってしまうため。
git branch -D "$branch" >/dev/null 2>&1 || exit 0

# $branchをbash側で日本語の全角括弧に直接隣接させて文字列展開すると、
# 環境によっては境界が化けることがあったため（要調査だが再現した）、
# $branchはASCIIのみに触れる形でjqへ渡し、メッセージの組み立て自体は
# jq側の文字列結合で行う（bashのマルチバイト展開を経由しない）。
jq -n --arg branch "$branch" \
  '{hookSpecificOutput: {hookEventName: "UserPromptSubmit", additionalContext: ("[gitワークフローhook] ブランチ「" + $branch + "」のPRがマージ済みだったため、mainに切り替えてpullし、ローカルブランチを削除しました。")}}'
