%{
  title: "Corgi Time: An Interactive Dog Park Theme for the Site",
  tags: ~w(site design javascript),
  description: "Try out the Corgi Time theme in the header, featuring Princess, Willow, and Pepita roaming the page, playing keep-away, chasing a sneaky rabbit, and running for treats.",
  canonical_url: "https://zacharydarland.com/blog/introducing-corgi-time-theme"
}
---

If you open the **Theme** menu in the top-right header, you'll find a new option: **Corgi Time**. Picking it turns the background of the site into a warm paw-print yard with three dogs roaming around, modeled after my own pack.

## Meet the Pack

- **Princess** (red sable corgi): Full of energy, prone to zoomies, and always ready to jump off the dog bed for a toy or a rabbit sighting.
- **Willow** (white-head red sable corgi): Dainty, dramatic splooter who stays cozy on the bed unless a rabbit dashes across the yard.
- **Pepita** (white chihuahua): Tiny, fierce, and once she claims the dog bed she refuses to move for anything.

## What They Get Up To

- **Click-anywhere treats:** Click any open spot in the background to toss a treat and watch them race over for it.
- **Games & toys:** They play tag, chase your cursor, pop up speech bubbles, and play keep-away with a bouncing tennis ball and a gliding frisbee.
- **The uncatchable rabbit:** Every so often a sneaky rabbit darts across the yard and sets off a full pack chase, staying just fast enough to escape.
- **Yard routine:** There's a cozy dog bed with per-dog nap rules, a shared water dish with turn-taking, and three-bowl mealtime feasts (steak, chicken, fish, or ham).

## How It's Built

The whole thing runs client-side using SVG artwork, CSS, and a lightweight `requestAnimationFrame` simulation (`corgi_park.js`). Both the SVG scene and the JS module are loaded on demand only when **Corgi Time** is selected, so the rest of the site pays zero HTML or JavaScript overhead.

Open the **Theme** picker in the header, switch to **Corgi Time**, and click anywhere in the background to toss them a treat.


## Closing thoughts

I thought it would be really nice to immortalize our dogs in the website. I added a bunch of their preferences to make it feel like them.
They're nice to sit and watch. I hope you all enjoy them as well.
