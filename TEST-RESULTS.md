# Test Results

Date: 2026-07-26. All tests run from this Mac (192.168.40.80).

No real explicit content was opened, requested or downloaded at any point. Adult
category verification was done by proving the **Family filter tier** is active using
non-explicit signals — forced SafeSearch rewrites and the proxy/VPN/mixed-content
categories, which CleanBrowsing ships only in the same tier as the adult category.

## 1. Active resolver

```
scutil --dns | grep nameserver
  nameserver[0] : 185.228.168.10
  nameserver[1] : 185.228.169.11
```

**PASS** — the intended family-filtering resolver is active on this Mac.

## 2. Filter tier is live (category proof)

Queried against `185.228.168.10`:

| Domain | Category | Result | Verdict |
|---|---|---|---|
| `nordvpn.com` | VPN | no answer | **PASS** blocked |
| `expressvpn.com` | VPN | no answer | **PASS** blocked |
| `torproject.org` | Anonymiser | no answer | **PASS** blocked |
| `reddit.com` | Mixed content | no answer | **PASS** blocked |
| `tumblr.com` | Mixed content | `192.0.77.40` | allowed — Tumblr banned adult content in 2018, not categorised |

These four categories ship only in the Family tier. Their being blocked establishes
the Family tier — which includes pornography, nudity and explicit content — is the
active profile.

## 3. Search engine SafeSearch enforcement

| Query | Answer | Expected | Verdict |
|---|---|---|---|
| `www.google.com` | `216.239.38.120` | `forcesafesearch.google.com` = `216.239.38.120` | **PASS** |
| `www.youtube.com` | `216.239.38.119` | `restrictmoderate.youtube.com` = `216.239.38.119` | **PARTIAL** — Moderate, not Strict |
| `duckduckgo.com` | CNAME `safe.duckduckgo.com` | safe variant | **PASS** |
| `www.bing.com` | `204.79.197.220` | `strict.bing.com` = `150.171.27.16` | **FAIL** — not enforced by DNS. **Fixed separately, see §3a.** |

### 3a. Bing SafeSearch — remediated 2026-07-26

`fix-bing-safesearch.sh` run with `sudo`. Re-tested through the system resolver:

| Host | Before | After | Verdict |
|---|---|---|---|
| `bing.com` | `204.79.197.220` | `150.171.27.16` | **PASS** |
| `www.bing.com` | `204.79.197.220` | `150.171.27.16` | **PASS** |
| `cn.bing.com` | — | `150.171.28.16` | **PASS** |

Site still functional, not merely broken: `curl https://www.bing.com/` returns **200**
with a valid certificate, so TLS is clean and Bing works normally — just locked into
SafeSearch. Google (`216.239.38.120`) and DuckDuckGo unaffected by the change.

Applies to every browser and app on this Mac, Safari included, because it is at the
hosts-file layer rather than in browser policy.

Phase 9 outcome: this was a genuine test failure, diagnosed to the DNS provider not
honouring its own documented behaviour, corrected by a different mechanism, and
re-tested to a pass.

- Google SafeSearch cannot be turned off in the browser: the DNS answer forces it.
- YouTube gets **Moderate** Restricted Mode from DNS. The Chrome payload in the
  pending profile raises Chrome to **Strict** (`ForceYouTubeRestrict=2`). Safari will
  remain at Moderate. Recorded as a limitation.
- **Bing SafeSearch is not enforced**, contrary to CleanBrowsing's own documentation.
  Verified twice. Recorded as a limitation with a workaround in `LIMITATIONS.md`.

## 4. No collateral damage to ordinary use

| Domain | Result |
|---|---|
| `github.com` | `4.228.31.150`, HTTPS 200 — **PASS** |
| `claude.ai` | `160.79.104.10` resolves; HTTP 403 is that site's bot filter reacting to `curl`, not a DNS block — **PASS** |
| `api.openai.com` | `162.159.140.245` — **PASS** |
| `bankofbaroda.com` | `103.104.75.43` — **PASS** |

Development tools, Git, Claude Code, OpenAI/Codex access and banking are unaffected.

## 5. End-to-end through the OS resolver

Not just `dig @server` — through `dscacheutil`, which is what applications actually use:

```
nordvpn.com     -> BLOCKED (no A record)
torproject.org  -> BLOCKED (no A record)
reddit.com      -> BLOCKED (no A record)
github.com      -> 4.228.31.150
claude.ai       -> 160.79.104.10
www.google.com  -> 216.239.38.120   (forced SafeSearch)

curl https://nordvpn.com/  -> 000 (connection failed, blocked)
curl https://github.com/   -> 200
```

