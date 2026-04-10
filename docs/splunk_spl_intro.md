# 新人向け Splunk SPL 入門

## この資料の目的

この資料は、ローカルの学習用 Splunk 環境を使って、SPL の基本を理解するための入門資料です。

対象読者:

- Splunk をこれから触る人
- ログ検索や集計の基本を学びたい人
- ダッシュボード作成の前に SPL の考え方を身につけたい人

この資料でできるようになること:

- `index` と `sourcetype` の意味がわかる
- 検索条件でログを絞り込める
- `stats` を使って集計できる
- `table` や `sort` で見やすく整形できる
- `timechart` で時系列に可視化できる

## 学習に使うデータ

今回の学習では、以下のようなサンプルログを使います。

```text
2026-04-07T09:00:46+09:00 level=WARN service=api endpoint=/api/search status=429 duration_ms=245 region=ap-northeast-1 user_id=u004
```

この 1 行には、次のような情報が入っています。

- 時刻: `2026-04-07T09:00:46+09:00`
- レベル: `WARN`
- サービス名: `api`
- エンドポイント: `/api/search`
- ステータスコード: `429`
- 処理時間: `245`
- リージョン: `ap-northeast-1`
- ユーザーID: `u004`

Splunk では、このようなログからフィールドを取り出して検索や集計を行います。

## この環境での基本条件

今回の学習データは以下で取り込まれています。

- `index=main`
- `sourcetype=tutorial_access`

そのため、最初の検索は基本的に以下から始めます。

```spl
index=main sourcetype=tutorial_access
```

この「まず対象を決める」という書き方が、SPL の基本です。

## SPL の考え方

SPL は、次の流れで考えるとわかりやすいです。

1. 対象を決める
2. 条件で絞る
3. 集計する
4. 表示を整える

たとえば、エラーログをサービス別に集計したい場合はこう書きます。

```spl
index=main sourcetype=tutorial_access level=ERROR
| stats count by service
```

意味は次のとおりです。

- 前半: `tutorial_access` の中から `level=ERROR` を探す
- 後半: `service` ごとに件数を数える

## まず覚えたい基本形

### 1. 対象を指定する

```spl
index=main sourcetype=tutorial_access
```

### 2. 条件で絞る

```spl
index=main sourcetype=tutorial_access level=ERROR
```

```spl
index=main sourcetype=tutorial_access service=api
```

```spl
index=main sourcetype=tutorial_access status=500
```

### 3. 集計する

```spl
index=main sourcetype=tutorial_access
| stats count by level
```

```spl
index=main sourcetype=tutorial_access
| stats count by service
```

### 4. 表示を整える

```spl
index=main sourcetype=tutorial_access
| table _time level service endpoint status duration_ms
```

```spl
index=main sourcetype=tutorial_access
| stats count by endpoint
| sort - count
```

## よく使うコマンド

### `stats`

集計を行うコマンドです。

例:

```spl
index=main sourcetype=tutorial_access
| stats count by level
```

よく使う関数:

- `count`
- `avg`
- `sum`
- `min`
- `max`

例:

```spl
index=main sourcetype=tutorial_access
| stats avg(duration_ms) by service
```

### `table`

表示したい列だけに絞るコマンドです。

```spl
index=main sourcetype=tutorial_access level=ERROR
| table _time service endpoint status duration_ms user_id
```

### `sort`

並び替えを行うコマンドです。

```spl
index=main sourcetype=tutorial_access
| stats count by endpoint
| sort - count
```

`-` は降順です。

### `where`

計算後の結果に条件をかけたいときに使います。

```spl
index=main sourcetype=tutorial_access
| stats avg(duration_ms) as avg_ms by service
| where avg_ms > 300
```

### `eval`

新しいフィールドを作るときに使います。

```spl
index=main sourcetype=tutorial_access
| eval is_error=if(status>=500, 1, 0)
| stats sum(is_error) as error_count by service
```

### `timechart`

時系列で集計したいときに使います。

```spl
index=main sourcetype=tutorial_access
| timechart span=1m count by level
```

## まず覚えるべきフィールド

この教材でよく使うフィールドは以下です。

- `_time`
- `level`
- `service`
- `endpoint`
- `status`
- `duration_ms`
- `region`
- `user_id`

## 学習のコツ

初心者のうちは、次の順番で SPL を組み立てるのがおすすめです。

1. まず対象だけ書く
2. 条件を 1 つ追加する
3. `table` で見える形にする
4. 慣れてきたら `stats` に変える

たとえば、いきなり難しい集計を書くのではなく、先にこう書きます。

```spl
index=main sourcetype=tutorial_access service=api
| table _time level endpoint status duration_ms
```

そのあとで集計に変えます。

```spl
index=main sourcetype=tutorial_access service=api
| stats count by status
```

## 初学者がつまずきやすい点

### 1. いきなり `stats` から始めてしまう

まずは生ログを見て、どんなフィールドがあるか確認してください。

```spl
index=main sourcetype=tutorial_access
| head 10
```

### 2. 対象条件を書かない

最初に `index` と `sourcetype` を書く癖をつけると、意図したデータだけを見やすくなります。

### 3. フィールド名を想像で書く

実際にログを見て、存在するフィールドを確認してから書くのが安全です。

### 4. `table` と `stats` の違いがあいまい

- `table` は行をそのまま見せる
- `stats` は集計して要約する

この違いを意識すると理解しやすくなります。

## まず覚えたい 10 個の検索

```spl
index=main sourcetype=tutorial_access
```

```spl
index=main sourcetype=tutorial_access level=ERROR
```

```spl
index=main sourcetype=tutorial_access service=frontend
```

```spl
index=main sourcetype=tutorial_access status=500
```

```spl
index=main sourcetype=tutorial_access
| stats count by level
```

```spl
index=main sourcetype=tutorial_access
| stats count by service
```

```spl
index=main sourcetype=tutorial_access
| stats avg(duration_ms) by service
```

```spl
index=main sourcetype=tutorial_access
| stats count by endpoint
| sort - count
```

```spl
index=main sourcetype=tutorial_access
| table _time level service endpoint status duration_ms
```

```spl
index=main sourcetype=tutorial_access
| timechart span=1m count by level
```

## 次に進むための観点

この資料を終えたら、次は以下に進むとよいです。

- `where` や `eval` を使った条件判定
- エラー率の算出
- SLA 風の集計
- ダッシュボード用の検索設計
- 複数のログ形式の比較

## 関連資料

- ハンズオン演習: [splunk_spl_hands_on.md](c:/apps/tprog/splunk/docs/splunk_spl_hands_on.md)
