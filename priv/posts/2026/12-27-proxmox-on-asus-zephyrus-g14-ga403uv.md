%{
  title: "Coming Soon: Running Proxmox on an ASUS Zephyrus G14 (GA403UV)",
  tags: ~w(linux proxmox self-hosting homelab),
  description: "A quick preview of my upcoming deep dive on turning a 2024 ASUS Zephyrus G14 (GA403UV) into a quiet, reliable Proxmox server.",
  canonical_url: "https://zacharydarland.com/blog/proxmox-on-asus-zephyrus-g14-ga403uv"
}
---

I recently turned my ASUS Zephyrus G14 (`GA403UV`) into a Proxmox VE host, and I'm pulling all of my notes together for a full deep-dive post.

A gaming laptop actually makes a pretty interesting homelab node once you tame it. You get an 8-core Ryzen 9 8945HS, an RTX 4060, fast NVMe storage, and a built-in battery that doubles as a short UPS. Getting it to behave like a quiet 24/7 server takes a few extra steps compared to a standard desktop or mini PC, though.

In the full writeup, I'll walk through the exact setup and optimization steps I used, including:

- Wired USB-C networking and base Proxmox configuration
- Keeping the host awake with the lid closed
- Blanking the OLED display so a static console prompt doesn't burn it in
- Setting a persistent battery charge limit so staying plugged in doesn't wreck the pack
- Idle power, fan, and GPU tuning to keep thermals under control

I have a stack of notes from getting this dialed in and want to clean them up into a proper step-by-step guide. Check back soon for the full post.
