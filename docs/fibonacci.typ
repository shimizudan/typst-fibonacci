// ============================================================
//  Typst で計算して，そのまま書類に書く ── フィボナッチ数列
//  コンパイル:  typst compile fibonacci.typ
// ============================================================

#let accent = rgb("#2c5f8a")
#let codebg = rgb("#f5f7fa")
#let outbg  = rgb("#eef6ee")

#set page(
  paper: "a4",
  margin: (x: 17mm, top: 16mm, bottom: 16mm),
  footer: context align(center, text(8pt, luma(120))[
    Typst のコードで計算した結果を紙面に流し込む ── #counter(page).display("1 / 1", both: true)
  ]),
)
#set text(font: "Hiragino Kaku Gothic ProN", size: 9.5pt, lang: "ja")
#set par(justify: true, leading: 0.75em)
#show raw: set text(font: ("Menlo", "Hiragino Kaku Gothic ProN"), size: 8.3pt)
#show heading.where(level: 1): it => block(above: 1.3em, below: 0.7em)[
  #box(fill: accent, inset: (x: 5pt, y: 3pt), radius: 2pt,
    text(white, weight: "bold", size: 10.5pt, counter(heading).display()))
  #h(4pt) #text(accent, weight: "bold", size: 11.5pt, it.body)
]
#set heading(numbering: "1")

// ---------- 紙面用の小道具 ----------
// コード枠
#let codebox(src, label: "コード") = block(
  width: 100%, fill: codebg, stroke: (left: 2.5pt + accent),
  inset: (x: 8pt, y: 7pt), radius: (right: 3pt), breakable: false,
)[#text(7pt, accent, weight: "bold", label) \ #src]
// 実行結果枠
#let outbox(body) = block(
  width: 100%, fill: outbg, stroke: (left: 2.5pt + rgb("#3a8a4a")),
  inset: (x: 8pt, y: 7pt), radius: (right: 3pt), breakable: false,
)[#text(7pt, rgb("#3a8a4a"), weight: "bold", "実行結果（コンパイル時に計算）") \ #body]

// 3桁区切り
#let fmt(n) = {
  let s = str(n)
  let L = s.len()
  let out = ""
  for (i, ch) in s.clusters().enumerate() {
    if i > 0 and calc.rem(L - i, 3) == 0 { out += "," }
    out += ch
  }
  out
}
// 指数表記  1.23 × 10^-5
#let sci(x, d: 2) = {
  if x == 0 { return $0$ }
  let e = calc.floor(calc.log(x, base: 10))
  let m = calc.round(x / calc.pow(10.0, e), digits: d)
  $#m times 10^(#e)$
}
#let ok(b) = if b { text(rgb("#2a7a3a"), weight: "bold")[✓ 成立] } else { text(red, weight: "bold")[✗ 不成立] }

// ============================================================
//  タイトル
// ============================================================
#block(width: 100%, inset: (bottom: 6pt), stroke: (bottom: 1.2pt + accent))[
  #text(8.5pt, luma(100))[Typst まとめ ── 計算する文書]
  #v(-4pt)
  #text(17pt, weight: "bold")[フィボナッチ数列を Typst で計算して書く]
]
#v(2pt)
Typst は「組版ソフト」であると同時に，変数・関数・ループを持つ*プログラミング言語*でもあります。
本資料の数値・表・図は，手で打ち込んだものではなく，*すべてコンパイル時に Typst のコードで計算*したものです。
コードを書き換えれば紙面の数値も自動で変わります。

#block(fill: codebg, inset: (x: 9pt, y: 7pt), radius: 3pt, width: 100%)[
  #text(weight: "bold", fill: accent)[この資料で使う Typst の文法]
  #set text(8.3pt)
  #columns(2, gutter: 10pt)[
    - `#let x = ...` / `#let f(n) = ...` ── 変数・関数の定義
    - `range(a, b).map(f)` ── 配列をつくって変換
    - `for ... in ...` と `arr.push(x)` ── ループ
    #colbreak()
    - `eval(src.text, scope: (...))` ── 表示したコードを実行
    - `table(..cells)` ── 計算結果の配列を表に流し込む
    - `place` と `box(clip: true)` ── 座標を計算して図を描く
  ]
]

= フィボナッチ数列とは

$ F_1 = F_2 = 1, quad F_(n+2) = F_(n+1) + F_n quad (n >= 1) $

前の 2 項を足して次の項をつくる数列です。この定義をそのまま Typst の関数にします。

= 再帰で書く ── 定義をそのままコードに

