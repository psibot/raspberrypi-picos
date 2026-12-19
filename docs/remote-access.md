# Remote access with ngrok

Reach the AtomDucky web UI from anywhere by tunnelling it through
[ngrok](https://ngrok.com). Two things to understand first.

!!! warning "ngrok runs on a companion computer, not the Pico"
    CircuitPython can't run the ngrok agent, so a machine **on the same network** as the
    Pico runs ngrok and forwards its public HTTPS URL to the Pico's `IP:4774`. That machine
    must stay on and running the tunnel for the URL to work.

!!! danger "This exposes a keystroke-injection panel to the internet"
    Anyone with the URL could drive the ducky. The script **requires basic-auth** and
    refuses to run without it; ngrok also wraps the Pico's plain HTTP in HTTPS. Tunnel only
    when you need to, and stop it (Ctrl-C) when done.

## Setup

1. Install the ngrok agent and make a free account. On Debian / Ubuntu / Kali:

    ```bash
    curl -sSL https://ngrok-agent.s3.amazonaws.com/ngrok.asc | sudo tee /etc/apt/trusted.gpg.d/ngrok.asc >/dev/null
    echo "deb https://ngrok-agent.s3.amazonaws.com buster main" | sudo tee /etc/apt/sources.list.d/ngrok.list
    sudo apt update && sudo apt install ngrok
    ```

    Get your authtoken from <https://dashboard.ngrok.com/get-started/your-authtoken>.

2. Create your settings file (gitignored) and fill it in:

    ```bash
    cp scripts/ngrok.env.example scripts/ngrok.env
    # set NGROK_AUTHTOKEN, TUNNEL_USER and a strong TUNNEL_PASS (8+ chars)
    ```

3. Run the tunnel, pointing at the Pico's LAN IP:

    ```bash
    ./scripts/atomducky-tunnel.sh 10.56.2.80
    ```

The script reads the URL from ngrok's local API and **pushes it to the board**, so the
status bar shows a clickable `Tunnel …` link (updates within ~20 s, or on refresh).
Ctrl-C clears it and closes the tunnel.

## Notes

- A free URL changes each run. For a stable address use a reserved domain (paid plan) and
  set `NGROK_DOMAIN` in `ngrok.env`.
- To keep it always-on, run the script on a machine that stays up (a spare Pi, a home
  server) — e.g. a `systemd` service or inside `tmux`.
- `scripts/ngrok.env` holds your token and tunnel password; it is gitignored — never commit it.
- If your ngrok version rejects `--basic-auth`, newer builds use a traffic policy instead
  — set `NGROK_EXTRA_ARGS`.
