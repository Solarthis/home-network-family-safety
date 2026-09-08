# Implementation Report

Date: 2026-07-26. Host: macOS 26.4 (build 25E246).

> ### ⚠ SUPERSEDED — read `README.md` first
>
> Written 2026-07-26 against the **CleanBrowsing Family tier**, which was replaced the
> same day by the **Adult filter**. Statements below about Reddit, VPN/Tor sites or
> YouTube being blocked describe the old configuration, not the current one.
>
> Verified live 2026-09-07: `reddit.com`, `nordvpn.com` and `torproject.org` all
> resolve normally and YouTube is **unrestricted**. Google and Bing SafeSearch are
> still forced and adult content is still blocked.
>
> **Do not rebuild the profile from this document.** The authoritative definition is
> `profiles/FamilySafety-Mac.mobileconfig`, which contains **no** `ForceYouTubeRestrict`
> and **no** `IncognitoModeAvailability`.

## Phase 1 — Environment assessed

| Item | Finding |
|---|---|
| OS | macOS 26.4, build 25E246 |
| Active interface | `en0` (Wi-Fi), 802.11ax, 5 GHz ch 44, WPA2 Personal, country code GY |
| Address | 192.168.40.80 / 255.255.255.0 |
| Gateway | 192.168.40.1 |
| DNS before change | 192.168.40.1 (router), forwarding to ISP resolver egressing at 190.124.220.4 |
| IPv6 | **Not active.** Link-local `fe80::` only. No global address, no default IPv6 route, no IPv6 DNS from DHCP. |
| DHCP servers | One (192.168.40.1). No double NAT, no second router, no mesh nodes observed. |
| Topology | Single ISP-supplied GPON gateway |
| Router identity | `micro_httpd` server, `ggh.js` / `router.js` GPON HGU firmware, RSA+AES encrypted login form. Gateway MAC OUI `00:B8:C2` = Heights Telecom T Ltd. Exact model not readable without login. |
| Devices on LAN | 5 besides the gateway. Most use randomised MACs (phones/laptops). Not profiled further, per privacy scope. |
| VPN / proxy / Tor apps | **None installed.** Checked `/Applications`, `~/Applications`, `/Library/LaunchDaemons`, `/Library/LaunchAgents`. |
| Browsers installed | Safari, Google Chrome only |
| VPN network services | None (`scutil --nc list` empty) |
| System proxies | Disabled (web and secure web) |
| Manual DNS overrides | None pre-existing |
| iCloud Private Relay | `networkserviceproxy` running with cached configuration — **likely enabled, must be turned off manually** |
| SIP | **Disabled** |
| MDM enrolment | Could not check without root; no managed preferences directory exists, so almost certainly not enrolled |

## Phase 2 — Filtering design decision

**Chosen: CleanBrowsing Adult Filter.**

Evaluated against the alternatives:

- **NextDNS** is the most configurable option and is the only one that natively blocks
  DoH endpoints and Apple Private Relay as categories. Rejected as the *network-wide*
  resolver because its plain-DNS anycast addresses require the household's public IP
  to be registered to the profile. When the ISP rotates the IP, unregistered queries
  fall back to NextDNS's **unfiltered** default. That is a silent fail-open, which is
  the worst possible failure mode for this goal.
- **Cloudflare 1.1.1.3 / 1.0.0.3 for Families** blocks adult content and malware but
  does **not** enforce SafeSearch, does not enforce YouTube Restricted Mode, and does
  not block proxy/VPN categories. Too weak on its own.
- **CleanBrowsing Adult Filter** blocks adult/explicit content and forces SafeSearch
  on Google and DuckDuckGo. It does **not** block proxy/VPN or mixed-content domains
  and does **not** force YouTube Restricted Mode — those belong to the **Family** tier,
  which was tried first and rejected as too aggressive. Free, no account, no IP
  registration, IPv4 and IPv6, and supports plain DNS, DoH and DoT. It fails *closed*,
  not open.

Pi-hole was not used. Per scope, blocklists alone are not a substitute for proper
adult-content categorisation.

## Phase 3 — Router-wide filtering

**NOT IMPLEMENTED. Blocked.**

The router admin password is not available (label damaged, password not otherwise
recoverable during this session). Per instruction, no brute force, no credential
stuffing, no authentication bypass, no exploitation and no factory reset was attempted.
None of those were performed.

What was done: the admin interface was identified and reached at
`http://192.168.40.1/login.html`. Ports 80, 443 and 53 are open on the gateway. The
HTTPS listener presents a self-signed placeholder certificate (`CN=example.com`), so
the admin UI should be used over plain HTTP on the LAN only.

Consequence: **no DHCP DNS change, no parental-control categories, no SafeSearch
enforcement, no guest-network policy and no per-device profiles are in effect for any
device other than this Mac.**

No router setting was modified. No configuration backup could be exported, because
export requires an authenticated session.

## Phase 4 — DNS bypass prevention

**Gateway-level: NOT IMPLEMENTED.** Requires router access.

Measured baseline — every bypass path is currently **wide open** from the LAN:

