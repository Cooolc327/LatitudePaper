# LatitudePaper

LatitudePaper is a local macOS prototype that builds a desktop wallpaper from NASA GIBS near real-time satellite imagery along one latitude.

The current scaffold has three pieces:

- `LatitudePaperCore`: longitude sampling, NASA GIBS WMS requests, image composition, and wallpaper setting.
- `LatitudePaperCLI`: a command-line prototype for generating and optionally applying a wallpaper.
- `LatitudePaperMenuBar`: a SwiftUI menu bar skeleton for the later plugin-style app.

## Requirements

- macOS 14 or newer for the menu bar skeleton.
- Swift 5.9+.
- Network access to `gibs.earthdata.nasa.gov`.

## Build

```bash
swift build
```

## Generate A Wallpaper

```bash
swift run LatitudePaperCLI --latitude 31.23 --tiles 8
```

The output is written to:

```text
~/Library/Application Support/LatitudePaper/wallpaper.jpg
```

To apply it as the current desktop wallpaper:

```bash
swift run LatitudePaperCLI --latitude 31.23 --tiles 8 --set
```

To keep refreshing automatically and applying the wallpaper:

```bash
swift run LatitudePaperCLI --latitude 31.23 --tiles 8 --watch --refresh-minutes 5
```

Useful options:

```text
--latitude 31.23
--tiles 8
--date 2026-05-30
--fallback-days 3
--layout grid
--layout horizontal
--output /tmp/latitude-paper.jpg
--watch
--refresh-minutes 5
--set
```

## Data Source

The default layer is:

```text
VIIRS_SNPP_CorrectedReflectance_TrueColor
```

NASA GIBS near real-time imagery is not a live camera feed. Treat it as near real-time satellite imagery, and expect some regions or dates to be unavailable depending on satellite coverage, cloud cover, and processing latency.
