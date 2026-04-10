# 新人向け Splunk SPL ハンズオン

## この資料の使い方

この資料は、Splunk の検索画面で実際に SPL を入力しながら学ぶための演習集です。

進め方:

1. まず問題を読む
2. 自分で SPL を考える
3. Splunk で実行する
4. 模範解答と見比べる

対象データ:

```spl
index=main sourcetype=tutorial_access
```

## 演習 1. まず全体を見る

### 問題

学習用ログ全体を検索してください。

### ヒント

- まずは対象条件だけで十分です

### 模範解答

```spl
index=main sourcetype=tutorial_access
```

### 解説

SPL はまず「どのデータを見るか」を決めることが重要です。

## 演習 2. エラーログだけを見る

### 問題

`ERROR` レベルのログだけを表示してください。

### 模範解答

```spl
index=main sourcetype=tutorial_access level=ERROR
```

### 解説

フィールド名と値を空白区切りで並べるだけで条件指定できます。

## 演習 3. API サービスのログだけを見る

### 問題

`service=api` のログだけを表示してください。

### 模範解答

```spl
index=main sourcetype=tutorial_access service=api
```

## 演習 4. 主要な項目だけ見やすく表示する

### 問題

時刻、レベル、サービス、エンドポイント、ステータス、処理時間だけを表示してください。

### 模範解答

```spl
index=main sourcetype=tutorial_access
| table _time level service endpoint status duration_ms
```

### 解説

`table` は生ログを見やすく整理したいときに便利です。

## 演習 5. レベル別の件数を集計する

### 問題

`INFO`、`WARN`、`ERROR` の件数を集計してください。

### 模範解答

```spl
index=main sourcetype=tutorial_access
| stats count by level
```

## 演習 6. サービス別の件数を集計する

### 問題

`frontend`、`api`、`worker` ごとのイベント件数を集計してください。

### 模範解答

```spl
index=main sourcetype=tutorial_access
| stats count by service
```

## 演習 7. ステータスコード 500 の件数を調べる

### 問題

`status=500` のログ件数を数えてください。

### 模範解答

```spl
index=main sourcetype=tutorial_access status=500
| stats count
```

## 演習 8. エンドポイント別のアクセス数を並べる

### 問題

エンドポイントごとの件数を多い順に表示してください。

### 模範解答

```spl
index=main sourcetype=tutorial_access
| stats count by endpoint
| sort - count
```

## 演習 9. サービス別の平均処理時間を出す

### 問題

`duration_ms` の平均値をサービスごとに集計してください。

### 模範解答

```spl
index=main sourcetype=tutorial_access
| stats avg(duration_ms) as avg_duration_ms by service
```

### 発展

小数点を丸めたい場合:

```spl
index=main sourcetype=tutorial_access
| stats avg(duration_ms) as avg_duration_ms by service
| eval avg_duration_ms=round(avg_duration_ms,2)
```

## 演習 10. 直近のエラー一覧を表示する

### 問題

エラーログだけを新しい順で見やすく表示してください。

### 模範解答

```spl
index=main sourcetype=tutorial_access level=ERROR
| table _time service endpoint status duration_ms user_id
| sort - _time
```

## 演習 11. WARN 以上の注意ログを確認する

### 問題

`WARN` と `ERROR` の両方を対象にして一覧を表示してください。

### 模範解答

```spl
index=main sourcetype=tutorial_access (level=WARN OR level=ERROR)
| table _time level service endpoint status duration_ms
```

## 演習 12. API サービスで発生したエラーを数える

### 問題

`service=api` かつ `level=ERROR` の件数を数えてください。

### 模範解答

```spl
index=main sourcetype=tutorial_access service=api level=ERROR
| stats count
```

## 演習 13. 処理時間が長いログだけを探す

### 問題

`duration_ms` が 500 以上のイベントだけを表示してください。

### 模範解答

```spl
index=main sourcetype=tutorial_access
| where duration_ms >= 500
| table _time level service endpoint status duration_ms
```

### 解説

`where` は比較条件を使いたいときに便利です。

## 演習 14. エラー判定フラグを作る

### 問題

`status >= 500` をエラーとみなし、サービス別のエラー件数を集計してください。

### 模範解答

```spl
index=main sourcetype=tutorial_access
| eval is_error=if(status>=500, 1, 0)
| stats sum(is_error) as error_count by service
```

## 演習 15. 時系列でレベル別推移を見る

### 問題

1 分単位で `INFO`、`WARN`、`ERROR` の件数推移を表示してください。

### 模範解答

```spl
index=main sourcetype=tutorial_access
| timechart span=1m count by level
```

## 演習 16. ステータスコード別の分布を見る

### 問題

ステータスコードごとの件数を集計してください。

### 模範解答

```spl
index=main sourcetype=tutorial_access
| stats count by status
| sort status
```

## 演習 17. ユーザーごとのアクセス件数を見る

### 問題

`user_id` ごとのイベント件数を集計してください。

### 模範解答

```spl
index=main sourcetype=tutorial_access
| stats count by user_id
| sort - count
```

## 演習 18. フロントエンドの checkout 関連だけを見る

### 問題

`service=frontend` かつ `endpoint=/checkout` のログを表示してください。

### 模範解答

```spl
index=main sourcetype=tutorial_access service=frontend endpoint=/checkout
```

## 演習 19. 500 系だけをサービス別に集計する

### 問題

`status >= 500` のログだけを対象に、サービス別件数を出してください。

### 模範解答

```spl
index=main sourcetype=tutorial_access
| where status >= 500
| stats count by service
```

## 演習 20. 遅い API を探す

### 問題

`service=api` のうち、平均処理時間が高いエンドポイントを表示してください。

### 模範解答

```spl
index=main sourcetype=tutorial_access service=api
| stats avg(duration_ms) as avg_duration_ms count by endpoint
| sort - avg_duration_ms
```

## まとめ演習 1

### 問題

`worker` サービスについて、エラー件数と平均処理時間を同時に見てください。

### 模範解答

```spl
index=main sourcetype=tutorial_access service=worker
| eval is_error=if(level="ERROR", 1, 0)
| stats count as total_count sum(is_error) as error_count avg(duration_ms) as avg_duration_ms
```

## まとめ演習 2

### 問題

各サービスについて、総件数、エラー件数、平均処理時間を 1 つの表にしてください。

### 模範解答

```spl
index=main sourcetype=tutorial_access
| eval is_error=if(level="ERROR", 1, 0)
| stats count as total_count sum(is_error) as error_count avg(duration_ms) as avg_duration_ms by service
| eval avg_duration_ms=round(avg_duration_ms,2)
| sort - error_count
```

## まとめ演習 3

### 問題

API の検索系エンドポイント `/api/search` に注目し、時系列で WARN の発生件数を確認してください。

### 模範解答

```spl
index=main sourcetype=tutorial_access service=api endpoint=/api/search level=WARN
| timechart span=1m count
```

## 講師向けの使い方メモ

- 最初は `table` を多めに使って、生ログとフィールドの関係を理解してもらう
- そのあと `stats` に進むと理解しやすい
- `where` と `eval` は中級への入口として扱う
- `timechart` は最後に見せると、可視化につながって理解が深まる

## 関連資料

- 入門資料: [splunk_spl_intro.md](c:/apps/tprog/splunk/docs/splunk_spl_intro.md)
