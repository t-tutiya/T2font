# 完了記録 — 2026-12

`docs/archive/completed-roadmap.md`（索引）から切り出した 2026-12 の完了記録。
**新しい項目は当月ファイルの先頭**（同日の既存エントリの上）へ追加し、索引にも 1 行追加する。

本書が持つのは**「いつ何が終わったか」**＝成果 1〜2 文・作業項目・移行に効く事実・正典リンク。
**裁定の経緯（なぜ・採らなかった案）は書かない**——決定 ID から `../decisions.md` 経由で月別本文へ引く（D-DOCDUP）。

---

## 2026-12-10 v0.4.3 の公開（T2Font 0.4.0・Rinkaku 0.2.3） — D-T2FREPUB

`Rinkaku/Glyph` が Vulkan・GLES・Switch・モバイルの Metal でコンパイルできなかった不具合を直した版を写した。

- パッケージ: `Packages/info.someiyoshino.rinkaku/`（変更点は CHANGELOG の 0.2.3）。`Packages/info.someiyoshino.t2font/` は README §11 のタグだけが変わる
  （版は 0.4.0 のまま・コードは同じ）。
- 検証のプロジェクト: 無改修で通る。API リファレンス・手引きのコード例も変わらない（足した `Bake/AssemblyInfo.cs` は公開の型を持たない）。
- 文書: 根の README の導入のタグと引用（v0.4.2 の版の DOI を足した）。
  v0.4.3 の版の DOI（10.5281/zenodo.25112846）は、2026-12-12 のリリースの後に根の README の引用へ足した。
- **移行に効く事実**: ベイクの出力・データの形式・描く絵・API は変わらない（再インポートは要らない）。
  D3D11 の外（Vulkan・GLES・Switch・モバイルの Metal）でシェーダがコンパイルできるようになる。
- 正典: 各パッケージの README・CHANGELOG。
