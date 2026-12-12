# T2Font

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24076087.svg)](https://doi.org/10.5281/zenodo.24076087)

**Glyph representation API for Unity uGUI text** — a font asset split into a typography table and a pluggable glyph
representation (SDF included), with a pure C# TrueType reader and baker, a `.t2font` importer, a viewer and a conformance suite.
The package lives in [`Packages/info.someiyoshino.t2font/`](Packages/info.someiyoshino.t2font/README.md). License: [MIT](LICENSE).

**Rinkaku** (since v0.3.0) is a glyph representation for T2Font that keeps TrueType outlines as quadratic Bézier segments and draws them by
exact signed distance through a per-texel index of the nearest segments, so SDF-style edge effects (dilation, softness, outlines) work while
edges stay sharp at any size. It lives in [`Packages/info.someiyoshino.rinkaku/`](Packages/info.someiyoshino.rinkaku/README.md) (MIT).

Unity uGUI の文字描画のためのパッケージ。フォントアセットを「タイポグラフィテーブル」と差し替えられる「グリフ表現」に分け、グリフ表現を足しても字を置く側の
コードが変わらない API を提供する。使い方と契約はパッケージの README、ライセンスは MIT（権利者 t-tutiya）。

v0.3.0 から、グリフ表現 **Rinkaku**（輪郭）を同梱する。TrueType の輪郭を 2 次ベジエのセグメントのまま持ち、セルごとの最近傍のセグメントのインデックスを引いて
厳密な符号付き距離で描く。縁取り・太らせ・ぼかしは SDF と同じ式のまま使え、縁は表示サイズに依らず鋭い（パッケージの README・MIT）。

## Install / 導入

Unity Package Manager →「+」→「Add package from git URL…」:

```
https://github.com/t-tutiya/T2font.git?path=/Packages/info.someiyoshino.t2font#v0.4.3
https://github.com/t-tutiya/T2font.git?path=/Packages/info.someiyoshino.rinkaku#v0.4.3
```

`#` の後ろは版のタグ。Rinkaku は T2Font に依存するので、T2Font を先に同じタグで入れる。パッケージのフォルダを利用側の `Packages/` へ写して
使うこともできる（使い分けは T2Font の README §11・Rinkaku の README §11）。

## Documentation / ドキュメント

- **User guide / 利用の手引き**: [English](docs/manual/README.en.md) · [日本語](docs/manual/README.md) — quickstart, writing your own host,
  choosing a glyph representation and more. / クイックスタート・自分のホストの書き方・グリフ表現の選び方など。
- **Explained with figures / 図解**: [t-tutiya.github.io/T2font](https://t-tutiya.github.io/T2font/) — how T2Font bakes and draws glyphs and how Rinkaku
  works (Japanese). / T2Font のベイクと描画、Rinkaku の仕組みの図解。
- **API reference / API リファレンス**: [docs/generated/api](docs/generated/api/README.md) — generated from the package sources, split into types
  inside the contract and outside it (Japanese). / パッケージのソースから生成。契約の内と外に分けてある。
- **Contract / 契約の正典**: the package READMEs ([T2Font](Packages/info.someiyoshino.t2font/README.md) ·
  [Rinkaku](Packages/info.someiyoshino.rinkaku/README.md), Japanese) and the CHANGELOGs. / 各パッケージの README と CHANGELOG。

## Citation / 引用

Each release is archived on Zenodo with its own DOI. The DOI in the badge,
[10.5281/zenodo.24076087](https://doi.org/10.5281/zenodo.24076087), cites all versions and resolves to the latest one
(v0.4.3: T2Font 0.4.0 and Rinkaku 0.2.3); its page lists the DOI of each version. v0.4.3 is
[10.5281/zenodo.25112846](https://doi.org/10.5281/zenodo.25112846), v0.4.2 (T2Font 0.4.0 and Rinkaku 0.2.2) is
[10.5281/zenodo.24338408](https://doi.org/10.5281/zenodo.24338408), v0.4.1 (T2Font 0.4.0 and Rinkaku 0.2.1) is
[10.5281/zenodo.24163863](https://doi.org/10.5281/zenodo.24163863), v0.4.0 (T2Font 0.4.0 and Rinkaku 0.2.0) is
[10.5281/zenodo.24152696](https://doi.org/10.5281/zenodo.24152696) and v0.3.0 (T2Font 0.3.0 and Rinkaku 0.1.0) is
[10.5281/zenodo.24076088](https://doi.org/10.5281/zenodo.24076088). /
リリースは版ごとに Zenodo に記録し、DOI が付く。バッジの DOI（10.5281/zenodo.24076087）は全版をまとめるもので、最新の版
（v0.4.3＝T2Font 0.4.0 と Rinkaku 0.2.3）へ解決し、そのページに版ごとの DOI が並ぶ。v0.4.3 の DOI は 10.5281/zenodo.25112846、
v0.4.2（T2Font 0.4.0 と Rinkaku 0.2.2）の DOI は 10.5281/zenodo.24338408、
v0.4.1（T2Font 0.4.0 と Rinkaku 0.2.1）の DOI は
10.5281/zenodo.24163863、v0.4.0（T2Font 0.4.0 と Rinkaku 0.2.0）の DOI は 10.5281/zenodo.24152696、v0.3.0（T2Font 0.3.0 と Rinkaku 0.1.0）の DOI は 10.5281/zenodo.24076088。

```
Tsuchiya, T. (2026). T2Font and Rinkaku: glyph representation packages for Unity uGUI text (v0.4.3) [Computer software].
Zenodo. https://doi.org/10.5281/zenodo.24076087
```

The paper on Rinkaku (preprint, English and Japanese) is archived separately. Version 1.3 (10.5281/zenodo.24338889) describes v0.4.2,
version 1.2 (10.5281/zenodo.24163078) describes v0.4.1, version 1.1 (10.5281/zenodo.24152359) describes v0.4.0 and version 1.0
(10.5281/zenodo.24095980) describes v0.3.0.
The DOI below cites all versions of the paper and resolves to the latest one. /
Rinkaku の論文（Preprint・英語版と日本語版）は別の記録にある。版 1.3（10.5281/zenodo.24338889）が v0.4.2 に、版 1.2（10.5281/zenodo.24163078）が v0.4.1 に、
版 1.1（10.5281/zenodo.24152359）が v0.4.0 に、版 1.0（10.5281/zenodo.24095980）が v0.3.0 に対応する。下の DOI は論文の全版をまとめるもので、最新の版へ解決する。

```
Tsuchiya, T. (2026). Rinkaku: Exact Signed Distance Rendering of CJK Glyphs with a Nearest-Segment Index [Preprint].
Zenodo. https://doi.org/10.5281/zenodo.24095979
```

## 開発

- 開発の規約と構造の入口は [`CLAUDE.md`](CLAUDE.md)、全ドキュメントの索引は [`docs/README.md`](docs/README.md)。
- 現在地と今後は [`docs/roadmap.md`](docs/roadmap.md)。
- The packages are developed elsewhere and copied here for each release; issues and pull requests are not accepted. /
  パッケージは別の開発環境で作り、版ごとに本リポジトリへ写して公開する。Issue とプルリクエストは受け付けない（D-T2FREPUB）。
