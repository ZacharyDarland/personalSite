%{
  title: "Coming Soon: Installing Omarchy on a T2 MacBook",
  tags: ~w(linux arch omarchy macbook),
  description: "A quick preview of an upcoming deep dive on installing and configuring Omarchy Linux on an Intel T2 MacBook.",
  canonical_url: "https://zacharydarland.com/blog/omarchy-on-a-t2-macbook"
}
---

I just finished getting **Omarchy** installed and running on an Intel T2 MacBook, and I'm working on a full deep-dive post covering the whole process.

Intel MacBooks from the T2 era still have great displays and hardware, so they're a nice match for a lightweight Arch and Hyprland setup. Because Apple's T2 security chip sits in front of the storage, keyboard, trackpad, audio, and wireless hardware, it takes a bit more legwork than a normal laptop install.

In the upcoming writeup, I'll go through my full notes on:

- Prepping Startup Security in macOS Recovery and what external gear you need for the install
- Pulling in the `t2linux` kernel and hardware packages on top of Omarchy
- Getting the built-in keyboard, trackpad, fans, audio, and Touch Bar working reliably
- Extracting the Broadcom Wi-Fi and Bluetooth firmware
- The small post-install tweaks that make Hyprland feel right on a Retina MacBook

I'm still organizing my notes so I don't leave out the small gotchas I hit along the way. The full guide will be up soon.
