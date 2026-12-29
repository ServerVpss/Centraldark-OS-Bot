import { defineMessages } from "../../../message";

export const messages = defineMessages("error.update", {
  "error.update.unsupported": "Updates are available in installed desktop builds.",
  "error.update.notReady": "An update is not ready to install.",
  "error.update.restartFailed": "{productName} could not restart to install the update.",
  "error.update.downloadStalled": "The update download stopped responding. Try again.",
  "error.update.downloadStopped": "The update download stopped. Check the internet connection, then try again.",
  "error.update.installFailed": "Could not install the update. Quit and reopen {productName}, then try again.",
  "error.update.notInstalled": "The last restart did not install the update. Restart to try again.",
  "error.update.notInstalledAgain":
    "The update did not install again. Download {productName} from openbot.run/download and install it manually.",
  "error.update.needsAdministrator":
    "{productName} could not install the update by itself, because macOS asks for an administrator password to replace {productName}. Click Restart on this computer, then enter the password.",
  "error.update.downloadFailed": "Could not download the update. Try again.",
  "error.update.signatureNotConfirmed":
    "{productName} could not verify the update. Try again. If this error continues, download {productName} from openbot.run/download.",
  "error.update.macSignatureRejected":
    "macOS could not verify the update’s signature. Download {productName} from openbot.run/download and install it manually.",
  "error.update.checkFailed": "Could not check for updates. Try again.",
  "error.update.checkStalled": "The update check stopped responding. Try again.",
  "error.update.checkOffline": "Could not reach the update service. Check your internet connection, then try again.",
  "error.update.checkUnavailable":
    "The update service did not answer. {productName} tries again on its own in a few minutes.",
  "error.update.checkUnavailableLater":
    "The update service did not answer. {productName} tries again on its own in about an hour.",
  "error.update.checkNoRelease":
    "No published update was found for this platform. {productName} tries again on its own in a few minutes.",
  "error.update.checkNoReleaseLater":
    "No published update was found for this platform. {productName} tries again on its own in about an hour.",
  "error.update.managedByNix": "Nix installs updates for this copy of {productName}. Update it with Nix.",
  "error.update.managedByHost":
    "Updates on this Mac are installed by the host. The update stays ready until the host's maintenance runs.",
  "error.update.siblingSession":
    "Another {productName} session is still running from this application. Stop {productName} in every other macOS user account first, then install the update again.",
  "error.update.siblingSessionSameAccount":
    "Another {productName} process is still running in this user account. Quit it, then install the update again.",
  "error.update.siblingCheckFailed": "Could not verify other {productName} sessions. Try again before installing.",
  "error.update.readOnlyLocation":
    "{productName} cannot install updates from this location. Quit {productName}. In Finder, drag {productName} into the Applications folder (if it is already there, drag it out and back in). Then open {productName} and install the update again.",
  "error.update.appImageMissing":
    "{productName} cannot install the update because its AppImage file was moved, renamed or replaced. Quit {productName}, then open the AppImage file again.",
  "error.update.appImageReadOnly":
    "{productName} cannot install updates in the folder of its AppImage file. Quit {productName}, move the AppImage file to a folder in your home folder, then open it and install the update again.",
  "error.update.remoteDisabled": "Updates from server admins are turned off on this computer.",
  "error.update.restartStarted": "{productName} is already restarting to install the update.",
  "error.update.alreadyRestarting": "{productName} is already restarting.",
});
