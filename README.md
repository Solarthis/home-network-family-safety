# Porn blocking — this Mac

Changed 2026-07-26 to **adult content only**, at Mike's request.

> **Status 2026-09-07 — profile installed and verified.**
>
> The July change edited this folder and the `networksetup` DNS but never reinstalled
> the configuration profile, so the **old Family-tier profile stayed active for six
> weeks** — forcing YouTube Restricted Mode (error 151) and disabling incognito the
> whole time. The corrected profile is now installed and verified.
>
> **`sudo profiles install` fails silently on unsigned profiles, and `open` only
> stages one.** Neither takes effect until you approve it in
> System Settings -> General -> Device Management. After editing a profile, always
> re-check what is actually live:
>
> ```bash
> plutil -p "/Library/Managed Preferences/com.google.Chrome.plist" | grep -i youtube
> dscacheutil -q host -a name www.youtube.com | grep ip_address
> ```
>
> A `216.239.38.119` or `.120` answer means Restricted Mode is back on.

## What it does now

Blocks pornography. That's it.

- Resolver: **CleanBrowsing Adult filter** — `185.228.168.10` / `185.228.169.11`
  (IPv6 `2a0d:2a00:1::1` / `2a0d:2a00:2::1`, DoH
  `https://doh.cleanbrowsing.org/doh/adult-filter/`)
- Google and Bing forced to SafeSearch, so image search can't serve explicit results
- Set on all four network services, survives reboot, reconnect and DHCP renewal
- Applies at the OS level, so every browser and app gets it

## What it deliberately does NOT do

The earlier setup used CleanBrowsing's **Family** tier, which was too aggressive. It
blocked Reddit, VPN and Tor sites, and forced YouTube into Restricted Mode. All of
that is gone.

| | Before (Family tier) | Now (Adult filter) |
|---|---|---|
| Porn | blocked | **blocked** |
| Reddit | blocked | **works** |
| YouTube | Restricted Mode forced | **normal, unrestricted** |
| VPN / Tor sites | blocked | **work** |
| Chrome incognito | disabled | **works** |
| Google / Bing SafeSearch | forced | **still forced** |

## If something gets wrongly blocked

```bash
dig +short SITE @185.228.168.10   # empty = we blocked it
dig +short SITE @1.1.1.1          # resolves = site is fine, filter caught it
```

False positive: report it at cleanbrowsing.org rather than turning the filter off.

## To undo everything

See `ROLLBACK.md`. Short version:

```bash
for svc in "Wi-Fi" "AX88179A" "Thunderbolt Bridge" "iPhone USB"; do
  networksetup -setdnsservers "$svc" "Empty"
done
sudo ~/Documents/Home-Network-Family-Safety/fix-bing-safesearch.sh remove
```

## Other files

`IMPLEMENTATION-REPORT.md`, `TEST-RESULTS.md`, `LIMITATIONS.md`, `DEVICE-CHECKLIST.md`,
`ROLLBACK.md`, `ROUTER-BACKUP-LOCATION.md`.

**Note:** the first four were written against the old Family-tier setup. Their
descriptions of Reddit, VPN and YouTube being blocked are now out of date — the table
above is what's true. The resolver addresses in them were updated.

`profiles/` holds two optional configuration profiles (Mac, and iPhone/iPad). Neither
is installed. They lock DNS so it can't be changed without an admin password, and the
Mac one adds Safari's adult-site filter. Optional — the setup above already works
without them.

No passwords or secrets are stored in this folder.
