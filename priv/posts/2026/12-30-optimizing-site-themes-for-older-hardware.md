%{
  title: "Speeding Up the Site's Animated Themes on Older Hardware",
  tags: ~w(site performance css),
  description: "What made the animated themes stutter on a lower-spec PC, and how I fixed them without stripping out the scenes.",
  canonical_url: "https://zacharydarland.com/blog/optimizing-site-themes-for-older-hardware"
}
---

The site has 16 themes, and 11 of them run animated CSS and SVG scenes in the background. They looked fine on my main machine, so I didn't think much about them until I opened the site on a lower-spec PC. A handful of them were noticeably stuttery.

I went through each animated theme to see what was actually slowing the browser down and cleaned it up without changing how they look.

## The Biggest Bottleneck Was on the Cards

Before changing any of the scenes, one shared rule in `themes.css` was hurting every animated theme at once. All of the content cards had `backdrop-filter: blur(10px)` (or `12px`) sitting directly over the animated background.

Anytime something moved behind a card, the browser had to re-read and re-blur the pixels behind it every frame. The cards were already 80% to 90% opaque, so removing `backdrop-filter` and nudging the card background opacity up a few percent made a big difference on integrated graphics and barely changed how the cards look. I also added `contain: strict` and `isolation: isolate` on the background scene container so background repaints stay separate from the rest of the page.

## Moving Animations Off the Main Thread

The worst CPU offender was **Outrun Synthwave**. The scrolling horizon lines were animating `top: 0%` to `top: 100%`, which forces layout and paint on the main thread every frame. Putting `contain: strict` and `container-type: size` on the grid wrapper let me switch the animation to `transform: translate3d(0, 100cqh, 0)` so it runs on the GPU compositor instead:

```css
@keyframes outrun-horizon-line {
  0% { transform: translate3d(0, 0, 0); opacity: 0; }
  12% { opacity: 0.85; }
  92% { opacity: 0.9; }
  100% { transform: translate3d(0, 100cqh, 0); opacity: 0; }
}
```

While I was in the keyframes, I also switched the drifting particles and movement in **Aquarium**, **Volcano**, **Forest**, **Orbital Space**, and **Red-Rock Dusk** over to `translate3d`, and changed **CRT Amber**'s blinking cursor from `visibility: hidden` to `opacity: 0`.

## Dropping Live Blur Filters and Shadows

Live CSS `filter: blur(...)`, `drop-shadow(...)`, `box-shadow`, and `mix-blend-mode: screen` get expensive fast when they're attached to large moving elements.

- **Aurora Borealis** was the heaviest theme on the site. It had five oversized layers with CSS blur filters and `mix-blend-mode: screen` moving at the same time. I rebuilt the three curtains out of overlapping SVG ellipses with soft radial gradients, switched back to normal blending, and merged the two ray layers into one.
- **Heavy Metal** had `filter: blur(18px)` on two pulsing pyro glows and `clip-path` + `blur(2px)` on two tall rotating searchlights. Soft radial gradients handled the pyro glows on their own, and simple layered SVG cones replaced the clipped searchlights.
- **Forest**, **Volcano**, **Orbital Space**, **Red-Rock Dusk**, and **CRT Amber** all had `box-shadow` or `filter: blur()` on either moving particles or large background layers (like the 160vw Earth horizon and the CRT vignette). Swapping those for radial gradients gives the same soft glow for much less GPU work.
- **Aquarium** and **Corgi Time** had `drop-shadow` filters on moving SVGs. Removing them and drawing simple ground-shadow ellipses inside the SVGs (for the dogs and rabbit) cut out per-frame filter rasterization.

## Separating Animated Pieces from Static SVGs

In **Monsoon Night**, **Heavy Metal**, **Volcano**, and **Aquarium**, small animated pieces like flickering windows, swaying lanterns, glowing craters, and kelp were nested inside huge static SVG backdrops. When one `<g>` inside a detailed 1440px pagoda skyline animates, the browser has to repaint the whole SVG.

Pulling those animated groups into their own tiny overlay SVGs lets the static buildings, mountains, and reefs stay cached. In **Monsoon Night**, I also folded the 10 separate falling rain-streak elements into the second rain tile SVG, dropping from 12 animated rain layers down to 2. In **Aquarium**, the shark, octopus, and crab now flip to `visibility: hidden` during the off-screen half of their loops so their tail and claw animations stop painting while nobody can see them.

## Cleaning Up the Corgi Time Loop

The [Corgi Time](/blog/introducing-corgi-time-theme) theme runs a `requestAnimationFrame` loop in `corgi_park.js` for Princess, Willow, and Pepita. A few small changes cut down how much work it does per frame:

- Cache `window.innerWidth` and `window.innerHeight` on `resize` instead of reading them several times every frame.
- Stop rewriting `style.transform` and `classList` every frame for static props (the dog bed, water dish, and food bowls) or dogs that are sleeping or paused.
- Pause the animation loop when the browser tab is hidden, stop tail wags while a dog is resting, and check `prefers-reduced-motion: reduce` so the dogs stay still if reduced motion is on.

If you want to compare, open the **Theme** menu in the header and try **Aurora Borealis**, **Outrun Synthwave**, **Monsoon Night**, or **Corgi Time**. Everything should look the same as before, just much smoother on older machines.
