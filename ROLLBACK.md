# Rollback

Every change made on 2026-07-26 and how to reverse it. Nothing here was destructive
and nothing needs a reinstall to undo.

## 1. Filtered DNS on this Mac's network services

**What changed:** DNS on `Wi-Fi`, `AX88179A`, `Thunderbolt Bridge` and `iPhone USB`
set to `185.228.168.10` / `185.228.169.11`. Previously all four were empty
(inheriting `192.168.40.1` from DHCP).

**To reverse — return to router-supplied DNS:**

```bash
for svc in "Wi-Fi" "AX88179A" "Thunderbolt Bridge" "iPhone USB"; do
  networksetup -setdnsservers "$svc" "Empty"
done
```

**To verify it reverted:**

```bash
networksetup -getdnsservers "Wi-Fi"   # expect: There aren't any DNS Servers set
```

No admin password required. Effective immediately.

**To reverse only one service**, run the single command for that service name.

## 2. Configuration profile — installed 2026-09-07

**What it changes:** locked DoH resolver, macOS adult-website filter, and Chrome
policies (SafeSearch forced, Chrome's own DoH disabled, public DoH endpoints
blocklisted). It does **not** restrict YouTube and does **not** disable incognito.

**To reverse:**

System Settings → General → Device Management (or Privacy & Security → Profiles) →
select **Home Family Safety** → **−** (remove). Requires the admin password.

Or from a terminal:

```bash
sudo profiles remove -identifier gy.matsolutions.familysafety
```

Removing it restores Chrome's defaults, turns off the Safari adult filter, releases
the DNS lock and re-enables Chrome's own Secure DNS — which lets Chrome resolve around
the CleanBrowsing filter entirely. The plain-DNS setting from item 1 remains until you
also do item 1.

## 3. iCloud Private Relay (if you turn it off)

System Settings → Apple Account → iCloud → Private Relay → back **on**.

## 4. Bing SafeSearch hosts pin (if you run it)

**What it changes:** appends a marked block to `/etc/hosts` pinning `bing.com`,
`www.bing.com` and `cn.bing.com` to `strict.bing.com`'s addresses.

**To reverse:**

```bash
sudo ~/Documents/Home-Network-Family-Safety/fix-bing-safesearch.sh remove
```

The script deletes only its own marked block, so nothing else in `/etc/hosts` is
touched. It is idempotent — re-running apply never duplicates entries.

## 5. Router

**Nothing was changed on the router.** No rollback needed. No settings were written,
no firmware touched, no reset performed, no port forwarding altered.

## Full reset to the original state

```bash
for svc in "Wi-Fi" "AX88179A" "Thunderbolt Bridge" "iPhone USB"; do
  networksetup -setdnsservers "$svc" "Empty"
done
sudo profiles remove -identifier gy.matsolutions.familysafety 2>/dev/null
```

Then re-enable Private Relay in System Settings if you turned it off. That returns
this Mac exactly to how it was found.

## If something breaks and you need to diagnose first

A site that stops working is almost always the Adult filter's category matching, not
a fault. Check before rolling anything back:

```bash
dig +short SITE @185.228.168.10     # empty answer = deliberately blocked
dig +short SITE @1.1.1.1             # resolves here = the site is fine, we blocked it
```

If it is a false positive, request a review at `https://cleanbrowsing.org` rather than
disabling the whole filter.
