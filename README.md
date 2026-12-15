# Typst で計算して、そのまま紙面に書く：フィボナッチ数列

フィボナッチ数列を Typst のコードで計算し、その結果を表・本文・図として A4 の紙面に流し込む教材です。

- 解説サイト: https://shimizudan.github.io/typst-fibonacci/
- PDF: [fibonacci.pdf](fibonacci.pdf)
- ソース: [fibonacci.typ](fibonacci.typ)

## 使い方

```sh
typst compile fibonacci.typ   # PDF を作る
typst watch fibonacci.typ     # 保存のたびに自動で更新
```

17 行目のフォント名（Hiragino Kaku Gothic ProN）は macOS 用です。他の環境では `typst fonts` で確認して書き換えてください。

## サイトの更新

`site/template.html` を編集し、`python3 site/build.py` を実行すると `docs/`（GitHub Pages の公開フォルダ）が更新されます。
紙面を変えたときは、`site/` の出力画像（`page*.png`、`out-*.png`）も作り直してください。
