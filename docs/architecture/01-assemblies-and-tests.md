# 01 アセンブリとテストの構成

## 2 つのコンパイル世界

本プロジェクトのコードは 2 つのコンパイラから見える。

| 世界 | 対象 | コンパイラ | 回る場所 |
|---|---|---|---|
| **Unity（asmdef）** | `Assets/` 配下の全 asmdef | Unity の C# コンパイル | Unity Editor・`Tools/verify-unity-compile.ps1`・CI の Job B（ラベル `unity-ci` の付いた PR だけ・D-CIQUOTA） |
| **外部 SDK csproj** | `Tests/T2font.Tests.csproj` が**リンク**した Unity 非依存のソース | .NET SDK（`dotnet`） | `dotnet test`・CI の Job A |

両方の世界から見えるのは **Core**（`Assets/T2font.Core/`）と**共有テスト支援**（`Assets/Tests/CoreSupport/`）だけである。
どちらも asmdef に `noEngineReferences: true` を持つので UnityEngine を参照できず、外部 csproj は両フォルダを再帰 glob でリンクする
（コピーではなくリンクなので、Unity 側の編集がそのままテストへ反映される）。

**帰結**:

- ロジックは可能な限り Core に置く。Core のテストは Unity を起動せずに数十秒で回り、リモートセッションのコンテナでも Job A（`Tools/CI/job-a.sh`）で回せる（D-CIQUOTA）。
- RunTime（`Assets/RunTime/`）と Editor（`Assets/Editor/`）のコンパイル誤りは Job A では見えず、Unity Editor か CI の Job B で初めて見える（D-CIQUOTA）。
- 2 つの世界で nullable の文脈と強度を揃える（Core の全 `.cs` に `#nullable enable`・各 asmdef の隣の `csc.rsp`・D-NRTCORE）。手順と落とし穴は `../guides/code-quality.md`。

## アセンブリの層

依存は上から下へだけ向く（下の層は上の層を知らない）。全 asmdef の参照関係の網羅表は [`../generated/assembly-reference.md`](../generated/assembly-reference.md)（自動生成）。

| 層 | アセンブリ | 置き場 | 役割 |
|---|---|---|---|
| Editor 拡張 | `T2font.Editor` | `Assets/Editor/` | メニュー・インポータ等の Editor 専用コード |
| ランタイム | `T2font` | `Assets/RunTime/` | MonoBehaviour・UnityEngine に依存するコード |
| Core | `T2font.Core` | `Assets/T2font.Core/` | Unity 非依存のロジック（外部 NUnit で検査できる） |

**利用の手引きのコード例**（`T2font.Samples`・`Assets/Samples/` と、Editor 専用の `T2font.Samples.Editor`・`Assets/Samples/Editor/`）は、上の層のどれにも属さない。パッケージの公開 API だけを参照し、
本プロジェクトのアセンブリからは参照されない。手引き（`docs/manual/`）は `// manual:begin` と `// manual:end` の印の間を
ジェネレーター（`Tests/ManualSnippetDocTests.cs`）で写すので、コード例は Unity のコンパイル（ローカルか Job B）で API の変化に追従する（D-USERDOCS）。

テスト側のアセンブリ（`Assets/Tests/` 配下）は `UNITY_INCLUDE_TESTS` を条件シンボルに持ち、プレイヤービルドに入らない。

| アセンブリ | 置き場 | 役割 |
|---|---|---|
| `T2font.CoreTestSupport` | `Assets/Tests/CoreSupport/` | 両方の世界で共有する、Core にだけ依存するテスト支援（D-TESTARCH・D-ARGOPT） |
| `T2font.TestSupport` | `Assets/Tests/Shared/` | Unity 側のテストだけで共有するテストダブル |
| `T2font.EditModeTests` | `Assets/Tests/EditMode/` | Unity 型を使う同期テスト。CI のコンパイルゲート（`CompilationSmokeTests`）もここ |
| `T2font.PlayModeTests` | `Assets/Tests/PlayMode/` | フレームループが要るテスト |

`internal` はテストアセンブリへ `InternalsVisibleTo` で見せる（各層の `AssemblyInfo.cs`）。外部 NUnit はソースを直接リンクするので不要。

## パッケージ T2Font（本リポジトリの成果物）

`Packages/info.someiyoshino.t2font/` は埋め込みパッケージで、アセンブリは `Someiyoshino.T2Font.*`（D-T2FONT）。構成・役割・契約は
パッケージの README（`Packages/info.someiyoshino.t2font/README.md` の §1）が正典で、本書は繰り返さない。2 つのコンパイル世界との関係だけを書く:

- **Core と Bake** は `noEngineReferences: true` の純 C# で、外部 NUnit のテストプロジェクトがソースをリンクする（Core と同じ扱い）。
  パッケージの外部 NUnit は本リポジトリの `Tests/` に置く——テストはパッケージの写しには入らない。
- **Runtime・Editor・Viewer・Conformance** は UnityEngine を使い、Job A ではコンパイルされない（ローカルの Unity か Job B が見る・D-CIQUOTA）。
- 適合検査はパッケージの `Conformance`（Editor 専用・自動参照しない）に、テストの枠組みに依らない検査の関数として置く——グリフ表現を足す別の
  パッケージのテストからも呼べるようにするため。それを呼ぶ Unity 側のテストは本プロジェクトの `Assets/Tests/EditMode/T2Font/` に置く
  （検査に使うフォントアセット＝検証用の M+ 1c のベイク仕様 `Assets/Content/Fonts/` がプロジェクトにあるため。`testables` は使わない）。
- 本プロジェクトのベイク仕様がインポートの純 C# の手順を通ることは、外部 NUnit（`Tests/T2Font/ProjectFontSpecTests.cs`）が Unity を開く前に確かめる。

## テストの置き場

どのテストをどの層へ置くかの判定基準と規約（R1〜R3）は `../guides/testing-workflow.md`（D-TESTARCH）。
