# BigQuery / Looker Studio 詳細手順書

## この資料の目的

この資料は、学習用ログを BigQuery に取り込み、Looker Studio で可視化するまでの手順を、日本語 UI 前提でまとめた詳細版教材です。

この資料の特徴:

- 開く URL を記載
- 画面上のボタン名を記載
- 画面キャプチャの差し込み位置を明記
- 操作時の確認ポイントを記載

## 事前準備

事前に次の条件を満たしていることを確認してください。

- GCP アカウントを持っている
- 課金が有効な GCP プロジェクトを持っている
- BigQuery が利用できる
- Looker Studio が利用できる
- 学習用ログを CSV 形式で用意できている

事前のGCPにアクセスできていること
- [https://cloud.google.com/?hl=ja]

![事前準備](./images/gcp-top.png)


想定する CSV の列:

```text
event_time,level,service,endpoint,status,duration_ms,region,user_id
```

## Step 1. BigQuery コンソールを開く

開く URL:

- `https://console.cloud.google.com/bigquery`

操作:

1. ブラウザで上記 URL を開きます
2. 必要に応じて Google アカウントでログインします
3. 画面上部のプロジェクト選択で、対象の GCP プロジェクトを選びます

画面で確認すること:

- ページタイトル付近に `BigQuery` が表示されている
- 左側に `エクスプローラ` が表示されている
- 対象のプロジェクト名が表示されている

押すボタン:

- 画面上部の `プロジェクトを選択`

画面キャプチャ:

![Step 1 BigQuery コンソールを開く](./images/bigquery-step01-open-console.png)

補足:

- 誤ったプロジェクトで作業すると、あとで Looker Studio から見つけにくくなります

## Step 2. データセットを作成する

参考 URL:

- `https://cloud.google.com/bigquery/docs/datasets?hl=ja`

操作:

1. 左側の `エクスプローラ` で対象プロジェクトにマウスを合わせます
2. `︙` をクリックします
3. `データセットを作成` をクリックします

入力例:

- `データセット ID`: `training_dataset`
- `ロケーション タイプ`: 例 `asia-northeast1`

画面で確認すること:

- `データセットを作成` 画面が開いている
- `データセット ID` を入力できる
- `ロケーション タイプ` を選べる

押すボタン:

- `︙`
- `データセットを作成`
- 最後に `データセットを作成`

画面キャプチャ:

![Step 2 データセットを作成する](./images/bigquery-step02-create-dataset.png)

補足:

- ロケーションは作成後に変更しにくいため、あらかじめ決めておくのがおすすめです

## Step 3. テーブルを作成する

操作:

1. 左側の `エクスプローラ` で作成した `training_dataset` を選びます
2. 右側の画面で `テーブルを作成` をクリックします

入力例:

- `テーブル`: `access_logs`

画面で確認すること:

- `テーブルを作成` 画面が開いている
- `ソース`、`保存先`、`スキーマ` の設定欄が見える

押すボタン:

- `テーブルを作成`

画面キャプチャ:

![Step 3 テーブルを作成する](./images/bigquery-step03-create-table.png)

## Step 4. CSV ファイルをアップロードする

参考 URL:

- `https://cloud.google.com/bigquery/docs/loading-data-cloud-storage-csv?hl=ja`

操作:

1. `ソース` の `作成元` で `アップロード` を選びます
2. `ファイルを選択` をクリックして CSV ファイルを選びます
3. `ファイル形式` で `CSV` を選びます
4. `ヘッダー行をスキップ` に `1` を入力します

画面で確認すること:

- 選んだ CSV ファイル名が表示される
- `ファイル形式` が `CSV` になっている

押すボタン:

- `ファイルを選択`

画面キャプチャ:

![Step 4 CSV ファイルをアップロードする](./images/bigquery-step04-upload-csv.png)

## Step 5. スキーマを設定する

参考 URL:

- `https://cloud.google.com/bigquery/docs/schemas?hl=ja`

おすすめの設定:

| フィールド名 | 型 |
|---|---|
| event_time | TIMESTAMP |
| level | STRING |
| service | STRING |
| endpoint | STRING |
| status | INT64 |
| duration_ms | INT64 |
| region | STRING |
| user_id | STRING |

操作:

1. `スキーマ` の設定欄で `テキストとして編集` または `フィールドを追加` を使います
2. 上記の列定義を入力します

画面で確認すること:

- 8 個の列が設定されている
- `event_time` が `TIMESTAMP` になっている
- `status` と `duration_ms` が `INT64` になっている

押すボタン:

- `テキストとして編集`
  または
- `フィールドを追加`

画面キャプチャ:

![Step 5 スキーマを設定する](./images/bigquery-step05-define-schema.png)

## Step 6. テーブルを作成する

操作:

1. 設定内容を確認します
2. 画面下部の `テーブルを作成` をクリックします

画面で確認すること:

- `training_dataset.access_logs` が作成されている
- 左側の `エクスプローラ` にテーブルが表示されている

押すボタン:

- `テーブルを作成`

画面キャプチャ:

![Step 6 テーブルを作成する](./images/bigquery-step06-finish-create-table.png)

## Step 7. データを確認する

操作:

1. `training_dataset.access_logs` をクリックします
2. 上部の `クエリ` もしくは `クエリを実行` に進みます
3. 次の SQL を実行します

```sql
SELECT *
FROM `project_id.training_dataset.access_logs`
LIMIT 20;
```

画面で確認すること:

- データが 20 件程度表示される
- `event_time` が日時として見える
- `status` と `duration_ms` が数値として表示される

押すボタン:

- `クエリ`
- `実行`

画面キャプチャ:

![Step 7 データを確認する](./images/bigquery-step07-query-preview.png)

## Step 8. 集計 SQL を実行する

操作:

1. クエリエディタに次の SQL を入力します
2. `実行` をクリックします

```sql
SELECT
  level,
  COUNT(*) AS event_count
FROM `project_id.training_dataset.access_logs`
GROUP BY level
ORDER BY event_count DESC;
```

画面で確認すること:

- `INFO`、`WARN`、`ERROR` の件数が表示される

押すボタン:

- `実行`

画面キャプチャ:

![Step 8 集計 SQL を実行する](./images/bigquery-step08-run-aggregate-query.png)

## Step 9. Looker Studio を開く

開く URL:

- `https://lookerstudio.google.com/`

参考 URL:

- `https://docs.cloud.google.com/looker/docs/studio/connect-to-google-bigquery?hl=ja`

操作:

1. ブラウザで Looker Studio を開きます
2. 必要に応じてログインします

画面で確認すること:

- Looker Studio のホーム画面が開く
- 左上付近に `作成` が表示されている

押すボタン:

- `作成`

画面キャプチャ:

![Step 9 Looker Studio を開く](./images/looker-step09-open-home.png)

## Step 10. BigQuery データソースを作成する

参考 URL:

- `https://docs.cloud.google.com/looker/docs/studio/tutorial-create-a-bigquery-data-source?hl=ja`

操作:

1. 左上の `作成` をクリックします
2. `データソース` を選びます
3. コネクタ一覧から `BigQuery` を選びます
4. 対象プロジェクトを選びます
5. `training_dataset` を選びます
6. `access_logs` を選びます
7. 右上の `接続` をクリックします

画面で確認すること:

- `BigQuery` コネクタが選ばれている
- 対象プロジェクト、データセット、テーブルが選択されている

押すボタン:

- `作成`
- `データソース`
- `BigQuery`
- `接続`

画面キャプチャ:

![Step 10 BigQuery データソースを作成する](./images/looker-step10-create-data-source.png)

## Step 11. データソースを確認する

操作:

1. フィールド一覧画面を確認します
2. データ型が正しいか確認します
3. 問題なければ右上の `レポートを作成` をクリックします

画面で確認すること:

- `event_time` が日付/日時として認識されている
- `status` と `duration_ms` が数値として認識されている
- `service`、`level`、`endpoint` が文字列として認識されている

押すボタン:

- `レポートを作成`

画面キャプチャ:

![Step 11 データソースを確認する](./images/looker-step11-check-fields.png)

## Step 12. レポートにデータを追加する

参考 URL:

- `https://docs.cloud.google.com/looker/docs/studio/create-a-report?hl=ja`

操作:

1. `レポートに追加` または確認ダイアログが表示されたら内容を確認します
2. `レポートに追加` をクリックします

画面で確認すること:

- 新しいレポート画面が開く
- グリッド付きの編集画面が表示される

押すボタン:

- `レポートに追加`

画面キャプチャ:

![Step 12 レポートにデータを追加する](./images/looker-step12-add-to-report.png)

## Step 13. スコアカードを追加する

操作:

1. 上部メニューの `グラフを追加` をクリックします
2. `スコアカード` を選びます
3. レポート上の任意の位置に配置します

設定:

- 指標: `レコード数`

画面で確認すること:

- 総イベント数が 1 つのカードとして表示される

押すボタン:

- `グラフを追加`
- `スコアカード`

画面キャプチャ:

![Step 13 スコアカードを追加する](./images/looker-step13-add-scorecard.png)

## Step 14. level 別件数の円グラフを追加する

操作:

1. `グラフを追加` をクリックします
2. `円グラフ` を選びます
3. レポート上に配置します

設定:

- ディメンション: `level`
- 指標: `レコード数`

画面で確認すること:

- `INFO`、`WARN`、`ERROR` の分布が表示される

押すボタン:

- `グラフを追加`
- `円グラフ`

画面キャプチャ:

![Step 14 level 別件数の円グラフを追加する](./images/looker-step14-add-pie-level.png)

## Step 15. service 別件数の棒グラフを追加する

操作:

1. `グラフを追加` をクリックします
2. `棒グラフ` を選びます
3. レポート上に配置します

設定:

- ディメンション: `service`
- 指標: `レコード数`

画面で確認すること:

- `frontend`、`api`、`worker` ごとの件数が表示される

押すボタン:

- `グラフを追加`
- `棒グラフ`

画面キャプチャ:

![Step 15 service 別件数の棒グラフを追加する](./images/looker-step15-add-bar-service.png)

## Step 16. エラー一覧の表を追加する

操作:

1. `グラフを追加` をクリックします
2. `表` を選びます
3. レポート上に配置します
4. 右側の設定で次のディメンションを指定します

設定:

- ディメンション: `event_time`
- ディメンション: `service`
- ディメンション: `endpoint`
- ディメンション: `status`
- ディメンション: `duration_ms`
- ディメンション: `user_id`

フィルタ:

- `フィルタを追加`
- 条件: `含める`
- フィールド: `level`
- 条件: `次と等しい`
- 値: `ERROR`

画面で確認すること:

- `ERROR` のみが表に表示される

押すボタン:

- `グラフを追加`
- `表`
- `フィルタを追加`

画面キャプチャ:

![Step 16 エラー一覧の表を追加する](./images/looker-step16-add-error-table.png)

## Step 17. 時系列グラフを追加する

操作:

1. `グラフを追加` をクリックします
2. `時系列` を選びます
3. レポート上に配置します

設定:

- ディメンション: `event_time`
- 指標: `レコード数`
- 内訳ディメンション: `level`

画面で確認すること:

- 時系列の件数推移が表示される
- `level` ごとに色分けされる

押すボタン:

- `グラフを追加`
- `時系列`

画面キャプチャ:

![Step 17 時系列グラフを追加する](./images/looker-step17-add-time-series.png)

## Step 18. 期間コントロールを追加する

操作:

1. 上部の `コントロールを追加` をクリックします
2. `期間の指定` を選びます
3. レポート上に配置します

画面で確認すること:

- 期間を切り替える UI が表示される

押すボタン:

- `コントロールを追加`
- `期間の指定`

画面キャプチャ:

![Step 18 期間コントロールを追加する](./images/looker-step18-add-date-range.png)

## Step 19. サービスフィルタを追加する

操作:

1. `コントロールを追加` をクリックします
2. `プルダウン リスト` を選びます
3. レポート上に配置します

設定:

- コントロール フィールド: `service`

画面で確認すること:

- `frontend`、`api`、`worker` を選べるようになる

押すボタン:

- `コントロールを追加`
- `プルダウン リスト`

画面キャプチャ:

![Step 19 サービスフィルタを追加する](./images/looker-step19-add-service-filter.png)

## Step 20. 保存と共有

操作:

1. 左上のレポート名をクリックして名前を変更します
2. 例として `BigQuery Log Training Dashboard` とします
3. 必要に応じて右上の `共有` をクリックします

画面で確認すること:

- レポート名が変更されている
- 必要なら共有設定が開ける

押すボタン:

- レポート名
- `共有`

画面キャプチャ:

![Step 20 保存と共有](./images/looker-step20-save-share.png)

## よくあるつまずき

### 1. BigQuery のテーブルが Looker Studio に出てこない

確認ポイント:

- GCP プロジェクトが正しいか
- データセット名が正しいか
- BigQuery の権限があるか

### 2. 日時が文字列扱いになっている

確認ポイント:

- `event_time` を `TIMESTAMP` で読み込んでいるか

### 3. 数値が集計できない

確認ポイント:

- `status`、`duration_ms` が `INT64` になっているか

### 4. Looker Studio のグラフが意図通りに表示されない

確認ポイント:

- ディメンションと指標が逆になっていないか
- フィルタ条件が強すぎないか

## 参考リンク

- BigQuery データセット作成:
  https://cloud.google.com/bigquery/docs/datasets?hl=ja
- BigQuery スキーマ設定:
  https://cloud.google.com/bigquery/docs/schemas?hl=ja
- BigQuery と Looker Studio の接続:
  https://docs.cloud.google.com/looker/docs/studio/connect-to-google-bigquery?hl=ja
- BigQuery データソース作成チュートリアル:
  https://docs.cloud.google.com/looker/docs/studio/tutorial-create-a-bigquery-data-source?hl=ja