**PASS** — filtering applies at the operating-system level, so it covers every
application, not just browsers.

## 6. Persistence

DNS is written to `/Library/Preferences/SystemConfiguration/preferences.plist` under
the Wi-Fi service:

```
"DNS" => { "ServerAddresses" => [ "185.228.168.10", "185.228.169.11" ] }
```

This is the persistent store, so it survives reboot, DHCP renewal and Wi-Fi
reconnect, and takes precedence over DHCP-supplied DNS.

### Observed test — Wi-Fi power cycle (forces a full DHCP cycle)

```
networksetup -setairportpower en0 off ; sleep 5 ; networksetup -setairportpower en0 on
  -> reassociated after ~4s, IP=192.168.40.80

scutil --dns              -> 185.228.168.10 / 185.228.169.11
ipconfig getpacket en0    -> domain_name_server (ip_mult): {192.168.40.1}
```

This is the important line: **the router handed out `192.168.40.1` as DNS, and the Mac
ignored it** and kept using CleanBrowsing. Resolution after reconnect:

```
www.google.com -> 216.239.38.120   (still forced SafeSearch)
www.bing.com   -> 150.171.27.16    (still forced strict)
nordvpn.com    -> BLOCKED
github.com     -> 4.228.31.150     (normal traffic fine)
```

| Scenario | Verdict |
|---|---|
| DHCP renewal | **PASS — observed.** Router-supplied DNS was offered and overridden. |
| Wi-Fi disconnect/reconnect | **PASS — observed.** Full re-association, filter intact. |
| Mac reboot | **NOT YET OBSERVED** — needs an actual restart. Stored in the same persistent plist as the two above, so it is expected to pass, but it has not been watched. |
| Router reboot | **NOT APPLICABLE** — no router config exists to persist |

`ipconfig set en0 DHCP` was attempted first and returned permission denied without
root; the power cycle achieves the same DHCP renewal and additionally covers the
reconnect scenario, so it was used instead.

## 7. Bypass resistance — baseline, before any router work

| Bypass path | Target | Result |
|---|---|---|
| UDP/53 | 8.8.8.8 | reachable — **FAIL** |
| UDP/53 | 1.1.1.1 | reachable — **FAIL** |
| UDP/53 | 9.9.9.9 | reachable — **FAIL** |
| UDP/53 | 208.67.222.222 | reachable — **FAIL** |
| TCP/53 | 8.8.8.8, 1.1.1.1 | reachable — **FAIL** |
| DoT TCP/853 | 8.8.8.8, 1.1.1.1, 9.9.9.9 | port open — **FAIL** |
| DoH 443 | `cloudflare-dns.com` | HTTP 200 — **FAIL** |
| DoH 443 | `dns.google` | HTTP 200 — **FAIL** |

**All eight fail.** Any device on this Wi-Fi can currently point itself at an
unfiltered resolver. This is the single biggest hole and it can only be closed at the
router.

On *this Mac* the pending profile mitigates it: locked DoH, Chrome's own resolver
disabled, and 19 public DoH endpoints blocklisted in Chrome. That does not help any
other device.

## 8. IPv6

```
route -n get -inet6 default   -> no route
ifconfig en0                  -> fe80:: link-local only, no global address
dig -6 @2a0d:2a00:1::         -> connection timed out
```

**PASS by absence.** There is no IPv6 connectivity on this network, so IPv6 cannot be
used to bypass the IPv4 filter today. This is not a permanent guarantee — if the ISP
enables IPv6 later, every non-Mac device would gain an unfiltered path overnight. The
Mac is already covered, because the pending profile lists CleanBrowsing's IPv6
resolvers.

## 9. Not tested — and why

| Test | Status | Reason |
|---|---|---|
| Guest Wi-Fi inherits policy | **BLOCKED** | Requires router login |
| Manual DNS change is overridden by router | **BLOCKED** | Requires router-level redirect, which does not exist yet |
| Port 53 forced/redirected | **BLOCKED** | Requires router firewall |
| DoT bypass fails | **BLOCKED** | Requires router firewall |
| Router reboot persistence | **BLOCKED** | No router config was made |
| Incognito remains filtered | **PARTIAL** | Covered on this Mac by OS-level DNS and by disabling incognito in Chrome. Not verifiable on other devices. |
| Mac reboot persistence | **PENDING** | Needs a restart |
| Other household devices | **BLOCKED** | Requires physical access to each |

These are recorded as blocked rather than assumed to pass.
