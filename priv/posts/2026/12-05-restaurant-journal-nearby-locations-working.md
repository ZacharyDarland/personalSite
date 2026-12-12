%{
  title: "Restaurant Journal Update: Nearby Locations Are Finally Importing",
  tags: ~w(projects android mobile typescript),
  description: "How nearby restaurant discovery, Google Places API field masks, duplicate protection, and async race guards work in Restaurant Journal.",
  canonical_url: "https://zacharydarland.com/blog/restaurant-journal-nearby-locations-working"
}
---

Nearby restaurant discovery and importing is finally behaving reliably in [Restaurant Journal](/projects/restaurant-journal). Walking into a spot and having the app surface the right place automatically (without typing names or addresses at the table) is what turns a notes app into something you actually reach for during dinner.

## Two Discovery Radii and Controlled Places Billing

Location lookups use `expo-location` (`Accuracy.Balanced`) paired with the **Google Places API (New) v1** (`places:searchNearby` and `places:searchText`), split into two flows:

- **Home tab (`1.5 km` radius):** Runs on initial focus and pull-to-refresh, ranking up to 10 restaurants, cafes, bakeries, and bars by `DISTANCE` and formatting Haversine distances in feet (under 0.1 mi) or miles.
- **Log Visit tab (`250 m` radius):** When opening the logger without a pre-selected restaurant, a tighter radius check opens a quick *"Are you at [Restaurant]?"* prompt with one-tap confirmation, an expandable fallback list, or manual entry.

Every Google Places request sends an explicit `X-Goog-FieldMask` header so Google only returns (and bills for) the exact fields needed: place ID, display name, formatted address, primary type, coordinates, and photo name.

## Deduplicating Without Wrecking Offline Logging

Nothing ruins a personal journal faster than ending up with three separate entries for the same taco spot. Deduplication happens at both tap time and write time using an indexed `google_place_id` column in SQLite:

1. On the Home feed, nearby results are checked against `findRestaurantByGooglePlaceId` so spots already in your journal render an **"In Journal"** badge and open straight into their detail page instead of starting a duplicate entry.
2. On save, `upsertRestaurant` matches on either `id` or `google_place_id` before inserting.
3. If you're offline (or deny location/API lookup fails), the app degrades cleanly rather than blocking your log: it stores `raw_latitude`, `raw_longitude`, and `needs_place_match = 1` on the visit row, tagged as **"Saved with location"** until you want to attach it later.

## Three Mobile Edge Cases That Needed Real Guards

Getting the happy path to work took an afternoon; making it solid when jumping between tabs took a few explicit guards:

- **Stale async responses:** GPS fixes and network calls finish unpredictably. A monotonically increasing `detectRequestIdRef` increments on tab blur, focus cleanup, and manual selection so late responses are discarded before touching state:

```typescript
const requestId = ++detectRequestIdRef.current;
const result = await detectNearbyRestaurants(250);
if (requestId !== detectRequestIdRef.current) return;
```

- **One-shot route param consumption:** Tapping a new nearby place on Home passes its place fields to the Log Visit tab through Expo Router params. Consuming that param key once, suppressing auto-detect for that visit, and clearing the route params via `router.setParams` prevents returning to the Log tab later from re-importing an old restaurant.
- **Authenticated cover photo caching:** Google Places v1 photo URLs require the `X-Goog-Api-Key` header, which breaks naive redirect downloads on mobile. Resolving the media endpoint with `skipHttpRedirect=true` first returns a direct download URI that gets saved to `Paths.cache`, re-encoded to a local `cover-<uuid>.webp`, and cleaned up right after.

With nearby importing locked down, the remaining work before store submission is final layout polish and clearing the Google Play and Apple App Store verification steps.