// 表示するコードと実行するコードを「同じ文字列」にするため，
// raw ブロックを変数に入れて，表示（codebox）と実行（eval）の両方に使う。
#let src-rec = ```typc
let fib(n) = {
  if n <= 2 { 1 } else { fib(n - 1) + fib(n - 2) }
}
range(1, 16).map(fib)  // F_1〜F_15
```
#let fibs-rec = eval(src-rec.text)

#grid(columns: (1.5fr, 1fr), gutter: 8pt,
  codebox(src-rec),
  outbox[#fibs-rec.map(str).join(", ")],
)

`let fib(n) = ...` で関数を定義し，関数の中で自分自身 `fib` を呼んでいます（*再帰*）。
ただし $F_n$ を求めるのに $F_(n-1)$ と $F_(n-2)$ を別々に計算し直すため，呼び出し回数は $F_n$ 程度に爆発します。
大きな $n$ には次のループ版を使います。

= ループで書く ── 速くて大きな項まで計算できる

#let src-loop = ```typc
let fib-list(n) = {
  let (a, b) = (1, 1)
  let out = ()
  for _ in range(n) {
    out.push(a)
    (a, b) = (b, a + b)
  }
  out
}
fib-list(60)
```
#let fibs = eval(src-loop.text)
#let F(n) = fibs.at(n - 1)   // 以下，F(n) で第 n 項を参照する

#grid(columns: (0.62fr, 1.7fr), gutter: 8pt,
  codebox(src-loop),
  {
    // 計算結果の配列から表を組み立てる（15行 × 4組）
    let rows = 15
    let cols = 4
    let cells = ()
    for r in range(rows) {
      for c in range(cols) {
        let n = c * rows + r + 1
        cells.push(text(fill: accent, weight: "bold", str(n)))
        cells.push(fmt(F(n)))
      }
    }
    outbox(align(center, text(7.4pt, table(
      columns: (auto, auto) * cols,
      align: (left, right) * cols,
      stroke: none,
      inset: (x: 4pt, y: 1.6pt),
      fill: (x, y) => if calc.odd(calc.quo(x, 2)) { rgb("#e1efe2") },
      table.header(..range(cols).map(_ => (text(7pt)[$n$], text(7pt)[$F_n$])).flatten()),
      ..cells,
    ))))
  },
)

本文中にも計算結果をそのまま書けます。たとえば `#fmt(F(30))` と書けば
「$F_(30) = #fmt(F(30))$」，`#fmt(F(60))` と書けば「$F_(60) = #fmt(F(60))$」と表示されます。
$F_(60)$ は #str(F(60)).len() 桁の数です。

= 隣り合う項の比は黄金比に近づく

