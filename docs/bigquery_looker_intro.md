# 新人向け BigQuery / Looker Studio 入門

## この資料の目的

この資料は、Splunk で見ていた学習用ログを BigQuery に格納し、Looker Studio で可視化するための入門資料です。

対象読者:

- BigQuery をこれから触る人
- Looker Studio で可視化を始めたい人
- Splunk での分析を GCP 側へ移していきたい人

この資料でできるようになること:

- BigQuery にログを入れる全体像がわかる
- テーブル、データセット、SQL の基本がわかる
- Splunk の検索観点を BigQuery SQL に置き換えられる
- Looker Studio で基本的なダッシュボードを作れる

## 全体像

今回の学習の流れは次のとおりです。

1. ログデータを BigQuery に取り込む
2. SQL で集計や整形を行う
3. Looker Studio でグラフや表を作る

Splunk では SPL で検索していましたが、BigQuery では SQL を使います。

イメージ:

- Splunk: `検索 + 集計 + 可視化`
- BigQuery / Looker Studio: `保存 + SQL 集計 + 可視化`

## 使用するデータ

Splunk 学習で使っていたログには、次のような項目があります。

- `event_time`
- `level`
- `service`
- `endpoint`
- `status`
- `duration_ms`
- `region`
- `user_id`

BigQuery では、これらを列として持つテーブルにします。

想定テーブル:

```text
project_id.training_dataset.access_logs
```

## BigQuery の基本用語

### プロジェクト

GCP 全体の作業単位です。

例:

- `my-training-project`

### データセット

テーブルをまとめる入れ物です。Splunk でいうと「分析対象のまとまり」に近いです。

例:

- `training_dataset`

### テーブル

実際のデータが入る場所です。

例:

- `access_logs`

## まず作るべき構成

最初は以下のようにするとわかりやすいです。

- プロジェクト: 自分の GCP プロジェクト
- データセット: `training_dataset`
- テーブル: `access_logs`
- ビュー: `vw_access_summary_by_service`
- ビュー: `vw_error_events`

## Splunk と BigQuery の考え方の違い

### Splunk

```spl
index=main sourcetype=tutorial_access level=ERROR
| stats count by service
```

### BigQuery

```sql
SELECT
  service,
  COUNT(*) AS error_count
FROM `project_id.training_dataset.access_logs`
WHERE level = 'ERROR'
GROUP BY service
ORDER BY error_count DESC;
```

考え方はほぼ同じです。

- `WHERE` で絞る
- `GROUP BY` で集計する
- `ORDER BY` で並べる

## 最初に覚える SQL の型

### 1. 全件を見る

```sql
SELECT *
FROM `project_id.training_dataset.access_logs`
LIMIT 100;
```

### 2. 条件で絞る

```sql
SELECT *
FROM `project_id.training_dataset.access_logs`
WHERE level = 'ERROR';
```

### 3. 集計する

```sql
SELECT
  level,
  COUNT(*) AS event_count
FROM `project_id.training_dataset.access_logs`
GROUP BY level
ORDER BY event_count DESC;
```

### 4. 平均を出す

```sql
SELECT
  service,
  AVG(duration_ms) AS avg_duration_ms
FROM `project_id.training_dataset.access_logs`
GROUP BY service
ORDER BY avg_duration_ms DESC;
```

### 5. 時系列で見る

```sql
SELECT
  TIMESTAMP_TRUNC(event_time, MINUTE) AS minute_bucket,
  level,
  COUNT(*) AS event_count
FROM `project_id.training_dataset.access_logs`
GROUP BY minute_bucket, level
ORDER BY minute_bucket;
```

## Looker Studio の役割

Looker Studio は、BigQuery のテーブルやビューをデータソースとして読み込み、チャートや表として見せるためのツールです。

今回の学習では、次のような可視化を作るのがおすすめです。

- 総イベント数
- level 別件数
- service 別件数
- endpoint 別件数
- 平均処理時間
- エラー一覧
- 時系列推移

## BigQuery に入れるときのおすすめ列型

例:

- `event_time`: `TIMESTAMP`
- `level`: `STRING`
- `service`: `STRING`
- `endpoint`: `STRING`
- `status`: `INT64`
- `duration_ms`: `INT64`
- `region`: `STRING`
- `user_id`: `STRING`

## 初学者向けの進め方

最初は次の順番がわかりやすいです。

1. BigQuery で `SELECT *` してデータを見る
2. `WHERE` で絞る
3. `GROUP BY` で集計する
4. Looker Studio でグラフにする

いきなり複雑な SQL やダッシュボードを作るより、1 つの表を SQL で理解する方が定着しやすいです。

## Splunk の知識をどう活かすか

Splunk の学習経験がある人は、以下の対応で考えると理解しやすいです。

- `index + sourcetype` で対象を決める
  BigQuery ではテーブルを指定する

- `field=value` で絞る
  BigQuery では `WHERE field = value`

- `stats count by service`
  BigQuery では `GROUP BY service`

- `sort - count`
  BigQuery では `ORDER BY count DESC`

- `timechart`
  BigQuery では `TIMESTAMP_TRUNC` で時間単位に丸めて集計する

## 最初に作るとよいダッシュボード

新人向けには、次の 6 パネルくらいがちょうどよいです。

1. 総イベント数
2. level 別件数
3. service 別件数
4. endpoint 別件数
5. 平均処理時間
6. エラー一覧

## 学習の次のステップ

この資料の次は、以下に進むとよいです。

- SQL でビューを作る
- Looker Studio でフィルタを追加する
- 期間切り替えを追加する
- エラー率を計算する
- BigQuery の定期取り込みを考える

## 関連資料

- ハンズオン: [bigquery_looker_hands_on.md](c:/apps/tprog/splunk/docs/bigquery_looker_hands_on.md)
