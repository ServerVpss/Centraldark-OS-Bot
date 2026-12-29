import type { PartialTranslation } from "../../../message";
import type { messages as source } from "../../en/status/host";

export const messages = {
  "status.host.registered": "この {productName} を WebRTC アクセス用に登録しました。",
  "status.host.keyRotated": "サーバーキーを変更しました。ペアリング済みのデバイスはそのままです。",
  "status.host.identityUpdated": "サーバーの ID を更新しました。",
  "status.host.starting": "WebRTC ホストを起動しています…",
  "status.host.ready": "この {productName} は WebRTC 接続の準備ができています。",
  "status.host.readyEmailSubject": "{productName} サーバーの準備ができました",
  "status.host.readyEmailTitle": "サーバーの準備ができました",
  "status.host.readyEmailInstructions":
    "このメールアドレスで {productName} にサインインしてください。次に、サーバー一覧から「{name}」を選択してください。",
  "status.host.readyEmailOpen": "{productName} を開く",
  "status.host.readyEmailHelp": "お困りの場合は、このメールにご返信ください。",
  "status.host.readyEmailFooter": "このメールは、カスタムサーバーをご注文いただいた方にお送りしています。",
  "status.host.computerLinkEmailSubject": "コンピューターで {productName} を設定しましょう",
  "status.host.computerLinkEmailIntro":
    "このメールをコンピューターで開いてください。スマートフォンが接続を待っています。",
  "status.host.computerLinkEmailStepInstall": "{productName} をダウンロードしてインストールします。",
  "status.host.computerLinkEmailStepSignIn": "このメールアドレスでサインインします。",
  "status.host.computerLinkEmailStepPhone": "スマートフォンに戻ります。自動で接続します。",
  "status.host.computerLinkEmailDownload": "{productName} をダウンロード",
  "status.host.computerLinkEmailFooter":
    "このメールは、スマートフォンの {productName} アプリでリクエストした方にお送りしています。",
  "status.host.signalLost": "現在、ほかのデバイスからこの {productName} に接続できません。再接続しています。",
  "status.host.stopping": "この {productName} を非公開にしています…",
  "status.host.private": "この {productName} は非公開です。",
  "status.host.removed": "この {productName} はアカウントから削除されました。共有するには、もう一度公開してください。",
} as const satisfies PartialTranslation<typeof source>;