#let src-ratio = ```typc
let phi = (1 + calc.sqrt(5)) / 2
range(1, 21).map(n => {
  let r = F(n + 1) / F(n)
  (n: n, r: r, err: calc.abs(r - phi))
})
```
// F（第 n 項を返す関数）を scope で eval の中に渡す
#let ratios = eval(src-ratio.text, scope: (F: F))
#let golden = (1 + calc.sqrt(5)) / 2   // 数式中の phi と衝突しないよう別名に

#grid(columns: (1fr, 1fr), gutter: 8pt,
  [
    #codebox(src-ratio)
    #v(2pt)
    黄金比 $phi = (1 + sqrt(5)) / 2 = #calc.round(golden, digits: 12) dots$

    比 $F_(n+1) / F_n$ と $phi$ の差は，$n$ が 1 増えるごとに約 $1 / phi^2 approx #calc.round(1 / (golden * golden), digits: 3)$ 倍に縮みます。
    $n = 20$ ではすでに #sci(ratios.last().err) です。
    `eval(..., scope: (F: F))` で，前の節で作った関数 `F` を渡しています。
  ],
  outbox(text(8pt, table(
    columns: (auto, 1fr, auto),
    align: (right, left, right),
    stroke: none,
    inset: (x: 4pt, y: 1.9pt),
    table.hline(stroke: 0.5pt),
    table.header([$n$], [$F_(n+1) slash F_n$], [$|F_(n+1) slash F_n - phi|$]),
    table.hline(stroke: 0.5pt),
    ..ratios.map(x => (
      str(x.n),
      raw(str(calc.round(x.r, digits: 10))),
      sci(x.err),
    )).flatten(),
    table.hline(stroke: 0.5pt),
  ))),
)

= 性質をコードで確かめる

#let src-check = ```typc
let ns = range(1, 31)                      // n = 1, ..., 30
let S(n, f) = range(1, n + 1).map(f).sum() // f(1) + ... + f(n)
(
  sum:     ns.all(n => S(n, F) == F(n + 2) - 1),
  square:  ns.all(n => S(n, k => F(k) * F(k)) == F(n) * F(n + 1)),
  cassini: ns.slice(1).all(n => F(n - 1) * F(n + 1) - F(n) * F(n) == calc.pow(-1, n)),
  gcd:     ns.all(m => ns.all(n => calc.gcd(F(m), F(n)) == F(calc.gcd(m, n)))),
  binet:   range(1, 61).all(n => calc.round(calc.pow(phi, n) / calc.sqrt(5)) == F(n)),
  even:    range(1, 61).all(n => calc.even(F(n)) == (calc.rem(n, 3) == 0)),
)
```
#let chk = eval(src-check.text, scope: (F: F, phi: golden))

#codebox(src-check, label: "コード（各性質を true / false で返す）")
#v(2pt)
#table(
  columns: (auto, 1fr, auto, auto),
  align: (center + horizon, left + horizon, center + horizon, center + horizon),
  stroke: (x, y) => (bottom: if y == 0 { 0.8pt + accent } else { 0.4pt + luma(200) }),
  inset: (x: 6pt, y: 4.5pt),
  table.header([*名前*], [*性質*], [*確かめた範囲*], [*結果*]),
  [和], $F_1 + F_2 + dots.c + F_n = F_(n+2) - 1$, $1 <= n <= 30$, ok(chk.sum),
  [平方和], $F_1^2 + F_2^2 + dots.c + F_n^2 = F_n F_(n+1)$, $1 <= n <= 30$, ok(chk.square),
  [カッシーニ], $F_(n-1) F_(n+1) - F_n^2 = (-1)^n$, $2 <= n <= 30$, ok(chk.cassini),
  [最大公約数], $gcd(F_m, F_n) = F_(gcd(m, n))$, $1 <= m, n <= 30$, ok(chk.gcd),
  [ビネの公式], $F_n = "round"(phi^n / sqrt(5))$, $1 <= n <= 60$, ok(chk.binet),
  [偶奇], $F_n "が偶数" <==> 3 | n$, $1 <= n <= 60$, ok(chk.even),
)
「結果」欄は手で書いたものではなく，上のコードが返した `true` / `false` を `ok()` 関数で記号にしたものです。

#v(-0.4em)
= コードで描く ── フィボナッチ・タイリング

#let spiral(count, u) = {
  // 正方形を 上→右→下→左 の順に，それまでの外接長方形に貼り付けていく
  let (x0, y0, x1, y1) = (0, 0, 1, 1)
  let sq = ((x: 0, y: 0, s: 1, d: 0),)
  for k in range(2, count + 1) {
    let s = F(k)
    let d = calc.rem(k - 1, 4)           // 0:上 1:右 2:下 3:左
    let (x, y) = if d == 1 { (x1, y0) } else if d == 2 { (x0, y1) }
                 else if d == 3 { (x0 - s, y0) } else { (x0, y0 - s) }
    sq.push((x: x, y: y, s: s, d: d))
    (x0, y0, x1, y1) = (calc.min(x0, x), calc.min(y0, y), calc.max(x1, x + s), calc.max(y1, y + s))
  }
  let palette = (rgb("#dbe8f4"), rgb("#f6e3c9"), rgb("#dff0dc"), rgb("#f2dbe4"))
  box(width: (x1 - x0) * u, height: (y1 - y0) * u, {
    for (i, q) in sq.enumerate() {
      let w = q.s * u
      // 弧の中心となる角（正方形内の座標）
      let (cx, cy) = ((w, w), (0pt, w), (0pt, 0pt), (w, 0pt)).at(q.d)
      place(dx: (q.x - x0) * u, dy: (q.y - y0) * u,
        box(width: w, height: w, clip: true, stroke: 0.5pt + luma(90),
            fill: palette.at(calc.rem(i, 4)), {
          place(dx: cx - w, dy: cy - w, circle(radius: w, stroke: 1.4pt + rgb("#c0392b")))
          if q.s >= 3 { place(center + horizon, text(calc.min(6pt + q.s * 0.9pt, 16pt), luma(60), str(q.s))) }
        }))
    }
  })
}

#grid(columns: (auto, 1fr), gutter: 14pt,
  spiral(10, 0.7mm),
  [
    一辺が $F_1, F_2, dots, F_(10)$ の正方形を，渦を巻くように貼り合わせた図です。
    正方形の位置も大きさも，第 3 節で計算した配列 `fibs` から関数 `spiral` が求めています。

    各正方形に四分円を描くと，黄金らせんに近い曲線になります。
    外枠の長方形の縦横比は $F_(11) : F_(10) = #F(11) : #F(10)$ で，
    これは $#calc.round(F(11) / F(10), digits: 5) approx phi$ です。

  ],
)
