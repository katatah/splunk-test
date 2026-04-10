# 新人向け BigQuery / Looker Studio ハンズオン

## この資料の目的

この資料では、学習用ログを BigQuery に入れて SQL で分析し、Looker Studio で可視化するまでを段階的に体験します。

## 想定環境

- GCP プロジェクトを作成済み
- BigQuery を利用可能
- Looker Studio を利用可能
- 学習用ログの列は以下を想定

```text
event_time, level, service, endpoint, status, duration_ms, region, user_id
```

## ハンズオン全体の流れ

1. BigQuery にデータセットを作る
2. テーブルを作る
3. データをロードする
4. SQL で集計する
5. Looker Studio でダッシュボードを作る

## Step 1. データセットを作成する

BigQuery コンソールで、まずデータセットを作成します。

推奨:

- データセット名: `training_dataset`
- ロケーション: `asia-northeast1` など利用方針に合わせる

## Step 2. テーブルを作成する

テーブル名:

- `access_logs`

列は以下を推奨します。

| 列名 | 型 |
|---|---|
| event_time | TIMESTAMP |
| level | STRING |
| service | STRING |
| endpoint | STRING |
| status | INT64 |
| duration_ms | INT64 |
| region | STRING |
| user_id | STRING |

## Step 3. 学習データをロードする

最初は CSV でロードするのがおすすめです。

例:

```text
event_time,level,service,endpoint,status,duration_ms,region,user_id
2026-04-07T09:00:46+09:00,WARN,api,/api/search,429,245,ap-northeast-1,u004
```

ロード方法:

1. BigQuery で `テーブルを作成`
2. ソースに CSV ファイルを指定
3. ヘッダ行を有効にする
4. スキーマを手動指定するか自動判定を使う

## Step 4. まず全件を確認する

```sql
SELECT *
FROM `project_id.training_dataset.access_logs`
LIMIT 20;
```

### 確認ポイント

- データが入っているか
- `event_time` が TIMESTAMP として認識されているか
- `status` や `duration_ms` が数値になっているか

## Step 5. level 別件数を出す

```sql
SELECT
  level,
  COUNT(*) AS event_count
FROM `project_id.training_dataset.access_logs`
GROUP BY level
ORDER BY event_count DESC;
```

## Step 6. service 別件数を出す

```sql
SELECT
  service,
  COUNT(*) AS event_count
FROM `project_id.training_dataset.access_logs`
GROUP BY service
ORDER BY event_count DESC;
```

## Step 7. エラーだけを見る

```sql
SELECT
  event_time,
  service,
  endpoint,
  status,
  duration_ms,
  user_id
FROM `project_id.training_dataset.access_logs`
WHERE level = 'ERROR'
ORDER BY event_time DESC;
```

## Step 8. ステータスコード別件数を出す

```sql
SELECT
  status,
  COUNT(*) AS event_count
FROM `project_id.training_dataset.access_logs`
GROUP BY status
ORDER BY status;
```

## Step 9. 平均処理時間をサービス別に出す

```sql
SELECT
  service,
  ROUND(AVG(duration_ms), 2) AS avg_duration_ms
FROM `project_id.training_dataset.access_logs`
GROUP BY service
ORDER BY avg_duration_ms DESC;
```

## Step 10. 時系列で件数を見る

```sql
SELECT
  TIMESTAMP_TRUNC(event_time, MINUTE) AS minute_bucket,
  level,
  COUNT(*) AS event_count
FROM `project_id.training_dataset.access_logs`
GROUP BY minute_bucket, level
ORDER BY minute_bucket;
```

## Step 11. エンドポイント別件数を出す

```sql
SELECT
  endpoint,
  COUNT(*) AS event_count
FROM `project_id.training_dataset.access_logs`
GROUP BY endpoint
ORDER BY event_count DESC;
```

## Step 12. 500 系エラーの件数をサービス別に出す

```sql
SELECT
  service,
  COUNT(*) AS error_count
FROM `project_id.training_dataset.access_logs`
WHERE status >= 500
GROUP BY service
ORDER BY error_count DESC;
```

## Step 13. ビューを作る

