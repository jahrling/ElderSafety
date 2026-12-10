# Publishing to the Chrome Web Store and Edge Add-ons

To install ElderSafety for every user and profile on a Windows PC (`hardening/install-for-all-users.ps1`),
it has to be in a store first. Chrome and Edge ignore the force-install policy for extensions that aren't
in a store, unless the PC is joined to a company domain or managed by one. A store listing also gives
automatic updates.

You can publish to one store or both. Edge can install the Chrome Web Store version, so **Chrome alone is
enough** for one PC. Publish to Edge Add-ons as well if you want Microsoft's review and the Edge store link.

## 1. Build the zip
```bash
npm install
```
```bash
npm run zip
```
This makes `eldersafety-<version>.zip` with `manifest.json` at the top. A GitHub Release built from a
version tag has the same zip attached.

## 2. Chrome Web Store (one-time $5)
1. Sign up at the Chrome Web Store Developer Dashboard (`chrome.google.com/webstore/devconsole`) and pay
   the one-time $5 fee. Use a Google account you'll keep. Google asks you to verify an email address.
2. **New item** → upload the zip.
3. **Store listing**: a short description, at least one 1280×800 screenshot (`docs/images/` has
   some to crop), the 128px icon from `extension/icons/`, category *Tools* (or *Accessibility*).
4. **Privacy** tab:
   - **Single purpose:** "Warns older adults about scam sales pages and fake tech-support pages,
     and pauses risky card payments until a family member is consulted."
   - **Permissions:**
     - `storage`: saves the helper's name, photo and settings, and the scam-topic list, on this computer.
     - `alarms`: refreshes the scam-topic list every 6 hours and checks for updates weekly.
     - **Host access (all sites):** scams can be on any site, so each page is read inside the browser to
       spot warning signs. Nothing about the page is sent anywhere.
   - **Remote code:** No. (Only JSON data is downloaded, never code.)
   - **Data usage:** tick nothing. Certify the three statements (not sold, not used for unrelated
     purposes, not used for credit).
   - **Privacy policy URL:** `https://jahrling.github.io/ElderSafety/privacy.html` (needs GitHub Pages
     turned on for the `docs/` folder, see below).
5. **Distribution** → Visibility: **Unlisted**. Only people with the link can find it.
6. **Submit for review.** Review usually takes a few days. Extensions that read every site can take
   longer.

**The Chrome ID** is the 32 letters at the end of the listing's address
(`chromewebstore.google.com/detail/eldersafety/<ID>`) and also shows in the dashboard.

## 3. Edge Add-ons (free, optional)
1. Register at Microsoft Partner Center (`partner.microsoft.com`) → Microsoft Edge program. It's free.
2. **Create new extension** → upload the same zip.
3. **Availability** → **Hidden** (the Edge version of "unlisted").
4. Properties and Store listing: reuse the text above, plus the same privacy policy URL.
5. Submit. Review usually takes up to a week.

**The Edge ID** is the 32 letters at the end of the listing's address
(`microsoftedge.microsoft.com/addons/detail/eldersafety/<ID>`). It's different from the Chrome ID.

## 4. Turn on GitHub Pages (needed for the privacy and uninstall pages)
On GitHub: repo **Settings → Pages → Build and deployment → Deploy from a branch → `main`, folder
`/docs`** → Save. After a minute, `https://jahrling.github.io/ElderSafety/privacy.html` and
`uninstalled.html` load. If you fork the project, change `UNINSTALL_PAGE` in
`extension/src/shared/config.ts` to your own Pages address.

## 5. Install on the PC
From an administrator PowerShell, in the `hardening` folder:
```powershell
.\install-for-all-users.ps1 -ChromeId <Chrome ID> -EdgeId <Edge ID>
```
Leave out `-EdgeId` if you only published to Chrome. See `hardening/README.md` for details.

## Later versions
Raise `version` in `extension/manifest.json`, run `npm run zip`, and upload the new zip to each store
(**Package → Upload new package**). The PCs update by themselves. The release workflow can upload to
the Chrome Web Store automatically once its API secrets are set (see `.github/workflows/release.yml`).
