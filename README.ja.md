# PoB2 ジェム名の日本語表示

Windows で、リポジトリの `codex/ja` ブランチを開き、PowerShell で次を実行します。

```powershell
.\Start-PoB2-JA.ps1
```

初回は日本語表示と入力に必要なランタイム、日本語フォント、ジェム名の辞書を準備します。辞書だけを更新するには `-RefreshNames` を付けます。

Skills タブのジェム選択欄は、たとえば「ライトニングアロー」と `Lightning Arrow` のどちらでも検索できます。日本語の部分一致、既存の英語略称、`:lightning` などのタグ絞り込みを使えます。PoB2 の XML、共有コード、ゲーム用 `.build` には従来の形式とジェム ID を使います。

アクティブ、スピリット、サポートジェムの日本語名は、PoE2DB の日本語一覧と PoB2 データを照合してローカルに生成します。一致を確認できたジェムは日本語で表示し、照合できないジェムは英語で表示します。
[スキルジェム](https://poe2db.tw/jp/Skill_Gems) · [スピリットジェム](https://poe2db.tw/jp/Spirit_Gems) · [サポートジェム](https://poe2db.tw/jp/Support_Gems)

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
