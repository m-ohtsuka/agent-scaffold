# ADRの運用ルール

このディレクトリには、本プロジェクトの設計判断記録（Architecture Decision Record）を1ファイル1判断で置く。一覧は [../ARCHITECTURE.md](../ARCHITECTURE.md) の表にまとめる。

## いつ起票するか
- `docs/DOMAIN.md`（仕様のSSOT）を書き換えるとき
- それ以外でも、後から「なぜそうしたか」を問われそうな設計判断をしたとき

## 起票の手順
1. **ADRを書き始める前に、GitHub Issueを立ててユーザーの承認を得る**（`create-issue` スキル参照）。承認を得ずに直接ADRを書き始めない。
2. 承認後、`ADR-NNN.md`（連番、欠番可）を [テンプレート](ADR-000-template.md) に沿って作成する。
3. `../ARCHITECTURE.md` のADR一覧表に追記する。
4. 仕様の挙動が変わった場合は `docs/DOMAIN.md` にも反映する。
