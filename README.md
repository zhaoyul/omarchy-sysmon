# kevin.sysmon

An [Omarchy](https://omarchy.org/) shell bar widget showing live system stats:

- `󰻠` CPU usage % (two `/proc/stat` samples 0.4s apart)
- `󰈐` fan RPM (highest `/sys/class/hwmon/hwmon*/fan*_input`; `--` when unavailable)
- `󰋊` disk used % on `/` (`df -Pk /`)
- `󰍛` memory used % (`1 − MemAvailable/MemTotal` from `/proc/meminfo`)

All three percentages use the same "used" convention: higher means
busier/fuller. Hover a button for the full tooltip (absolute free space, used
percentage, memory total). Click to refresh immediately. Data refreshes every
5 seconds.

## Install

```sh
omarchy plugin add https://github.com/zhaoyul/omarchy-sysmon.git --enable
```

Place it on the bar wherever you like, for example:

```sh
omarchy bar put kevin.sysmon --section right --after omarchy.monitor
```

## Update

```sh
omarchy plugin update kevin.sysmon
```

Validate the plugin manifest with:

```sh
omarchy plugin validate ~/.config/omarchy/plugins/kevin.sysmon
```

## Files

- `manifest.json` — plugin declaration (`bar-widget`, id `kevin.sysmon`)
- `BarWidget.qml` — UI, timer, process output parsing, tooltips
- `stats.sh` — shell probe; prints 8 lines consumed by `BarWidget.qml`
- `i18n/en.json`, `i18n/zh-CN.json` — tooltip strings

## Change the refresh interval

Edit `interval: 5000` in `BarWidget.qml` (milliseconds). Saved plugin files
hot-reload automatically.

## Requirements

- Omarchy shell (Quickshell) with `qs.Commons` / `qs.Ui` modules
- Linux with `/proc/stat`, `/proc/meminfo`, `/sys/class/hwmon`, `df`, `awk`, `bash`
