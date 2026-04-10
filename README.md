# Docker で動かす Splunk 学習環境

このリポジトリは、ローカル PC 上で Splunk Enterprise を Docker で起動し、学習用のサンプルログを取り込んでダッシュボード表示まで試せる最小構成です。

## 概要

- Docker 上で Splunk を 1 コンテナ構成で起動します
- 学習用のサンプルログを自動で取り込みます
- Splunk アプリ `Tutorial Local` を配置し、ダッシュボードを表示できます
- ログ解析の基本操作を手元ですぐ試せます

## 前提条件

- Docker Desktop がインストール済みで起動していること
- `docker` と `docker compose` が使えること

## ディレクトリ構成

```text
splunk/
├─ .env
├─ .env.example
├─ .gitignore
├─ docker-compose.yml
├─ README.md
├─ sample-data/
│  └─ access.log
├─ docs/
│  ├─ splunk_spl_intro.md
│  ├─ splunk_spl_hands_on.md
│  ├─ bigquery_looker_intro.md
│  └─ bigquery_looker_hands_on.md
├─ scripts/
│  └─ install_tutorial_app.ps1
└─ splunk-apps/
   └─ tutorial_local/
      └─ default/
         ├─ app.conf
         ├─ inputs.conf
         ├─ props.conf
         └─ data/
            └─ ui/
               └─ views/
                  └─ tutorial_overview.xml
```

## 各ファイルの役割

- [docker-compose.yml](c:/apps/tprog/splunk/docker-compose.yml)
  Splunk コンテナの起動設定です。ポート公開、永続ボリューム、学習用データのマウントを定義しています。

- [.env](c:/apps/tprog/splunk/.env)
  Splunk のパスワードやポート番号などの環境変数を管理します。

- [sample-data/access.log](c:/apps/tprog/splunk/sample-data/access.log)
  学習用のサンプルアクセスログです。Splunk に取り込まれる元データです。

- [splunk-apps/tutorial_local/default/inputs.conf](c:/apps/tprog/splunk/splunk-apps/tutorial_local/default/inputs.conf)
  どのログファイルを監視するかを定義します。

- [splunk-apps/tutorial_local/default/props.conf](c:/apps/tprog/splunk/splunk-apps/tutorial_local/default/props.conf)
  タイムスタンプやフィールド抽出など、ログの解釈方法を定義します。

- [splunk-apps/tutorial_local/default/data/ui/views/tutorial_overview.xml](c:/apps/tprog/splunk/splunk-apps/tutorial_local/default/data/ui/views/tutorial_overview.xml)
  学習用ダッシュボードの定義です。

- [scripts/install_tutorial_app.ps1](c:/apps/tprog/splunk/scripts/install_tutorial_app.ps1)
  学習用 Splunk アプリをコンテナへコピーし、反映のためにコンテナを再起動するスクリプトです。

## 初回起動方法

PowerShell でこのディレクトリに移動して、次を実行します。

```powershell
cd c:\apps\tprog\splunk
docker compose up -d
.\scripts\install_tutorial_app.ps1
```

初回はイメージ取得に時間がかかることがあります。

## 起動確認

Splunk Web に以下でアクセスします。

- URL: `http://localhost:8000`
- ユーザー名: `admin`
- パスワード: `.env` の `SPLUNK_PASSWORD`

学習用ダッシュボードの場所:

- `Apps > Tutorial Local > Tutorial Overview`

![splunk top画面](./docs/images/splunk_top_app_select.png)


## 停止方法

停止:

```powershell
docker compose down
```

停止しても、Docker の named volume に保存された Splunk データは残ります。

## 再起動方法

通常の再起動:

```powershell
docker compose up -d
```

Splunk アプリの反映もやり直したい場合:

```powershell
.\scripts\install_tutorial_app.ps1
```

## 操作方法

### 1. Splunk でデータを確認する

Search & Reporting で以下の検索を実行してください。

```spl
index=main sourcetype=tutorial_access | stats count by level
```

### 2. よく使う検索例

件数をレベル別に見る:

```spl
index=main sourcetype=tutorial_access | stats count by level
```

サービス別に件数を見る:

```spl
index=main sourcetype=tutorial_access | stats count by service
```

エラーだけを見る:

```spl
index=main sourcetype=tutorial_access level=ERROR
```

エンドポイント別のアクセス数を見る:

