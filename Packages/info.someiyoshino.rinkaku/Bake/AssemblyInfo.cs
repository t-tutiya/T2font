#nullable enable

using System.Runtime.CompilerServices;

// 外部の NUnit のテストのアセンブリが、ベイカーの内部の段（輪郭の和集合・符号化・インデックスなど）を直に検査する（README §11）。
// 内部の段を検査のためだけに公開すると、利用側の API に見えてしまう。
[assembly: InternalsVisibleTo("Someiyoshino.Rinkaku.Tests")]
