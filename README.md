# Health Face

Health Face is a Garmin watch face for the epix Pro (Gen 2) 47mm that puts daily health metrics, weather, battery, and your next calendar event on one screen.

<p>
  <img src="docs/awake.png" width="220" alt="Health Face awake screen showing sample data: date, time, corner gauges for steps, Body Battery, stress, and watch battery, a four-hour heart rate chart with current and resting heart rate, weather, overnight Body Battery gain, Pulse Ox, and next calendar event">
  <img src="docs/wrist-down.png" width="220" alt="Health Face wrist-down screen showing sample data: dimmed date, thinner time, Body Battery, and watch battery">
</p>

Both images show sample data. The awake screen is on the left, and the dimmed wrist-down screen is on the right.

## What the face shows

The date and time fill the top half. Four bars around the edge are split into five blocks each, with the matching number beside them:

- Top left: steps, filling toward your step goal
- Top right: Body Battery
- Bottom left: stress
- Bottom right: watch battery

Below the time, you get:

- A graph of the last four hours of heart rate, with your current and average resting rates
- The weather and temperature
- Body Battery gained overnight, next to the moon
- Your latest Pulse Ox reading, next to O₂
- Your next calendar event, when you have one

Temperature and 12-hour or 24-hour time follow your watch settings.

The moon number is not Garmin's sleep score. Garmin shares sleep score with watch faces starting in Connect IQ 6.0.2, while the epix Pro (Gen 2) runs Connect IQ 5.2. Instead, the watch face reads your Body Battery history from two hours before your Garmin profile's scheduled bedtime to two hours after your scheduled wake time, and shows the largest rise from a low to a later high in that window. It shows `--` when your sleep schedule is unset or fewer than two readings exist.

When your wrist is down, the screen dims to grey and shows only the date, a thinner clock, Body Battery, and watch battery. The layout shifts slightly every minute to prevent screen burn-in.

## Supported watch

Health Face supports the Garmin epix Pro (Gen 2) 47mm (`epix2pro47mm`, Connect IQ 5.0.0 or newer). Every element uses fixed pixel coordinates for its 416 x 416 round screen, so supporting another model requires layout work in `source/HealthFaceView.mc` and `source/Pen.mc`, not only a change in `manifest.xml`.

## Build

`build.sh` runs on macOS. Before your first build, install:

- [Garmin's Connect IQ SDK Manager](https://developer.garmin.com/connect-iq/sdk/), then download the newest Connect IQ SDK (and set it as active) along with the "epix Pro (Gen 2) 47mm" device files.
- Java 17. `build.sh` uses `JAVA_HOME` when set, and otherwise runs `mise where java@temurin-17`.

`build.sh` reads the active SDK path from `~/Library/Application Support/Garmin/ConnectIQ/current-sdk.cfg`, which the SDK Manager maintains.

```bash
./build.sh watch  # build bin/HealthFace.prg for USB install (default)
./build.sh sim    # build bin/HealthFace-sim.prg and open it in the simulator
./build.sh test   # build bin/HealthFace-test.prg and run unit tests in the simulator
./build.sh store  # export bin/HealthFace.iq for the Connect IQ Store
```

## Install

To install by USB, run `./build.sh watch`, connect your watch to your Mac, and copy `bin/HealthFace.prg` into `GARMIN/Apps` on the watch.

To install without a cable, upload the watch face to your own Garmin developer account as a private beta app:

1. Replace the `id` in `manifest.xml` with your own 32-character lowercase hexadecimal UUID without hyphens (for example, from `uuidgen | tr 'A-F' 'a-f' | tr -d '-'`), so your app doesn't share an ID with this one.
2. Run `./build.sh store` to create `bin/HealthFace.iq`.
3. Upload `bin/HealthFace.iq` as a beta app on the [Connect IQ Developer Dashboard](https://apps-developer.garmin.com/en-US/developer/dashboard) (see Garmin's [Beta Apps guide](https://developer.garmin.com/connect-iq/articles/core-topics/Beta_Apps.html)).
4. Open the app's page on your phone while signed in to the same Garmin account, then install it through the Connect IQ app.

## Signing key

`build.sh` signs the app with `~/.connectiq/developer_key.der`, outside this repository, and creates that key if you don't have one yet. **Never commit or share that file.** Keep a private backup of it, because Garmin accepts updates to an app only when they are signed with the same key. On a new computer, restore the key before you build.

## Fonts and icons

The watch displays text and icons from pre-rendered bitmap sheets in `resources/fonts/`. `tools/make_fonts.py` builds those sheets from the Saira Semi Condensed font files in `tools/fonts/` and the SVG icons defined in the script. Running the script also regenerates `source/Glyph.mc` and `resources/drawables/launcher_icon.png`.

After editing `tools/make_fonts.py`, install the Python dependencies and rebuild the assets:

```bash
python3 -m pip install -r tools/requirements.txt
python3 tools/make_fonts.py
```

## Privacy

Health Face reads your health, weather, and calendar data locally on the watch and sends nothing anywhere. `manifest.xml` requests only the `ComplicationSubscriber`, `SensorHistory`, and `UserProfile` permissions, with no network permission and no network code.

## License

The code is licensed under the MIT License ([LICENSE](LICENSE)). The Saira typeface and the font images generated from it are licensed under the SIL Open Font License 1.1 ([tools/fonts/OFL.txt](tools/fonts/OFL.txt)).

This project is not affiliated with or endorsed by Garmin.
