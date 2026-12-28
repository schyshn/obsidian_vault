## 概要
 自宅の機器を集中管理するための環境


## 背景
  ネットワークに接続される機器は増える一方、通常だと各メーカのアプリ等をそれぞれ導入する必要があり管理コストが増加。
  HomeAssistantに一本化し、様々な状態を見える化/制御出来る状態にする。



## 構成等
### 実行環境
- リポジトリ
  - /home/soichi-yoshino/repos/home-automation
  - 関連サービスをdocker-composeで立ち上げ
- デバイス
  - Ubuntu 24.04.1 LTS
  - 24H稼働

## 制約
- 自宅のネットワーク外への公開は決してしない
  - /home/soichi-yoshino/repos/home_network_management
- 自身のクライアント(AndroidSmartphone)から接続する際は、tailscale経由で接続する


## 関連情報
- 住宅の機器一覧
  - /home/soichi-yoshino/repos/obsidian_vault/general/70_Family/home/基本情報/家の中の機器_整理版.md

## 現状
### 2026/12/28
- 一部の機器のみ登録されている
- 現在の住居で使用しているものだけでなく、以前のアパートで使用していた機器の登録が残っている