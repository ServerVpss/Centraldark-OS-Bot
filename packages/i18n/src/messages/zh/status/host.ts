import type { PartialTranslation } from "../../../message";
import type { messages as source } from "../../en/status/host";

export const messages = {
  "status.host.registered": "已为此 {productName} 注册 WebRTC 访问。",
  "status.host.keyRotated": "服务器密钥已更换。已配对的设备仍保持配对。",
  "status.host.identityUpdated": "服务器标识已更新。",
  "status.host.starting": "WebRTC 主机启动中…",
  "status.host.ready": "此 {productName} 已可接受 WebRTC 连接。",
  "status.host.readyEmailSubject": "你的 {productName} 服务器已就绪",
  "status.host.readyEmailTitle": "你的服务器已就绪",
  "status.host.readyEmailInstructions": "使用此邮箱地址登录 {productName}，然后在服务器列表中选择“{name}”。",
  "status.host.readyEmailOpen": "前往 {productName}",
  "status.host.readyEmailHelp": "需要帮助？请回复这封邮件。",
  "status.host.readyEmailFooter": "你收到这封邮件是因为你订购了自定义服务器。",
  "status.host.computerLinkEmailSubject": "在电脑上设置 {productName}",
  "status.host.computerLinkEmailIntro": "请在电脑上打开这封邮件。你的手机正在等待连接。",
  "status.host.computerLinkEmailStepInstall": "下载并安装 {productName}。",
  "status.host.computerLinkEmailStepSignIn": "用这个邮箱地址登录。",
  "status.host.computerLinkEmailStepPhone": "回到手机。它会自动连接。",
  "status.host.computerLinkEmailDownload": "下载 {productName}",
  "status.host.computerLinkEmailFooter": "你收到这封邮件，是因为你在手机上的 {productName} 应用中提出了请求。",
  "status.host.signalLost": "其他设备目前无法连接到本 {productName}。正在重新连接。",
  "status.host.stopping": "正在把此 {productName} 设为私有…",
  "status.host.private": "此 {productName} 是私有的。",
  "status.host.removed": "本 {productName} 已从你的账户中移除。如需共享，请重新发布。",
} as const satisfies PartialTranslation<typeof source>;
