# Terraform for Koyeb / Koyeb の Terraform

Manages the production Koyeb configuration (app, service, environment variables and the Secrets they reference) as code. Tracked in #730.
本番の Koyeb の構成（アプリ・サービス・環境変数と参照する Secret）をコードで管理します。#730 で進めています。

No resources are defined yet: the existing app and service will be imported (#735, #736), not created.
まだリソースは定義していません。既存のアプリとサービスは作り直さず import します（#735、#736）。

## Prerequisites / 前提

- Terraform `~> 1.17` (macOS: `brew tap hashicorp/tap && brew install hashicorp/tap/terraform`)
- A Koyeb API token in the `KOYEB_TOKEN` environment variable (#733). Never commit it.
  - Koyeb の API トークンを環境変数 `KOYEB_TOKEN` に設定する（#733）。コミットしない。

## Usage / 使い方

```bash
cd infra/terraform
terraform init       # downloads the provider pinned in .terraform.lock.hcl
terraform validate
terraform plan       # needs KOYEB_TOKEN
```

## Files that must never be committed / コミットしないファイル

State (`*.tfstate`) and variable files (`*.tfvars`) can contain secret values, so the root `.gitignore` excludes them. State will live in a remote backend (#732).
state（`*.tfstate`）と変数ファイル（`*.tfvars`）には機密の値が入りうるため、ルートの `.gitignore` で除外しています。state はリモートに置きます（#732）。

`.terraform.lock.hcl` is committed so every machine and CI uses the same provider build.
`.terraform.lock.hcl` はコミットし、手元と CI で同じプロバイダを使います。
