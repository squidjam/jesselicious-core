# openScale Tuya BLE Source Ledger

## Upstream evidence

- Project: <https://github.com/oliexdev/openScale>
- Pull request: `oliexdev/openScale#1559`
- Contributor: `d1373rgamedev`
- Reviewed PR head: `d16b478b45aacf153e2278457c1cfff76461e26c`
- Review date: 2026-12-08
- License: GPL-3.0-or-later, compatible with Jesselicious.

## Adapted protocol material

`TuyaBleProtocol.kt` and `TuyaScaleSession.kt` are Jesselicious-owned adaptations of the
PR's `TuyaBleLib` and Silvergear handler concepts:

- AES-128-CBC framing;
- CRC16;
- varint packet framing/reassembly;
- legacy and v2 key derivation;
- `FD50` device-info and pair/login flow;
- DP/v4 DP parsing and time responses;
- weight/impedance DP handling and stable-publication timing.

Jesselicious did not copy openScale UI, storage, Hilt, Compose, Room, user models, or
measurement repositories. GATT transport, credentials, Flutter events, persistence,
privacy behavior, and UI are implemented natively in Jesselicious.

## Review findings retained locally

- `supportFor` requires exact `TY` plus `FD50`, not just the displayed name.
- Stable publication rejects weight below 5 kg.
- Tuya readings must carry a device timestamp within 30 seconds of publication;
  older or untimed datapoints remain unreported while the session waits.
- Credentials are not hard-coded or included in fixtures.
- The target's advertising service must be captured before the driver is considered
  applicable.

## On-device evidence

On 2026-12-08 the A35 captured an exact `TY` advertisement with:

- Service UUID `0000fd50-0000-1000-8000-00805f9b34fb`
- Manufacturer-specific data
- The same FD50 UUID in service data

Tuya's official Smart App SDK completed cloud activation in the device trace, but
also returned error 116; the cause of that error remains unconfirmed.
Jesselicious saves the SDK's returned credentials to app-private storage encrypted
with Android Keystore before reporting pairing success. Reconnection using saved
credentials and a matching stable weight reading have been verified on the physical
scale.

## Tuya commissioning configuration

The proprietary `security-algorithm-1.0.0-beta.aar` and SDK credentials are
app-specific and intentionally not committed. For local provisioning builds:

1. Put the AAR from the Tuya SDK download in `android/app/libs/`.
2. Add `tuya.appKey=...` and `tuya.appSecret=...` to the ignored
   `android/local.properties`.
3. Register the Android signing certificate SHA-256 and package name
   `com.jesselicious.app` in the Tuya App Workbench.

Builds without these values continue to compile but expose only the manual
credential import path.

The Tuya 7.11.0 cache AAR and device-core AAR declare the same namespace. The
Android build includes the cache AAR's bytecode without its duplicate manifest so
the SDK can load its device cache plugin. Recheck this workaround when updating
the Tuya SDK.

The SDK's scan capability flags select the BLE security mode; a nonempty
security key alone does not imply the newer mode. Existing credentials without
that mode are updated after a bound-device SDK scan, without resetting or
re-pairing the scale. Devices requiring a security upgrade are not yet supported
by the native session.

When the app is in the foreground and Bluetooth permission is available, it scans
for saved Tuya scales and connects without reopening the scale sheet. Automatic
logging accepts only plausible readings with a recent device timestamp. Matching
bodyweight entries within two minutes are not added again; another automatic
connection to the same scale is delayed for two minutes after a reading. Manual
weight entry pauses automatic scanning until the sheet is closed. Background or
closed-app logging is not supported.

Saved devices remain at the top of the manual scan list even while asleep. The
pairing action is hidden for a saved device; if the scale explicitly rejects the
saved pairing, the app offers pairing again without first deleting its old keys.

No real credentials, account session, raw account device list, or body data is stored
in this ledger.