```spl
index=main sourcetype=tutorial_access | stats count by endpoint | sort - count
```

応答時間の平均を見る:

```spl
index=main sourcetype=tutorial_access | stats avg(duration_ms) by service
```

時系列で変化を見る:

```spl
index=main sourcetype=tutorial_access | timechart span=1m count by level
```

### 3. ダッシュボードを見る

以下の内容を確認できます。

- 総イベント数
- エラー件数
- 平均処理時間
- レベルごとの時系列推移
- エンドポイント別件数
- ステータスコード分布
- 直近エラー一覧

## 修正方法

### 1. パスワードやポートを変更したい場合

[.env](c:/apps/tprog/splunk/.env) を編集してください。

主な項目:

- `SPLUNK_PASSWORD`
- `SPLUNK_WEB_PORT`
- `SPLUNK_HEC_PORT`
- `SPLUNK_MGMT_PORT`

変更後は再作成します。

```powershell
docker compose up -d --force-recreate
```

### 2. サンプルログを変更したい場合

[sample-data/access.log](c:/apps/tprog/splunk/sample-data/access.log) を編集してください。

Splunk はこのファイルを監視しているため、追記した内容は取り込まれます。

### 3. 取り込み設定を変更したい場合

[splunk-apps/tutorial_local/default/inputs.conf](c:/apps/tprog/splunk/splunk-apps/tutorial_local/default/inputs.conf) を編集してください。

変更例:

- 監視対象ファイルの変更
- `index` の変更
- `sourcetype` の変更

変更後はアプリを再反映します。

```powershell
.\scripts\install_tutorial_app.ps1
```

### 4. ログの解析ルールを変更したい場合

[splunk-apps/tutorial_local/default/props.conf](c:/apps/tprog/splunk/splunk-apps/tutorial_local/default/props.conf) を編集してください。

変更例:

- 時刻フォーマットの変更
- フィールド抽出方法の変更
- 行結合設定の変更

変更後はアプリを再反映します。

```powershell
.\scripts\install_tutorial_app.ps1
```

### 5. ダッシュボードを修正したい場合

[splunk-apps/tutorial_local/default/data/ui/views/tutorial_overview.xml](c:/apps/tprog/splunk/splunk-apps/tutorial_local/default/data/ui/views/tutorial_overview.xml) を編集してください。

変更後はアプリを再反映します。

```powershell
.\scripts\install_tutorial_app.ps1
```

## 運用上の注意

- `docker compose down` をしても、`splunk-etc` と `splunk-var` の volume は残ります
- 完全に初期化したい場合は volume 削除が必要です
- 学習用アプリは直接 `/opt/splunk/etc/apps` に bind mount せず、いったん `/tutorial-apps` にマウントしてからコピーしています
- これは公式 Splunk コンテナの初期化処理と競合しないようにするためです

## 完全に初期化したい場合

Splunk の保存データも含めてすべて消したい場合は、次を実行します。

```powershell
docker compose down -v
```

その後、必要であれば再度以下を実行してください。

```powershell
docker compose up -d
.\scripts\install_tutorial_app.ps1
```

## 現在の学習用設定

- 監視対象: `/tutorial-data/access.log`
- index: `main`
- sourcetype: `tutorial_access`
- HEC 公開ポート: `8088`
- 管理ポート: `8089`
- Web ポート: `8000`

## 補足

学習を進める次のステップとしては、以下がやりやすいです。

- サービス別ダッシュボードを追加する
- エラー監視専用パネルを作る
- HEC でリアルタイム投入する
- 別フォーマットのログを追加する

## 教育資料

新人向けの SPL 学習用資料を `docs` 配下に用意しています。

- 入門資料: [docs/splunk_spl_intro.md](c:/apps/tprog/splunk/docs/splunk_spl_intro.md)
- ハンズオン: [docs/splunk_spl_hands_on.md](c:/apps/tprog/splunk/docs/splunk_spl_hands_on.md)

BigQuery / Looker Studio 向けの学習用資料も `docs` 配下に用意しています。

- 入門資料: [docs/bigquery_looker_intro.md](c:/apps/tprog/splunk/docs/bigquery_looker_intro.md)
- ハンズオン: [docs/bigquery_looker_hands_on.md](c:/apps/tprog/splunk/docs/bigquery_looker_hands_on.md)
