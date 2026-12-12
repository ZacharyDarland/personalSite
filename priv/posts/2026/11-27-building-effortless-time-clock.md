%{
  title: "Building Effortless Time Clock: Simple Time Tracking and Onboarding",
  tags: ~w(projects product saas elixir phoenix),
  description: "Architecture notes on effortlesstimeclock.com, a flat-rate Phoenix LiveView tool for employee time tracking, timesheets, and onboarding paperwork.",
  canonical_url: "https://zacharydarland.com/blog/building-effortless-time-clock"
}
---

I'm building [Effortless Time Clock](https://effortlesstimeclock.com), a small-business time tracking and onboarding app priced at a flat **$25 per month per organization** with unlimited employees.

A lot of small teams end up bouncing between spreadsheets, paper packets, and bloated HR platforms that charge per seat and take days to configure. I've seen too many organizations either avoid software completely or pay for an entire suite that goes unused. The goal here is straightforward: punch tracking, payroll-ready timesheets, and new-hire paperwork in one fast workspace without per-employee upsells.

![Effortless Time Clock landing page and weekly hours overview](/images/etc-home.webp)

## Why Phoenix LiveView + PostgreSQL

Like this site, Effortless Time Clock runs on **Elixir, Phoenix LiveView 1.2, PostgreSQL 17, and Tailwind CSS v4** with no Node.js or npm toolchain in the build. That keeps deployments simple (one Docker image built from `debian:bookworm-slim`) while giving the manager dashboard real-time updates out of the box.

When someone clocks in on a shop-floor tablet, the kiosk broadcasts over Phoenix PubSub and the manager's "Who's Working Right Now" board updates immediately without polling.

![Effortless Time Clock interactive shop floor kiosk and live manager dashboard](/images/etc-demo.webp)

## What's Working So Far

- **Shop-floor kiosk (`/o/:slug/clock`):** Dedicated per-organization kiosk URL supporting multi-location selection, break tracking, shift notes, and optional or required Bcrypt-hashed employee PINs (plus forced PIN changes on first punch and per-IP/per-code rate limiting).
- **Bulk roster imports without external binaries:** Managers can upload either CSV (RFC-4180) or XLSX spreadsheets to populate a roster. The parser is written in pure Elixir using Erlang's `:zip` module rather than calling out to external tools or `:xmerl`.
- **Timesheets, locking, and payroll export:** Open-shift warnings, approaching-overtime flags, audited manual edits (with required edit reasons), pay-period locking, and summary/detail CSV exports with spreadsheet formula-injection escaping.
- **Passkeys alongside passwords:** Account login supports WebAuthn passkeys via a small in-repo CBOR/WebAuthn implementation rather than pulling in heavy auth frameworks.
- **Interactive sandbox (`/demo`):** Anyone can punch sample employees in and out on the live demo kiosk and watch timesheets and overtime math update without creating an account.

Next up is finishing the end-to-end onboarding document pipeline so managers can upload existing PDFs and have new hires fill and sign them straight in the browser.
