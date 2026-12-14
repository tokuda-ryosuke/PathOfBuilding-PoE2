# PoB2 ジェム・スキルツリーの日本語表示

ポータブル ZIP から使う場合は、Windows で ZIP を丸ごと展開し、`Path of Building-PoE2.exe` を起動します。

ソースから起動する場合は、リポジトリの `codex/ja` ブランチを開き、PowerShell で次を実行します。

```powershell
.\Start-PoB2-JA.ps1
```

初回は日本語表示と入力に必要なランタイム、日本語フォント、翻訳辞書を準備します。辞書を更新するには `-RefreshNames` を付けます。

Skills タブのジェム選択欄は、たとえば「ライトニングアロー」と `Lightning Arrow` のどちらでも検索できます。日本語の部分一致、既存の英語略称、`:lightning` などのタグ絞り込みを使えます。PoB2 の XML、共有コード、ゲーム用 `.build` には従来の形式とジェム ID を使います。

アクティブ、スピリット、サポートジェムの日本語名は、PoE2DB の日本語一覧と PoB2 データを照合してローカルに生成します。一致を確認できたジェムは日本語で表示し、照合できないジェムは英語で表示します。
[スキルジェム](https://poe2db.tw/jp/Skill_Gems) · [スピリットジェム](https://poe2db.tw/jp/Spirit_Gems) · [サポートジェム](https://poe2db.tw/jp/Support_Gems)

Tree タブは PoE2 1.0 と 0.5 のノード名・効果文を日英で検索できます。照合できた表記はノードのツールチップや選択肢に日本語で表示されます。未照合の文言やジュエルなどで値が変わった効果は英語で表示します。
[PoE2DB 日本語パッシブスキルツリー](https://poe2db.tw/jp/passive-skill-tree/)

## Windows ポータブル版のビルド

`Build-PoB2-JA.bat` をダブルクリックするか、ターミナルから実行します。

```powershell
.\Build-PoB2-JA.bat
```

ZIP は `dist\PoB2-JA-v<バージョン>-Portable.zip` に作成されます。丸ごと展開して `Path of Building-PoE2.exe` を起動します。辞書を更新してからビルドする場合は `.\Build-PoB2-JA.bat -RefreshNames` を実行します。

## 安定版の更新

フォークの `master` を上流の安定版に合わせ、そこから `codex/ja` に取り込みます。別の PC で初めて上流を登録する場合は、次の設定を一度実行します。

```powershell
git remote add -t master --no-tags upstream https://github.com/PathOfBuildingCommunity/PathOfBuilding-PoE2.git
git remote set-url --push upstream DISABLED
git config remote.pushDefault origin
```

```powershell
git fetch upstream
git switch master
git merge --ff-only upstream/master
git push origin master
git switch codex/ja
git merge master
```

ビルドの読込とジェム検索を確認してから `git push origin codex/ja` でフォークに反映します。PoB2 が描画ランタイムを更新したときは、対応する CJK ランタイムを検証し、起動スクリプトのバージョンとハッシュを更新します。

日本語の入力・描画には CJK 対応版 SimpleGraphic と Noto Sans CJK JP を使います。ランタイムと辞書の生成先は、このチェックアウト内です。
[CJK 対応版 SimpleGraphic](https://github.com/woolkingx/PathOfBuilding-PoE2-i18n/releases/tag/v0.23.1-i1) · [Noto CJK](https://github.com/notofonts/noto-cjk/tree/Sans2.004)
