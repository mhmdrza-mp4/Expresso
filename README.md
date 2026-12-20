# Expresso

A CLI scanner for ExpressVPN that remembers reliable servers, follows your country priorities, and sidelines dead ones.

![Expresso demo](docs/demo.gif)

---

## Requirements

- Windows 10/11 or Linux
- Python 3.9+
- ExpressVPN CLI (`expressvpnctl` or legacy `expressvpn`, auto-detected)
- `rich`

```bash
pip install rich
```

On Linux, install `rich` inside an activated virtual environment. For desktop notifications and sound, optionally install `python3-tk`, `libnotify-bin`, and `pulseaudio-utils`.

---

## Usage

```bash
python launch.py                    # one-click toggle
python expresso.py                  # scan and connect
python expresso.py --demo           # preview the UI without connecting
python expresso.py --reset-history  # clear learned server history
```

Use `python3` on Linux. `launch.py` is built for shortcuts: it starts ExpressVPN if needed and closes the window shortly after connecting.

- **Interrupt (`Ctrl+C`):** Mid-scan, stops and disconnects any half-open tunnel. After connecting, closes the window while leaving the VPN active.

---

## Menu shortcut

Run the installer from the project folder to add a menu shortcut (re-run if you move the folder).


```powershell
# Windows (add -Desktop for a desktop shortcut)
powershell -ExecutionPolicy Bypass -File .\install-windows.ps1
```

```bash
# Linux
bash install-linux.sh
```

---

## How it works

![How Expresso works](docs/diagram.svg)

- **Fast Path:** Occasionally retries the last working server before fetching the full list—only if it belongs to the highest-priority country with a proven server.
- **Priority & Ranking:** Splits servers into *proven*, *unproven*, and *resting* tiers. Each tier scans country by country in `COUNTRY_PRIORITY` order (unlisted countries last), with a weighted shuffle per country so reliable servers go first without locking onto one.
- **Decaying History:** Stores attempts in SQLite with exponential decay and a Bayesian prior, favoring recent performance while preventing small sample sizes from skewing scores.
- **Exponential Cooldown:** Repeatedly failing servers are temporarily benched (*resting*) with doubling cooldowns and moved to the back of the queue.
- **Early Fail Detection:** Polls connection state during the handshake and aborts early if it drops back to `disconnected`, skipping full timeouts.
- **Fast Startup:** Uses lazy imports and a background worker thread so the terminal UI launches immediately.

---

## Settings

Edit constants in `config.py`:

| Constant | Default | Description |
| :--- | :--- | :--- |
| `COUNTRY_PRIORITY` | *See `config.py`* | Preferred country order within each tier |
| `MANUAL_LOCATIONS` | `[]` | Custom list of locations to test instead of all regions |
| `FAST_PATH_CHANCE` | `0.5` | Probability of retrying the last working server first |
| `PICK_SHARPNESS` | `5.0` | How strongly scores bias the shuffle (`0` = uniform random) |
| `CONNECT_WAIT` | `8.5` | Max seconds to wait for the `connected` handshake |
| `BENCH_AFTER` | `2` | Consecutive failures before a server is rested |
| `BENCH_BASE_MIN` | `10` | Initial cooldown in minutes (doubles on each extra failure) |
| `ROUND_PAUSE` | `30` | Seconds to wait between rounds if every server fails |
| `CLOSE_AFTER` | `5` | Seconds to keep the window open after connecting |
| `READY_TIMEOUT` | `60` | Max seconds to wait for the ExpressVPN service to start |

---

## Linux notes

- The notification card uses a dark rectangular backdrop on X11 because Tk lacks per-pixel transparency.  

- Taskbar flash uses the terminal bell; set `NOTIFY_FLASH = False` in `config.py` if it beeps instead of blinking. 

- On Wayland, the card runs through XWayland, so its position may vary slightly.  

- If ExpressVPN fails to auto-start, adjust `LINUX_SERVICES` or `LINUX_APP_NAMES` in `launch.py`.
