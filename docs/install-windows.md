# Installing on a Windows PC

## For every user and profile at once (admin)
Once the extension is in a store, run `hardening/install-for-all-users.ps1` from an administrator
PowerShell (see `hardening/README.md`). It installs ElderSafety in every Chrome and Edge profile for
every Windows user and keeps it updated. Then do step 2 below in each profile.

## Once the extension is published (one profile)
1. Open the private store link (Chrome Web Store or Edge Add-ons — the listing is *unlisted*, so
   only people with the link can find it) and click **Add**.
2. The setup page opens. Fill in your name, phone, a short message and a photo of the two of you;
   set an unlock code and a settings PIN. Everything stays on that PC.
3. Optional: paste your family config URL (see `caregiver-guide.md`).
4. Apply `hardening/browser-policies.reg` (see `hardening/README.md`).

Updates install automatically: the browsers check the stores every few hours, and ElderSafety also
asks for an update check once a week. Scam-topic data refreshes every 6 hours without a new version.

## Before publishing / for testing
1. Install Node.js 20+, then in this repo: `npm install` and `npm run build`.
2. Open `chrome://extensions` (or `edge://extensions`), turn on **Developer mode**,
   click **Load unpacked**, choose the `dist` folder.
Unpacked extensions do not auto-update, and only one profile gets it each time (repeat in every
Chrome and Edge profile). The machine-wide script can't use an unpacked copy: on a home PC, the
browsers only force-install extensions that are in a store.

## Publishing (maintainers)
See `publishing.md` for the step-by-step store checklist, the privacy policy page and where to find
the extension IDs.
