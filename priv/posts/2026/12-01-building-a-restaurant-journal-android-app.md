%{
  title: "Building a Restaurant Journal App for Android",
  tags: ~w(projects android mobile react-native),
  description: "Architecture notes on Restaurant Journal, an offline-first React Native and Expo app for saving dish notes, menu photos, and nearby spots on your phone.",
  canonical_url: "https://zacharydarland.com/blog/building-a-restaurant-journal-android-app"
}
---

I'm building **Restaurant Journal**, a private mobile app for remembering what you actually liked (and what to skip) at restaurants you visit.

Public review apps are noisy, and snapping menu photos into a regular camera roll just guarantees you'll never find them six months later when you're back at the table. I wanted something fast, offline-first, and completely personal: open the app, see the spot you walked into, check your past dish notes and menu shots, and move on.

![Restaurant Journal home screen showing nearby spots and recent visits](/images/rj-home.webp)

## Stack and Local-First Storage

The app is built with **React Native, Expo SDK, Expo Router, and TypeScript**, using plain `StyleSheet.create` with semantic light and dark theme tokens (warm paper and terracotta by default).

All journal data lives directly on-device in synchronous **`expo-sqlite`** with `PRAGMA journal_mode = WAL` and `PRAGMA foreign_keys = ON`. There is no ORM layer, just clean repository modules under `src/db/` behind versioned transactional migrations covering five tables (`restaurants`, `visits`, `dish_notes`, `photos`, and `app_preferences`).

Even though v1 is strictly local-only, I designed the schema around five habits so an optional future Phoenix + Cloudflare R2 sync backend won't require painful migrations:

- **Client-generated RFC 9562 UUIDv7 keys** (`expo-crypto`) so records are time-sortable and safe for collision-free server upserts later.
- **Soft deletes (`deleted_at`)** and UTC ISO timestamps on every table for clean tombstone propagation.
- **`sync_status` (`pending | synced`)** tracked on every mutation from day one.
- **Relative photo filenames** (`<uuid>.webp`) resolved against `Paths.document/photos/` at runtime, because iOS rotates the app's absolute container path across updates.
- **Strict repository boundaries** so screen components never embed raw SQL.

## Two-Tier Photo Compression for Menus vs. Dishes

Menu photos have a very different requirement from food photos: if you compress a menu too aggressively, the small print turns into mush when you zoom in at a dimly lit table.

Every photo captured through `expo-image-picker` runs through `expo-image-manipulator` into WebP with two distinct tiers:

- **Menu photos:** resized to max `2400px` wide at `0.85` WebP quality so menu text stays sharp inside the pinch-to-zoom viewer (`react-native-reanimated` + `react-native-gesture-handler`, up to 5x zoom).
- **Dish and cover photos:** resized to max `1600px` wide at `0.72` quality to keep on-device storage lean.

Temporary picker and manipulator cache files are cleaned up immediately after copying the final WebP into `Paths.document/photos/`.

![Restaurant Journal log visit screen with ratings and dish verdicts](/images/rj-log-visit.webp)

Each visit records a date, 1–5 star rating, visit notes, and as many dishes as you want, each tagged with a simple three-state verdict: **Get Again**, **Okay**, or **Skip**. Next step is dialing in reliable nearby restaurant detection so you rarely have to type an address by hand.
