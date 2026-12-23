# MinimalistFace — Garmin Connect IQ Watch Face

A clean, dark high-contrast minimalist watch face tailored for Garmin memory-in-pixel (MIP) displays.

## What it shows
- **Ultra-Large Time (HH:MM):** Rendered using a prominent 75pt Archivo custom typography layer.
- **Date String:** Highly scannable layout featuring localized Day of Week, Day, and Month.
- **Battery Status:** Numerical battery life indicator paired with a clean, low-profile linear progress bar.
- **Ambient Sleep Mode:** A complete screen black-out optimization when entering low-power mode (wrist down), maximizing battery endurance.

## Setup

### Requirements
- [Garmin Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/) v4.0+ (System 4)
- VS Code + [Monkey C extension](https://marketplace.visualstudio.com/items?itemName=garmin.monkey-c)

### Fonts & Resources
This project relies on a custom typography bundle. Ensure you have the asset file configured in your project resource path:

- `resources/fonts/Archivo_75pt.fnt` (and its companion `.png` texture glyph sheet) - Original font
- `resources/fonts/MINIMALHARD.fnt` (and its companion `.png` texture glyph sheet) - New minimalist font
- Reference IDs mapped inside `resources.xml` under respective `<font id="...">` entries

**Layout updates:**
- `resources/layouts/layout.xml` can use either font for HoursAndMinutes, Date, and Battery labels

### Build & Run
```bash
# Simulate on Forerunner 55
connectiq
monkeyc -f monkey.jungle -o bin/MinimalistFace.prg -d fr55 -y developer_key.der
monkeydoapp -d fr55 -f bin/MinimalistFace.prg