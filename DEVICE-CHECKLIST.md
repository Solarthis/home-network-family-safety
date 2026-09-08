# Device Checklist

Five devices besides the gateway were seen on the LAN. Most present randomised MAC
addresses, which is normal for modern phones and laptops. No attempt was made to
identify who owns what or to inspect their traffic.

Until the router is configured, **each device must be done by hand**. Once the router
is configured, most of this becomes a second layer rather than the only layer.

The one setting that matters most on every device below is the same: point DNS at
the CleanBrowsing Adult Filter and stop the device choosing its own resolver.

```
IPv4  185.228.168.10 , 185.228.169.11
IPv6  2a0d:2a00:1::1  , 2a0d:2a00:2::1
DoH   https://doh.cleanbrowsing.org/doh/adult-filter/
DoT   adult-filter-dns.cleanbrowsing.org
```

---

## Already done automatically

- **This Mac** — filtered DNS on all four network services, persistent. Done.

## Done on this Mac

- `profiles/FamilySafety-Mac.mobileconfig` — **installed 2026-09-07** (locked encrypted
  DNS, Safari adult filter, Chrome policies). Verified active.

## Still needs you, on this Mac

- Turn off iCloud Private Relay.

## Needs physical access to the device

### iPhone / iPad

1. Settings → Screen Time → turn on, **set a passcode a child does not know**.
2. Content & Privacy Restrictions → on.
3. Content Restrictions → Web Content → **Limit Adult Websites**.
4. Content Restrictions → Web Search Content → **Don't Allow** explicit, and set
   Music/Podcasts/News and Apps to an age rating you are happy with.
5. Screen Time → Content & Privacy → **Allow Changes → Don't Allow** for Passcode
   Changes, Account Changes and Cellular Data Changes.
6. Settings → Apple Account → iCloud → **Private Relay off**. This is essential; it
   tunnels around local DNS.
7. Settings → Wi-Fi → (i) next to the network → Configure DNS → **Manual** → add the
   two IPv4 and two IPv6 addresses above.
8. Better than step 7: **AirDrop `profiles/FamilySafety-iOS-Android-DoH.mobileconfig`
   from this Mac.** It is already built and validated. It applies encrypted DNS on
   **Wi-Fi and cellular**, so it keeps working when the phone leaves the house.

   On the phone: accept the AirDrop → Settings shows *Profile Downloaded* → tap it →
   Install → enter the device passcode → Install again. Takes about twenty seconds.

   On an unsupervised iPhone the profile can be removed in Settings, so pair it with
   Screen Time restrictions above, which are passcode-protected.

> **Cellular matters.** Steps 1–6 are the ones that survive a child leaving the Wi-Fi.
> Step 7 only works at home.

### Android

1. Settings → Network & Internet → **Private DNS** → Private DNS provider hostname →
   `adult-filter-dns.cleanbrowsing.org`. This is DoT and applies on Wi-Fi *and*
   mobile data. This is the single most effective Android setting.
2. Google Family Link — link the child's account to a parent account, set web filters
   and SafeSearch, and require approval for app installs.
3. Play Store → Settings → Family → **Parental controls** on, with its own PIN.
4. Disable installing from unknown sources (Settings → Apps → Special access →
   Install unknown apps → off for every app, especially the browser).
5. Remove or block any VPN app — a VPN overrides Private DNS entirely.
6. Chrome → Settings → Privacy → **Use secure DNS → off**, or set to the CleanBrowsing
   DoH URL.
7. Samsung Internet, if present, has its own DNS and content settings — set them too,
   or remove the browser.

### Windows

1. Create a **standard (non-administrator)** account for daily use. This is the step
   that makes the rest stick.
2. Microsoft Family Safety — add the account to a family group, turn on web and search
   filtering.
3. Settings → Network → adapter → DNS → **Manual**, IPv4 and IPv6 addresses above,
   and set DNS-over-HTTPS to **Off** or to the CleanBrowsing template.
4. Edge and Chrome: Group Policy or registry — `DnsOverHttpsMode = off`,
   `ForceGoogleSafeSearch = 1`. Do **not** set `ForceYouTubeRestrict`; it is
   deliberately unset on this household's Macs, so setting it on Windows would make
   the devices behave inconsistently.
5. Block VPN client installation by keeping the user non-admin.

### macOS (other Macs in the house)

Same as this Mac. Copy `profiles/FamilySafety-Mac.mobileconfig` across, install it,
turn off Private Relay, and put daily users on standard accounts.

### Smart TVs and streaming sticks

Most have no per-device DNS setting worth trusting, and many ignore DHCP DNS anyway
(Chromecast, Fire TV and Roku frequently hard-code Google DNS).

- Set DNS manually where the TV allows it.
- Where it does not, **the router is the only option** — which is another reason the
  router password matters.
- Turn on the platform's own parental controls and PIN: Netflix profile maturity
  ratings, YouTube Restricted Mode per app, Prime Video PIN, Roku parental PIN,
  Apple TV Screen Time.

### Game consoles

- **PlayStation** — Family Management → child account → Web Browsing restricted, and
  a parental-control PIN that is not the account password.
- **Xbox** — Microsoft Family Safety, same group as Windows above.
- **Nintendo Switch** — Parental Controls app with its own PIN.
- All three ignore fine-grained DNS controls in practice. Console web browsers are a
  real gap; disabling the browser entirely is the reliable answer.

### Anything with its own mobile data

**This is the gap no home network can close.** A phone with a SIM, a tablet with
cellular, or a mobile hotspot leaves your Wi-Fi and your filtering behind entirely.

The only controls that follow the device off the network are:

- iOS: Screen Time content restrictions with a parent-held passcode.
- Android: Private DNS (DoT) + Family Link.
- A DoH configuration profile installed on the device.

Router filtering does nothing for these. Plan accordingly.

---

## Who should hold the passwords

A trusted adult — **not Claude, and ideally not the person being protected** — should
set and keep:

- the router administrator password;
- the Screen Time / Family Link / Family Safety passcode, different from the device
  unlock code;
- the macOS and Windows administrator passwords, with daily users on standard accounts;
- any DNS-service account recovery codes.

Self-enforcement where the same person holds every key is a speed bump, not a control.
That is a statement of fact about the design, not a judgement about anyone.
