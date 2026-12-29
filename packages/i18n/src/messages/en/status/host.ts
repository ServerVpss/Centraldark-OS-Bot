import { defineMessages } from "../../../message";

export const messages = defineMessages("status.host", {
  "status.host.registered": "Registered this {productName} for WebRTC access.",
  "status.host.keyRotated": "Server key changed. Paired devices stay paired.",
  "status.host.identityUpdated": "Server identity updated.",
  "status.host.starting": "Starting the WebRTC host…",
  "status.host.ready": "This {productName} is ready for WebRTC connections.",
  "status.host.readyEmailSubject": "Your {productName} server is ready",
  "status.host.readyEmailTitle": "Your server is ready",
  "status.host.readyEmailInstructions":
    "Sign in to {productName} with this email address. Then select {name} from your server list.",
  "status.host.readyEmailOpen": "Go to {productName}",
  "status.host.readyEmailHelp": "Need help? Reply to this email.",
  "status.host.readyEmailFooter": "You received this email because you ordered a custom server.",
  "status.host.computerLinkEmailSubject": "Set up {productName} on your computer",
  "status.host.computerLinkEmailIntro": "Open this email on your computer. Your phone waits for it.",
  "status.host.computerLinkEmailStepInstall": "Download and install {productName}.",
  "status.host.computerLinkEmailStepSignIn": "Sign in with this email address.",
  "status.host.computerLinkEmailStepPhone": "Go back to your phone. It connects by itself.",
  "status.host.computerLinkEmailDownload": "Download {productName}",
  "status.host.computerLinkEmailFooter":
    "You received this email because you asked for it in the {productName} app on your phone.",
  "status.host.signalLost": "Other devices cannot reach this {productName} now. It connects again.",
  "status.host.stopping": "Making this {productName} private…",
  "status.host.private": "This {productName} is private.",
  "status.host.removed": "This {productName} was removed from your account. Publish it again to share it.",
});
