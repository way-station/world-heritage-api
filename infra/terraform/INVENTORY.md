# Koyeb inventory / Koyeb の現状の設定

What is configured in Koyeb today, recorded before importing it into Terraform (#734). Read with the Koyeb API on 2026-12-30. No secret values are recorded here: environment variables are listed by name only.
Terraform に import する前に、Koyeb の今の設定を書き出したものです（#734）。2026-12-30 に Koyeb の API で読み取りました。機密の値は書いていません。環境変数は名前だけです。

## Summary / 概要

The API runs nowhere today: both API services were paused on 2026-09-02. They are copies of each other (same repository, branch, builder, environment variable names; the last deployment, 2026-08-18, went to both). The difference is the instance and scaling.
今、API はどこでも動いていません。API のサービスは 2 つとも 2026-09-02 に停止しています。2 つは同じ内容の複製で（リポジトリ・ブランチ・Builder・環境変数の名前が同じ。最後のデプロイ 2026-08-18 も両方に同時に入った）、違いはインスタンスとスケーリングだけです。

Decided: keep the app `changing-cynde` (imported in #735) and delete `intelligent-margery` (instance `nano`, paid). The service itself cannot be imported (the provider does not read `app_name` or `definition` back, so an import plans a replacement), so #736 declares a new one with the Dockerfile builder and the dashboard-made service is deleted before it is created. The instance stays `free`; it can be raised through a Terraform diff if the API must stay awake.
決定: app `changing-cynde`（#735 で import 済み）を残し、`intelligent-margery`（`nano`、有料）は削除します。サービスは import できない（プロバイダが `app_name` と `definition` を読み込まず、import すると作り直しになる）ため、#736 で Dockerfile の Builder を使う新しいサービスを書き、作る前にダッシュボードで作ったサービスを削除します。インスタンスは `free` のままで、常に起動させる必要が出たら Terraform の差分で上げます。

Update (2026-12-31): the dashboard-made service in `changing-cynde` and the app `intelligent-margery` were deleted, and Terraform created the new service (`4dd35e5a-0d7f-4022-8806-5eabc046f486`, Dockerfile builder). The database behind it changed too: Aiven retired its free MySQL plan and deleted the data on 2026-12-21, so production now uses Neon PostgreSQL (#795), rebuilt with the steps in the README (#796). The tables below describe the state read on 2026-12-30.
更新（2026-12-31）: `changing-cynde` のダッシュボードで作ったサービスと、app `intelligent-margery` を削除し、Terraform で新しいサービス（`4dd35e5a-0d7f-4022-8806-5eabc046f486`、Dockerfile の Builder）を作りました。DB も変わりました。Aiven が無料の MySQL のプランを終え、2026-12-21 にデータを削除したため、本番は Neon の PostgreSQL（#795）になり、README の手順でデータを作り直しました（#796）。下の表は 2026-12-30 に読み取った時点の状態です。

## Apps / アプリ

| App | ID | Status | Created | Domain |
|---|---|---|---|---|
| `changing-cynde` | `190a64e9-336e-49e1-9665-f36fb9ff2e0b` | PAUSED | 2026-03-03 | `changing-cynde-matthew-dev-9721bc8a.koyeb.app` |
| `intelligent-margery` | `5252c257-231d-4752-af6c-250a145918aa` | PAUSED | 2026-03-03 | `intelligent-margery-matthew-dev-f5434205.koyeb.app` |
| `developed-therese` | `34002233-4beb-4d84-b6d7-3eef2caa2133` | UNHEALTHY | 2026-03-03 | `developed-therese-matthew-dev-a2f84313.koyeb.app` |

`developed-therese` holds the old `world-heritage-frontend` service (latest deployment canceled). The frontend now runs on GitHub Pages, so it is out of scope here.
`developed-therese` は古い `world-heritage-frontend` のサービスです（最新のデプロイは取り消し）。フロントエンドは今 GitHub Pages で動いているので、ここでは扱いません。

## API services / API のサービス

Both services are named `world-heritage-api`, of type `WEB`.
2 つとも名前は `world-heritage-api`、種類は `WEB` です。

| Setting / 設定 | `changing-cynde` | `intelligent-margery` |
|---|---|---|
| Service ID | `5db23c65-6d4b-4c97-a1fe-c7865c0eb063` | `fcd341d9-6ea5-411e-b77c-c9865c6aa209` |
| Status | PAUSED since 2026-09-02 | PAUSED since 2026-09-02 |
| Latest deployment | 2026-08-18, STOPPED | 2026-08-18, STOPPED |
| Instance type | `free` | `nano` (paid / 有料) |
| Scaling | min 0, max 1 (scales to zero; deep sleep after 3900 s idle / アクセスがないと停止) | min 1, max 1 (always on / 常時起動) |
| Build cache | skipped (`skip_cache = true`) | used |

Shared by both / 両方で共通:

| Setting / 設定 | Value / 値 |
|---|---|
| Git repository | `github.com/zigzagdev/world-heritage-api` (the old name: the repository is now `way-station/world-heritage-api`) / 旧名（今は `way-station/world-heritage-api`） |
| Branch | `main` |
| Autodeploy on push / push で自動デプロイ | on (`no_deploy_on_push = false`) |
| Build directory (`workdir`) | `src` |
| Builder | buildpack, no build command, no run command (the buildpack reads `src/Procfile`) / buildpack。ビルド・実行コマンドの指定なし（`src/Procfile` を使う） |
| Region | `was` (Washington, D.C.) |
| Port | `8000`, HTTP |
| Route | `/` → port `8000` |
| Health check | TCP on port `8000`; grace period 5 s, interval 30 s, timeout 5 s, restart limit 3 |
| Deployment strategy | rolling |
| Volumes, config files | none / なし |

## Environment variables / 環境変数

18 variables, the same names on both services. **All are plain values: none references a Koyeb Secret, and the organization has no Koyeb Secrets.** This includes keys and passwords (`APP_KEY`, `DB_PASSWORD`, `ALGOLIA_ADMIN_KEY`, `ALGOLIA_WRITE_KEY`). #738 moves them to Koyeb Secrets so their values stay out of Terraform code and state.
2 つのサービスで同じ 18 個です。**すべて直接の値で、Koyeb Secret を参照しているものはありません。organization に Koyeb Secret もありません。** 鍵やパスワード（`APP_KEY`、`DB_PASSWORD`、`ALGOLIA_ADMIN_KEY`、`ALGOLIA_WRITE_KEY`）も直接の値です。#738 でこれらを Koyeb Secret に移し、値が Terraform のコードと state に入らないようにします。

Update (2026-12-30, #736): `APP_KEY`, `DB_HOST`, `DB_USERNAME`, `DB_PASSWORD`, `ALGOLIA_SEARCH_KEY`, `ALGOLIA_ADMIN_KEY` and `ALGOLIA_WRITE_KEY` were copied into Koyeb Secrets (`api-app-key`, `api-db-host`, `api-db-username`, `api-db-password`, `api-algolia-search-key`, `api-algolia-admin-key`, `api-algolia-write-key`) without printing the values, and the `changing-cynde` service was saved (not deployed) with references to them.
更新（2026-12-30、#736）: `APP_KEY`、`DB_HOST`、`DB_USERNAME`、`DB_PASSWORD`、`ALGOLIA_SEARCH_KEY`、`ALGOLIA_ADMIN_KEY`、`ALGOLIA_WRITE_KEY` を、値を表示せずに Koyeb Secret（`api-app-key`、`api-db-host`、`api-db-username`、`api-db-password`、`api-algolia-search-key`、`api-algolia-admin-key`、`api-algolia-write-key`）に写しました。`changing-cynde` のサービスは、それを参照する設定で保存だけしています（デプロイはしていません）。

| Name | Kind / 種類 | Note / 備考 |
|---|---|---|
| `APP_ENV` | value | |
| `APP_DEBUG` | value | |
| `APP_KEY` | value | secret → Koyeb Secret (#738) |
| `APP_URL` | value | |
| `LOG_CHANNEL` | value | set `stderr` for the Dockerfile build (#641) / Dockerfile ビルドでは `stderr` にする |
| `SESSION_DRIVER` | value | |
| `DB_CONNECTION` | value | |
| `DB_HOST` | value | |
| `DB_PORT` | value | |
| `DB_DATABASE` | value | |
| `DB_USERNAME` | value | |
| `DB_PASSWORD` | value | secret → Koyeb Secret (#738) |
| `ALGOLIA_APP_ID` | value | |
| `ALGOLIA_INDEX` | value | |
| `ALGOLIA_SEARCH_KEY` | value | search-only key / 検索専用のキー |
| `ALGOLIA_ADMIN_KEY` | value | secret → Koyeb Secret (#738) |
| `ALGOLIA_WRITE_KEY` | value | secret → Koyeb Secret (#738) |
| `VITE_API_BASE_URL` | value | a frontend build variable; the API does not read it / フロントエンドのビルド用で、API は読まない |

## Differences with `src/.env.example` / `src/.env.example` との違い

In Koyeb, not active in `.env.example` / Koyeb にあり、`.env.example` では有効になっていないもの:

- `DB_HOST`, `DB_PORT`, `DB_DATABASE`, `DB_USERNAME`, `DB_PASSWORD`: commented out in `.env.example`, which defaults to `DB_CONNECTION=sqlite` / `.env.example` ではコメントアウトされている（既定は `sqlite`）
- `ALGOLIA_APP_ID`, `ALGOLIA_INDEX`, `ALGOLIA_SEARCH_KEY`, `ALGOLIA_ADMIN_KEY`, `ALGOLIA_WRITE_KEY`: missing from `.env.example` / `.env.example` にない
- `VITE_API_BASE_URL`: missing from `.env.example`, and not used by the API / `.env.example` になく、API も使わない

Read by the app but not set in Koyeb, so the default applies / アプリが読むが Koyeb に設定がなく、既定値になるもの:

- `FRONTEND_URL`: default `http://localhost:3876`. It sets the CORS allowed origin (`config/cors.php`) and Sanctum's stateful domain (`config/sanctum.php`), so requests from the GitHub Pages frontend are rejected until it is set / 既定は `http://localhost:3876`。CORS の許可元と Sanctum の設定に使われるため、設定するまで GitHub Pages のフロントエンドからのリクエストは弾かれる
- `CACHE_STORE` (default `database`), `QUEUE_CONNECTION` (default `database`), `FILESYSTEM_DISK` (default `local`)
- `APP_NAME`, `APP_TIMEZONE`, `APP_LOCALE` and the other Laravel defaults in `.env.example` / そのほか `.env.example` にある Laravel の既定の項目
- `DEEPL_API_KEY`, `GOOGLE_TRANSLATE_KEY`: used only by the data build commands, not by API requests / データ構築のコマンドだけが使い、API のリクエストでは使わない

## Notes for the import / import に向けたメモ

- Update the Git repository to `github.com/way-station/world-heritage-api` when the service is imported or switched; the old name only works through GitHub's redirect / import か切り替えのときに、Git のリポジトリを新しい名前に直す。旧名は GitHub の転送で動いているだけ
- The production image listens on `$PORT` (#642); the service exposes port `8000`, so the container must receive `PORT=8000` / 本番イメージは `$PORT` で待ち受ける。サービスのポートは `8000` なので、コンテナに `PORT=8000` が渡る必要がある
- The health check is TCP; the image also serves `GET /healthz`, so an HTTP check is possible after the switch / ヘルスチェックは TCP。イメージは `/healthz` も返すので、切り替え後は HTTP のチェックにできる
