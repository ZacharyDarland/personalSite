%{
  title: "Self-Hosting RustDesk With Docker Compose: The Port, Relay, and Key Checklist",
  tags: ~w(devops sysadmin self-hosting),
  description: "A calm checklist for running RustDesk (hbbs and hbbr) behind a firewall without NAT drops, missing relay flags, or rotating public keys.",
  canonical_url: "https://zacharydarland.com/blog/self-hosting-rustdesk-docker-firewall-checklist",
  cross_post_target: "Company Blog"
}
---

Self-hosting your own RustDesk server (`hbbs` + `hbbr`) takes ten minutes until one missing UDP port or a rotated key file makes half your endpoints silently fall back—or fail to connect altogether. I wrote this checklist down so future-me does not have to re-debug firewall rules and container mounts on the next VPS rebuild.

## The Architecture in One Glance

RustDesk splits into two lightweight containers:

- **`hbbs`** (ID / Rendezvous server): handles client registration, hole-punching, and signaling.
- **`hbbr`** (Relay server): proxies traffic when direct peer-to-peer NAT traversal cannot punch through.

Both containers share a tiny mounted keypair (`id_ed25519` and `id_ed25519.pub`) inside `/root`. If that directory is not persisted across container recreates, every managed endpoint rejects the new server key.

## The Exact Firewall Port Table

Most broken self-hosted setups miss **`21116/udp`** or forget **`21117/tcp`** for the relay:

| Port | Protocol | Service | Why It Matters |
| :--- | :--- | :--- | :--- |
| `21115` | TCP | `hbbs` | NAT type test |
| `21116` | **TCP + UDP** | `hbbs` | ID registration & heartbeat (`UDP` is required for hole-punching) |
| `21117` | TCP | `hbbr` | Relay traffic when P2P fails |
| `21118` | TCP | `hbbs` | Web client support (optional) |
| `21119` | TCP | `hbbr` | Web client relay (optional) |

If you run `ufw` on Ubuntu/Debian:

```bash
sudo ufw allow 21115/tcp
sudo ufw allow 21116/tcp
sudo ufw allow 21116/udp
sudo ufw allow 21117/tcp
```

## A Clean `docker-compose.yml`

Always pin explicit host volume mounts for `/root` and pass `-k _` so clients cannot connect without matching your server's public key:

```yaml
services:
  hbbs:
    container_name: rustdesk-hbbs
    image: rustdesk/rustdesk-server:latest
    command: hbbs -r rustdesk.example.com:21117 -k _
    volumes:
      - /srv/rustdesk/hbbs:/root
    ports:
      - "21115:21115"
      - "21116:21116"
      - "21116:21116/udp"
      - "21118:21118"
    restart: unless-stopped

  hbbr:
    container_name: rustdesk-hbbr
    image: rustdesk/rustdesk-server:latest
    command: hbbr -k _
    volumes:
      - /srv/rustdesk/hbbr:/root
    ports:
      - "21117:21117"
      - "21119:21119"
    restart: unless-stopped
```

Notice two details that save headaches later:
1. `-r rustdesk.example.com:21117` tells `hbbs` which public hostname and relay port to advertise to connecting clients. Using a DNS name instead of a raw IP makes VPS migrations painless.
2. Mounting `/srv/rustdesk/hbbs:/root` (and `/srv/rustdesk/hbbr:/root`) guarantees `id_ed25519.pub` survives `docker compose pull && docker compose up -d`.

## Grabbing Your Public Key & Verifying Listeners

Once the containers start, read the public key directly from the persisted host directory:

```bash
cat /srv/rustdesk/hbbs/id_ed25519.pub
```

Verify that **both** TCP and UDP sockets are actually listening on the host and that neither container is crash-looping:

```bash
ss -tulnp | grep -E "21115|21116|21117"
docker logs --tail 30 rustdesk-hbbs
docker logs --tail 30 rustdesk-hbbr
```

## Gotchas to Watch Next Time

- **Cloudflare Proxy ("Orange Cloud"):** Turn the proxy **OFF** (DNS-only / gray cloud) for `rustdesk.example.com`. Cloudflare's standard HTTP proxy does not forward raw TCP/UDP traffic on ports `21115–21119`.
- **Cloud Provider Security Groups:** Opening `ufw` inside the VM does nothing if Hetzner, AWS, or DigitalOcean still blocks `21116/udp` at the hypervisor firewall.
- **Back up `/srv/rustdesk/hbbs/id_ed25519*`:** Store the keypair in your encrypted password vault so moving servers never forces you to re-configure dozens of endpoints.

*(Note: I stumbled through getting RustDesk wired up smoothly back when I ran it; these days I use MeshCentral for day-to-day device management, though this checklist still holds if you want a clean self-hosted RustDesk relay.)*

