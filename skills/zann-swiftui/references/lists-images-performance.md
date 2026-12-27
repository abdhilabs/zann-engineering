# Lists, images, and performance

## Lists and scrolling

- Use `List` for standard rows, swipe actions, sections, and editing affordances. Use
  `LazyVStack`/`LazyHStack` inside `ScrollView` for custom layouts and `LazyVGrid` for grids.
- Row bodies must stay cheap. Precompute titles, dates, currency, and image URLs in row models or
  the feature model; avoid creating `DateFormatter`/`NumberFormatter` in a row body.
- Stable IDs allow diffing and state preservation; never use array offsets as identity for
  reorderable/filtered collections.
- Start row work with `.task`/`.task(id:)`; it cancels when the row leaves the hierarchy (lazy
  containers may keep offscreen rows alive briefly). Do not start network requests in row `init` or
  `body`; if prefetching, cancel when rows leave the viewport.
- Avoid `.id(UUID())`/random ids in bodies; regenerating ids causes full re-creation each update.

## Images and media

- Downsample during decode to display size: decode media off the main actor using a thumbnail
  pipeline (`CGImageSourceCreateThumbnailAtIndex` or equivalent) rather than decoding full
  resolution then resizing. Avoid decoding large images in row bodies or views during scrolling.
- `AsyncImage` is fine for simple remote images without caching guarantees; use a shared image
  loader/cache when you need caching, cancellation, retries, or placeholder/error control.
- Do not load full-resolution images into memory for a list; lazy loading does not reduce decode
  cost. Keep image memory bounded and cancel requests when rows disappear.
- Avoid rendering video/large images inside blurred/material backgrounds repeatedly; check thermal
  and memory behavior on device.

## Performance workflow

1. Reproduce on the target that matters, using a release build where possible; simulator timing
   and memory behavior differ from hardware.
2. Measure with Instruments: Time Profiler, Animation Hitches/SwiftUI instruments, and allocated
   memory. Identify the view or data path responsible before changing code.
3. Inspect view update causes: an `@Observable` model read in a broad parent invalidates the whole
   subtree; split views or read narrower state to limit invalidation.
4. Check for expensive work in `body`, repeated formatters/decoders, unbounded caches, and
   unbounded lists; prefer lazy containers, pagination, and precomputed models.
5. Re-measure the same scenario with the same build configuration; report what was actually
   measured and any device-only checks not performed.

## Async and state updates

Batch related state changes when they should render together; avoid updating an observable model
many times per frame in a loop. Keep main-actor work limited to UI state; move decoding,
parsing, and image processing off the main actor and hop back to update state.

## WRONG/RIGHT list and image patterns

These snippets are illustrative; `RowModel`, `CachedImage`, and loader helpers stand for app-owned
types. Image snippets that use `UIImage`/UIKit APIs are iOS examples; on macOS use `NSImage` and
the equivalent CoreGraphics pipeline, and verify any platform-specific loader code.

```swift
// WRONG: formats a date and requests an image inside every row body
// (RowModel/CachedImage beside it are illustrative app-owned types)
struct Row: View {
  let item: Item
  var body: some View {
    let date = DateFormatter.localizedString(from: item.date, dateStyle: .medium, timeStyle: .short)
    HStack { AsyncImage(url: URL(string: item.imageURL)); Text(date) }
  }
}

// RIGHT: precompute row model; load data with row lifetime
struct Row: View {
  let model: RowModel
  var body: some View {
    HStack {
      CachedImage(url: model.imageURL)
      Text(model.formattedDate)
    }
  }
}
// In a parent list: .task(id: item.id) { await rowModel.load(for: item) }
```

```swift
// WRONG: decode full-resolution image on the main actor and keep it in the row
Image(uiImage: UIImage(data: fullSizeData)!)

// RIGHT: downsample off main actor; cache thumbnails and cancel on disappear
let thumbnail = await imageLoader.thumbnail(url: url, size: CGSize(width: 120, height: 120))
```

```swift
// WRONG: starts work in row init/body; scrolling never cancels it
init(item: Item) { Task { await load(item) } }

// RIGHT: tie loading to the view lifetime/id so scrolling cancels
.task(id: item.id) { await load(item) }
```

```swift
// WRONG: unbounded list with expensive work per body re-evaluation
ScrollView { VStack { ForEach(items) { Row(item: $0) } } }

// RIGHT: lazy container and cheap rows; paginate large datasets
ScrollView { LazyVStack { ForEach(items) { Row(model: model(for: $0)) } } }
```