繰り返し使う集計はビューにしておくと便利です。

例:

```sql
CREATE OR REPLACE VIEW `project_id.training_dataset.vw_service_summary` AS
SELECT
  service,
  COUNT(*) AS total_count,
  COUNTIF(level = 'ERROR') AS error_count,
  ROUND(AVG(duration_ms), 2) AS avg_duration_ms
FROM `project_id.training_dataset.access_logs`
GROUP BY service;
```

## Step 14. Looker Studio に接続する

1. Looker Studio を開く
2. `作成` から `データソース` を選ぶ
3. `BigQuery` コネクタを選ぶ
4. 対象プロジェクト、データセット、テーブルまたはビューを選ぶ
5. 接続を作成する

## Step 15. 最初のレポートを作る

最初は次のチャートを作るのがおすすめです。

### スコアカード

- 総イベント数

Looker Studio 側で指標:

- `Record Count`

### 棒グラフ

- service 別件数

ディメンション:

- `service`

指標:

- `Record Count`

### 円グラフ

- level 別件数

ディメンション:

- `level`

指標:

- `Record Count`

### 表

- エラー一覧

ディメンション:

- `event_time`
- `service`
- `endpoint`
- `status`
- `duration_ms`
- `user_id`

フィルタ:

- `level = ERROR`

## Step 16. 時系列グラフを作る

Looker Studio で折れ線グラフを追加し、次を設定します。

ディメンション:

- `event_time`

指標:

- `Record Count`

ブレークダウン:

- `level`

## Step 17. 期間フィルタを追加する

レポートに日付範囲コントロールを追加します。

これにより、閲覧者が期間を切り替えられるようになります。

## Step 18. サービスフィルタを追加する

コントロールで `service` を選択できるようにします。

これにより、frontend / api / worker を切り替えて分析できます。

## まとめ演習 1

### 問題

service ごとに、総件数、エラー件数、平均処理時間を出してください。

### 模範解答

```sql
SELECT
  service,
  COUNT(*) AS total_count,
  COUNTIF(level = 'ERROR') AS error_count,
  ROUND(AVG(duration_ms), 2) AS avg_duration_ms
FROM `project_id.training_dataset.access_logs`
GROUP BY service
ORDER BY error_count DESC;
```

## まとめ演習 2

### 問題

`/api/search` のイベントだけに絞り、1 分ごとの件数を出してください。

### 模範解答

```sql
SELECT
  TIMESTAMP_TRUNC(event_time, MINUTE) AS minute_bucket,
  COUNT(*) AS event_count
FROM `project_id.training_dataset.access_logs`
WHERE endpoint = '/api/search'
GROUP BY minute_bucket
ORDER BY minute_bucket;
```

## まとめ演習 3

### 問題

500 系エラーだけを対象にして、Looker Studio で service 別の棒グラフを作ってください。

### 考え方

- BigQuery で 500 系に絞る SQL を作る
- その結果を Looker Studio で棒グラフにする

### 模範解答 SQL

```sql
SELECT
  service,
  COUNT(*) AS error_count
FROM `project_id.training_dataset.access_logs`
WHERE status >= 500
GROUP BY service
ORDER BY error_count DESC;
```

## Splunk との対応表

| Splunk | BigQuery |
|---|---|
| `index=main sourcetype=tutorial_access` | `FROM project.dataset.table` |
| `level=ERROR` | `WHERE level = 'ERROR'` |
| `stats count by service` | `COUNT(*) ... GROUP BY service` |
| `sort - count` | `ORDER BY count DESC` |
| `timechart span=1m count by level` | `TIMESTAMP_TRUNC(..., MINUTE)` + `GROUP BY` |

## 講師向けメモ

- 最初は SQL 単体で結果を出してから Looker Studio に進むと理解しやすい
- Looker Studio は「SQL の結果を見やすくする道具」と位置づけると初心者が混乱しにくい
- Splunk 経験者には、SPL と SQL の対応を都度示すと理解が早い

## 関連資料

- 入門資料: [bigquery_looker_intro.md](c:/apps/tprog/splunk/docs/bigquery_looker_intro.md)
