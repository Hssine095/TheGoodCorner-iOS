# Reflection

## AI tools I used

I used Claude Code as a coding agent on my Mac for most of the implementation. I worked branch by branch: before each branch I agreed on the plan, then reviewed the diff, ran the app on the simulator and read the tests before committing and merging. Commit grouping, PR texts and the final calls on behaviour were mine.

## One AI suggestion I rejected

The first version of the list replaced everything with a full error screen when a pull to refresh failed. Technically it was "an error state", but it threw away a list the user was already reading because of a temporary network problem. I asked for the opposite: keep the loaded list and show a small banner with Retry on top. The full error screen now only appears when nothing has been loaded yet.

A smaller one: on the detail screen the agent used the `small` image, which shows the whole photo but looks soft when enlarged. I switched to `thumb`, shown fitted instead of filled, so the photo is both sharp and complete.

## Decisions I own

- **Full feed, filter on device.** The API has no category parameter. With pagination, a category filter would only filter the pages already loaded and give wrong results. 300 listings is small, so I load the feed once and filter locally. That is also why I picked search as the one bonus and not pagination: search goes through the server's `query` and works together with the category filter.
- **Keep the API order.** The server already sorts urgent first, then newest. I don't re-sort anything, filtering keeps that order.
- **One placeholder for images.** Missing images (null URLs) and images that fail to load show the same placeholder. For the user it's the same situation.
- **Simple architecture.** SwiftUI, MVVM, async/await `URLSession`, a repository protocol injected into the view models so tests run with fakes and no server. No external libraries, as asked.
- **Search.** Debounced, and results from an older query are ignored if a newer one was typed, so you never see stale results. Clearing the field brings back the full list.
- **Strings in one String Catalog**, not scattered in views.
- **Tests:** 12, all deterministic and offline: request building, decoding (null images), mapping, filtering, view model states including a failed reload, and the stale search guard. The search test fails if the guard is removed.
- **iPhone only**, iOS 16 deployment target, as the brief says.

## Ambiguities and how I handled them

- **`images_url`:** the swagger says the whole object can be null, not only `small` and `thumb`. All three are optional.
- **`siret`:** present in the seed data but not in the contract, and the server never actually returns it. I decode it as optional and show "Professional seller" with the SIRET on the detail when it exists. I could only check that view with a fake value.
- **Currency:** not specified. I assumed euros with French formatting (leboncoin, French data).
- **"All information returned by the API" on detail:** I show every field, including the date (French format) and the listing number.
- **`+` in search:** the server reads a literal `+` as a space, so the app encodes it as `%2B`.
