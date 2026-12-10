# Windows hardening kit

Free, built-in protections that stop most of what feels like "malware" on an older person's PC.
Do this once, in person or over a remote-help session (see `../docs/anti-malware.md` for RustDesk).

## 1. Clear out what's already there (10 minutes)
1. **Site notifications** — the usual cause of fake "virus" pop-ups in the corner of the screen.
   Chrome: `chrome://settings/content/notifications` → remove every site under "Allowed".
   Edge: `edge://settings/content/notifications` → same.
2. **Extensions** — `chrome://extensions` and `edge://extensions`. Remove anything you don't recognise
   (coupon finders, "PDF converters", search changers).
3. **Remote-control programs** — Settings → Apps → Installed apps. Remove AnyDesk, TeamViewer,
   UltraViewer, ScreenConnect/ConnectWise, Supremo, etc. unless *you* installed them. If you find
   one you didn't install, assume someone has had access: change email and bank passwords from
   another device and call the bank.
4. **Windows version** — Settings → System → About. Windows 10 stopped getting security updates in
   October 2025. Upgrade to Windows 11 if the PC supports it, or enrol in Extended Security Updates.
5. **Microsoft Defender** — Windows Security → Virus & threat protection: real-time protection on,
   run a Full scan. App & browser control → Reputation-based protection → turn on
   **Potentially unwanted app blocking** (block apps *and* downloads).
6. Keep their everyday Windows login a **standard user** (yours stays the admin).

## 2. Apply the browser policies (2 minutes)
From an administrator account, double-click **`browser-policies.reg`** → Yes → restart the browsers.
Check `chrome://policy` and `edge://policy`. It:

| Setting | Effect |
|---|---|
| Block site notifications | No more pop-up "virus" alerts from websites |
| Enhanced Safe Browsing / SmartScreen | Real-time checks against known scam and malware sites |
| Can't click through red warnings | "Deceptive site ahead" really stops them |
| Block dangerous downloads (+ PUA in Edge) | Fake "cleaners", bundled junk and malware files don't download |

Undo any time with `browser-policies-remove.reg`.

## 3. Install ElderSafety for every user and profile
Once ElderSafety is in the Chrome Web Store and/or Edge Add-ons (see `../docs/publishing.md`), run this
once from an **administrator** PowerShell in this folder:

```powershell
.\install-for-all-users.ps1 -ChromeId <Chrome ID> -EdgeId <Edge ID>
```

- It sets the browsers' force-install policy, so ElderSafety appears in **every Chrome and Edge profile
  for every Windows user**, updates itself from the store, and has no Remove button.
- Leave out `-EdgeId` if you only published to Chrome; Edge then installs the Chrome Web Store version.
- Add `-ConfigUrl <your secret Gist raw link>` to preset the family config everywhere.
- Undo with the same command plus `-Remove`.
- If Windows says scripts are disabled, run it once with
  `powershell -ExecutionPolicy Bypass -File .\install-for-all-users.ps1 -ChromeId <id>`.
- Afterwards, open `chrome://policy` and `edge://policy`, click **Reload policies**, and restart the
  browsers. Remove any "Load unpacked" copy so there aren't two.

**Why the store first?** On a home PC (not joined to a company domain), Chrome and Edge only honour the
force-install policy for store-hosted extensions. A "Load unpacked" folder or a self-hosted file is
ignored, so until the listing is approved, load it unpacked in each profile by hand.

## 4. Optional: lock down extensions
`browser-lock-extensions.reg` allows only the extensions you list. Read the comments in the file
first — anything not listed is disabled. Extensions force-installed by `install-for-all-users.ps1`
are always allowed.

## Why not paid antivirus?
See `../docs/anti-malware.md`. Short version: Defender is free, already there, and scores well in
independent tests. Most of the problems come from scams that persuade people to let bad things in,
which no antivirus fully stops — the steps above do more.