| Path | Result |
|---|---|
| UDP/53 to 8.8.8.8, 1.1.1.1, 9.9.9.9, 208.67.222.222 | All succeed |
| TCP/53 to 8.8.8.8, 1.1.1.1 | All succeed |
| DoT TCP/853 to 8.8.8.8, 1.1.1.1, 9.9.9.9 | All open |
| DoH 443 to `cloudflare-dns.com`, `dns.google` | Both HTTP 200 |

So any device on this Wi-Fi can today select its own resolver and see unfiltered
content. Closing this needs the router's firewall.

**Device-level: implemented for this Mac** (see Phase 5) — a locked DoH profile plus
Chrome policy that disables Chrome's own resolver and blocklists 19 public DoH
endpoints.

## Phase 5 — This Mac

### Applied and active now

Filtered resolver set on **every** network service, not just Wi-Fi:

```
networksetup -setdnsservers "Wi-Fi"              185.228.168.10 185.228.169.11
networksetup -setdnsservers "AX88179A"           185.228.168.10 185.228.169.11
networksetup -setdnsservers "Thunderbolt Bridge" 185.228.168.10 185.228.169.11
networksetup -setdnsservers "iPhone USB"         185.228.168.10 185.228.169.11
```

Stored in `/Library/Preferences/SystemConfiguration/preferences.plist`, so it is
persistent across reboot, DHCP renewal and Wi-Fi reconnection, and it overrides
whatever DNS the router hands out.

Confirmed no pre-existing manual DNS override, proxy or VPN needed removing — there
were none.

**Bing SafeSearch pin** — `fix-bing-safesearch.sh` run with `sudo`. Appends a marked
block to `/etc/hosts` pinning `bing.com`, `www.bing.com` and `cn.bing.com` to
`strict.bing.com`. Closes a verified failure in the DNS provider's own documented
behaviour. Applies to Safari and every app, not just Chrome. Idempotent and reversible.

**Chrome policies applied to the `com.google.Chrome` preference domain** as an interim
layer, so they take effect before the configuration profile is installed:

```
DnsOverHttpsMode          off
ForceGoogleSafeSearch     true
```

`ForceYouTubeRestrict` and `IncognitoModeAvailability` were also written here
originally and were **removed on 2026-07-26** with the move to the Adult filter.
Confirmed absent from `~/Library/Preferences/com.google.Chrome.plist` on 2026-09-07.

Caveat: written to the user domain, these are user-modifiable. The configuration
profile supersedes them with mandatory versions that require the admin password to
remove. This is a stopgap, not the real control.

### Installed 2026-09-07

`profiles/FamilySafety-Mac.mobileconfig` — validated with `plutil -lint`. Three payloads:

1. **`com.apple.dnsSettings.managed`** — locks system-wide DNS to
   `https://doh.cleanbrowsing.org/doh/adult-filter/` with `ProhibitDisablement`.
   This is stronger than the plain-DNS setting above in three ways: it is encrypted
   so the ISP cannot see or tamper with queries, it cannot be changed in System
   Settings without removing the profile, and **it follows the Mac onto any network** —
   hotspots, tethering, cafe Wi-Fi — not just home.
2. **`com.apple.familycontrols.contentfilter`** — enables the macOS built-in adult
   website filter, which covers Safari and system web views. This is the
   "Limit Adult Websites" control.
3. **`com.google.Chrome`** — `DnsOverHttpsMode=off`, `BuiltInDnsClientEnabled=false`
   (stops Chrome resolving around the system resolver), `ForceGoogleSafeSearch=true`
   and `ForceSafeSearch=true`, plus a `URLBlocklist` of 19 known public DoH endpoints
   and an allowlist for CleanBrowsing's own.

   **No `ForceYouTubeRestrict`. No `IncognitoModeAvailability`.** Both were dropped on
   2026-07-26. YouTube and incognito are deliberately unrestricted — do not add them
   back.

### Not done, needs you

- **iCloud Private Relay** is still on. It must be turned off in
  System Settings → your Apple Account → iCloud → Private Relay. It routes traffic
  around local DNS and will defeat the filter in Safari.
- **Screen Time** content restrictions were not set. The profile's content-filter
  payload covers the same ground; Screen Time additionally lets you set a separate
  passcode that a non-admin user cannot clear.
- **Non-admin accounts.** This account (`mike`) is in `admin`. Anyone using an admin
  account can remove the profile. A genuinely enforced setup needs day-to-day users on
  standard (non-admin) accounts, with the admin password held by someone else.

## Phase 6 — Other devices

Not automatable from here. See `DEVICE-CHECKLIST.md`.

## Phase 7 — Maximum-restriction option

Not activated. Allowlist-only mode would block most of the internet and needs your
explicit approval before anyone builds it. Described in `LIMITATIONS.md`.

## Credential handling

No router password, Wi-Fi password, recovery code or other secret was recovered,
requested in chat, written to any file in this folder, or recorded in any log or
transcript produced by this work. The Wi-Fi password was never needed — this Mac was
already connected.
