# Limitations

Written to be useful, not reassuring. Read this part.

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

## The headline

**Right now, only this Mac is protected.** Every other device on the Wi-Fi is
unfiltered. Nothing in this work changed that, because the router could not be
accessed.

I am not going to claim this system cannot be bypassed. It can. Here is exactly how,
ranked by how likely it is.

---

## Confirmed, measured gaps

### 1. No router enforcement at all — the big one

The router admin password is unavailable, so there is no DHCP DNS change, no parental
controls, no guest-network policy and no firewall rules. Consequence, measured:

| Bypass | Status |
|---|---|
| Set your device's DNS to 8.8.8.8 | **Works.** Verified. |
| Use DNS-over-TLS on port 853 | **Works.** Port open to Google, Cloudflare, Quad9. |
| Use DNS-over-HTTPS on port 443 | **Works.** HTTP 200 from `dns.google` and `cloudflare-dns.com`. |
| Use TCP/53 instead of UDP/53 | **Works.** Verified. |

Any phone, tablet, TV or laptop on this network can defeat the filter in about thirty
seconds by changing one setting. **Getting into the router is the fix for all four
rows at once.**

### 2. Bing SafeSearch is not enforced by DNS — RESOLVED

CleanBrowsing documents Bing SafeSearch enforcement. Testing showed it does not happen:
`www.bing.com` returned `204.79.197.220`, not `strict.bing.com`. Verified twice.

**Resolved 2026-07-26.** `fix-bing-safesearch.sh` was run; `bing.com`, `www.bing.com`
and `cn.bing.com` now resolve to the strict endpoints, verified through the system
resolver, with Bing still serving normally over valid TLS. Covers Safari and every
other app, not just Chrome. Google and DuckDuckGo were already correctly forced.

Residual risk: the strict addresses are pinned rather than resolved live. If Microsoft
moves them, Bing will visibly break rather than silently revert to unfiltered — the
safe failure direction — but it will need the script re-run to refresh.

### 3. YouTube is not filtered at all — deliberate

The Family tier forced Restricted Mode via DNS. The Adult filter does not, and the
Chrome payload no longer sets `ForceYouTubeRestrict`. **YouTube is unrestricted in
every browser.** This was chosen on 2026-07-26 because Restricted Mode broke ordinary
and work-related viewing.

Accept the trade-off or reverse it knowingly: YouTube is a large surface for
suggestive material and nothing here filters it. Per-app Restricted Mode on a
household device is the targeted fix, not a return to the Family tier.

### 4. System Integrity Protection is disabled on this Mac

This is significant and predates this work. With SIP off, a determined user with
admin rights can tamper with system-level protections that would otherwise hold,
including managed configuration. Every tamper-resistance claim below is weaker
because of it.

Re-enable by booting to Recovery (hold the power button at startup) → Utilities →
Terminal → `csrutil enable` → restart. Check for software that needed it off first.

### 5. This account is an administrator

An admin can remove the configuration profile and reset DNS in under a minute. Profile
locks stop accidents and casual curiosity. They do not stop a motivated administrator.
Daily use should be on a standard account with the admin password held by someone else.

### 6. iCloud Private Relay is still on

It tunnels Safari traffic and DNS around local settings. Until it is switched off it
undermines the filter on this Mac. One toggle, not yet done.

---

## Structural limits that no home setup can fix

### DoH cannot be fully blocked on consumer hardware

This deserves plain language. DNS-over-HTTPS is ordinary HTTPS traffic on port 443. It
looks identical to visiting a website. A consumer router can block *known* DoH
hostnames, and the Chrome policy here blocklists 19 of them, but anyone can stand up a
new DoH endpoint at any hostname and no blocklist will know about it.

Anything claiming to comprehensively block DoH on a home router is overselling.
Compensate with device-level policy and managed accounts, which is what has been done
on this Mac.

### Mobile data leaves the network entirely

A phone with a SIM does not use your Wi-Fi and does not use your DNS. No router
setting reaches it. Only on-device controls do — iOS Screen Time, Android Private DNS
plus Family Link, or an installed DoH profile.

### A VPN app defeats everything

One VPN install tunnels all traffic, including DNS, past every layer here. The Family
tier used to block VPN *provider websites*, which stopped casual downloads. **The
Adult filter does not** — `nordvpn.com` resolves normally as of 2026-09-07. Nothing
now impedes downloading a VPN client.

Keeping users non-admin, and app installs approval-gated, is what actually addresses
this.

### DNS filtering does not see inside sites

The filter works on domain names. It cannot block explicit material hosted on a domain
that is otherwise allowed — a social platform, a file host, a search engine's image
results, a messaging app, Discord, a Telegram channel. Forced SafeSearch helps on
Google and DuckDuckGo. It does nothing inside apps.

This is the largest category of exposure in practice and it is not a configuration
mistake — it is what domain-level filtering is.

### IPv6 is a dormant risk

There is no IPv6 on this network today, so it cannot be used to bypass anything. If
the ISP enables it, every device except this Mac immediately gains an unfiltered path,
and it will happen silently. Worth re-checking every few months:

```bash
route -n get -inet6 default
```

---

## Maximum Assurance mode — offered, not activated

If the requirement is genuinely "no adult content whatsoever" rather than "block the
categories", category filtering is not sufficient, for the reasons above.

The only design that approaches a near-total guarantee is **allowlist-only**: block
everything by default, permit an explicit list of approved domains.

- Realistic scope: an allowlist that supports normal life runs to several hundred
  domains and needs constant additions.
- It breaks software updates, CDNs, payment flows, embedded content, most apps and a
  lot of work tooling, often in ways that are confusing rather than obviously blocked.
- It needs someone to maintain it, indefinitely.
- Even then it is not absolute: allowed domains can still host or link to material.

**Not activated.** It would disrupt the household's internet, and per your instruction
it requires your explicit approval first. Say the word and it can be built on top of
what exists.

---

## What can honestly be claimed

**Can be claimed, now (re-verified 2026-09-07):** this Mac resolves DNS through the
CleanBrowsing **Adult** filter for every application; adult content is blocked; Google,
DuckDuckGo and Bing are locked to SafeSearch; the setting survives reboot, DHCP renewal
and reconnection; and the profile is installed, so the resolver is encrypted, follows
the Mac to any network, cannot be changed without the admin password, and Chrome cannot
resolve around it.

**Cannot be claimed:** that proxy, VPN, Tor or mixed-content sites are blocked — they
are not, by choice. Nor is YouTube filtered.

**Cannot be claimed:** that the network is filtered. It is not. Four other devices are
unprotected and the gateway blocks nothing.

**Cannot be claimed under any configuration:** that adult content is impossible to
reach. It is not, and no home system makes it so.
