# Terraform for Koyeb / Koyeb の Terraform

Manages the production Koyeb configuration (app, service, environment variables and the Secrets they reference) as code. Tracked in #730.
本番の Koyeb の構成（アプリ・サービス・環境変数と参照する Secret）をコードで管理します。#730 で進めています。

No resources are defined yet: the existing app and service will be imported (#735, #736), not created.
まだリソースは定義していません。既存のアプリとサービスは作り直さず import します（#735、#736）。

## Prerequisites / 前提

- Terraform `~> 1.17` (macOS: `brew tap hashicorp/tap && brew install hashicorp/tap/terraform`)
- A Koyeb API token in the `KOYEB_TOKEN` environment variable (#733). Never commit it.
  - Koyeb の API トークンを環境変数 `KOYEB_TOKEN` に設定する（#733）。コミットしない。
- Access to the HCP Terraform organization `way-station`, and `terraform login` run once on your machine (the token is saved in `~/.terraform.d/credentials.tfrc.json`, outside the repository)
  - HCP Terraform の organization `way-station` に参加し、手元で一度 `terraform login` を実行する（トークンはリポジトリの外の `~/.terraform.d/credentials.tfrc.json` に保存される）

## Usage / 使い方

```bash
cd infra/terraform
terraform init       # downloads the provider pinned in .terraform.lock.hcl
terraform validate
terraform plan       # needs KOYEB_TOKEN
```

## State / state の置き場所

State is stored in HCP Terraform (#732), set in `backend.tf`:
state は HCP Terraform に置いています（#732）。設定は `backend.tf` にあります。

| Item / 項目 | Value / 値 |
|---|---|
| Organization | `way-station` |
| Workspace | `worldheritage-api-prod` |
| Execution mode | Local: `plan` / `apply` run on your machine or in CI; HCP Terraform only stores the state. The Koyeb token never goes to HCP Terraform. / 実行は手元か CI。HCP Terraform は state の保存だけを行い、Koyeb のトークンは渡さない |
| History / 履歴 | Every state version is kept in the workspace's States tab / すべての版が workspace の States タブに残る |
| Locking / ロック | A run locks the workspace; a second run fails with `workspace already locked` / 実行中は workspace がロックされ、同時に実行すると `workspace already locked` で止まる |
| Sharing / 共有 | Remote state sharing with other workspaces is off / ほかの workspace からの state の参照はオフ |

### Who can read the state / state を見られる人

Only members of the `owners` team of the `way-station` organization. Today that is one person (the repository maintainer). Add someone only if they also need to change production, because the state shows every managed setting.
`way-station` organization の `owners` チームのメンバーだけです。現在は 1 人（リポジトリのメンテナー）です。state には管理しているすべての設定が載るため、本番の設定を変える必要がある人だけを追加してください。

To unlock a workspace left locked by a failed run: workspace → Settings → Locking, or `terraform force-unlock` with the lock ID from the error.
失敗した実行でロックが残った場合は、workspace の Settings → Locking から外すか、エラーに出たロック ID で `terraform force-unlock` を実行します。

## Files that must never be committed / コミットしないファイル

State (`*.tfstate`) and variable files (`*.tfvars`) can contain secret values, so the root `.gitignore` excludes them.
state（`*.tfstate`）と変数ファイル（`*.tfvars`）には機密の値が入りうるため、ルートの `.gitignore` で除外しています。

`.terraform.lock.hcl` is committed so every machine and CI uses the same provider build.
`.terraform.lock.hcl` はコミットし、手元と CI で同じプロバイダを使います。
