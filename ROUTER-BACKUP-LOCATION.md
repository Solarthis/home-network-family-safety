# Router Configuration Backup

## Status: NO BACKUP TAKEN

A configuration backup could not be exported. Exporting requires an authenticated
session on the router's administration interface, and the administrator password was
not available during this session.

## Why there is nothing to back up yet

No router setting was changed. The device is in exactly the state it was found in:

- no DNS change
- no DHCP change
- no firewall or NAT rule change
- no port forwarding change
- no wireless or SSID change
- no firmware change
- no factory reset

So there is no configuration drift to roll back to.

## What is known about the router, without logging in

| Property | Value |
|---|---|
| LAN address | `192.168.40.1` |
| Admin URL | `http://192.168.40.1/login.html` |
| Web server | `micro_httpd` |
| Firmware family | GPON HGU (`ggh.js`, `router.js`, RSA + AES encrypted login) |
| Gateway MAC OUI | `00:B8:C2` — Heights Telecom T Ltd |
| Open ports from LAN | 80, 443, 53 |
| HTTPS certificate | Self-signed placeholder, `CN=example.com` — do **not** rely on it; use plain HTTP on the LAN only |
| Exact model | Not determinable without an authenticated session |
| Country / regulatory domain | GY (Guyana) |

## When access is obtained — do this first, before changing anything

1. Log in at `http://192.168.40.1/login.html`.
2. Find the backup function. On this firmware family it is usually under
   **Management → Backup/Restore**, **Administration → Settings Management**, or
   **Maintenance → Configuration**.
3. Export the configuration file.
4. Save it to `~/Documents/Home-Network-Family-Safety/router-backup/` with the date
   in the filename, e.g. `router-config-2026-07-26.bin`.
5. Update this file to record the filename and the date.

**The backup file may itself contain credentials in encoded form.** Keep it out of
Git, out of any shared folder, and out of any report. Nothing in this documentation
folder is currently committed to version control, and the backup should not be either.

## Recovering access — authorised methods only

**Already attempted and exhausted on 2026-07-26:** this Mac's Keychain was searched
for both internet and generic password entries matching `192.168.40.1`, and Chrome's
saved-login store was searched for the router address. **No saved credential exists.**
Only attribute names were inspected; no password value was read, printed or stored.

The ISP was identified as **GTT** from saved Wi-Fi network entries.

Remaining paths, all of which require the account owner:

1. ~~**Check a saved password** on this Mac.~~ Done — nothing saved. Still worth
   checking a phone, another computer, or a separate password manager.
2. **Check the ISP's app or customer portal.** In Guyana this is GTT or ENet. Account
   owners can often view or reset the gateway credentials there, and sometimes change
   DNS and parental-control settings from the portal without touching the router UI —
   which would achieve the goal directly.
3. **Look again at the router body.** A second label, a sticker under a removable
   foot or panel, a QR code, or a legible model and serial number that lets the exact
   default credential scheme be identified from official documentation.
4. **Call the ISP** and request an authorised administrator credential reset for the
   account owner. This is the normal supported path and usually the fastest one.

Not attempted, and not to be attempted: brute force, credential stuffing, default
password guessing, authentication bypass, firmware exploitation, or a factory reset
to clear the password.

## Why factory reset is off the table

A reset on an ISP-supplied GPON gateway would likely clear PPPoE credentials, VLAN
tagging, the ONT registration, voice service configuration, DHCP reservations and
static addressing. On many Guyanese ISP deployments the line then needs a technician
visit to re-provision.

It should only be considered if all of the following are true: you explicitly
authorise it, the ISP's re-provisioning process is understood, the PPPoE and VLAN
details are in hand, and a rollback plan is written down first.
