# ReversedLayout

`ReversedLayout` is a lightweight, high-performance SwiftUI library that provides reversed horizontal and vertical stack layouts (`ReversedHStack` and `ReversedVStack`).

By conforming to SwiftUI’s native `Layout` protocol, these containers allow you to reverse the visual layout order of your views without modifying the underlying data flow or index order. This is particularly useful for chat interfaces, log views, dynamic lists, or custom stacking designs.

---

## Features

- **SwiftUI Native**: Conforms to the `Layout` protocol for optimal performance and integration.
- **Reversed Ordering**:
  - `ReversedHStack` lays out subviews horizontally from left-to-right starting with the _last_ declared subview.
  - `ReversedVStack` lays out subviews vertically from top-to-bottom starting with the _last_ declared subview.
- **Adaptive Spacing**: Honors default system-calculated spacings between different view types (using `Preferences` and `spacing.distance`) or supports custom fixed spacing.
- **Layout Caching**: Implements custom cache mechanics (`CacheData`) to prevent redundant measurement passes and maximize rendering performance.
- **RTL & Localization Friendly**: Respects system layout directions (Right-to-Left / Left-to-Right) automatically.

---

## Requirements

- iOS 16.0+
- macOS 13.0+
- watchOS 9.0+
- tvOS 16.0+
- visionOS 1.0+
- Swift 6.0+ / Xcode 15+

---

## Installation

### Swift Package Manager (SPM)

Add `ReversedLayout` to your `Package.swift` dependencies:

```swift
dependencies: [
    .package(url: "https://github.com/Segyun/ReversedLayout.git", from: "1.0.0")
]
```

Or add it directly in Xcode:

1. Go to **File** > **Add Packages...**
2. Enter the repository URL: `https://github.com/Segyun/ReversedLayout.git`
3. Set the dependency rule to your preferred version.

---

## Usage

### ReversedHStack

`ReversedHStack` behaves similarly to `HStack`, but places the last subview first (on the left) and the first subview last (on the right).

```swift
import SwiftUI
import ReversedLayout

struct HorizontalExampleView: View {
    var body: some View {
        // Visual output from left to right: "Third", "Second", "First"
        ReversedHStack(alignment: .center, spacing: 10) {
            Text("First")
            Text("Second")
            Text("Third")
        }
    }
}
```

### ReversedVStack

`ReversedVStack` behaves similarly to `VStack`, but places the last subview at the top and the first subview at the bottom.

```swift
import SwiftUI
import ReversedLayout

struct VerticalExampleView: View {
    var body: some View {
        // Visual output from top to bottom: "Third", "Second", "First"
        ReversedVStack(alignment: .leading, spacing: 8) {
            Text("First")
            Text("Second")
            Text("Third")
        }
    }
}
```

---

## Under the Hood

### Efficient Layout Caching

Both layouts utilize a custom `CacheData` cache containing subview sizes and computed pair spacings. This avoids recalculating view sizes during the placement phase:

```swift
public struct CacheData {
    var proposal: ProposedViewSize = .unspecified
    var sizes: [CGSize] = []
    var pairSpacings: [CGFloat] = []
}
```

### Dynamic Spacing

If you do not specify a fixed spacing value, the layouts calculate optimal distance values using SwiftUI's native adaptive spacing APIs:

```swift
private func computeSpacings(subviews: Subviews) -> [CGFloat] {
    guard subviews.count > 1 else { return [] }
    if let spacing {
        return Array(repeating: spacing, count: subviews.count - 1)
    }
    return subviews.indices.dropLast().map { index in
        subviews[index].spacing.distance(
            to: subviews[index + 1].spacing,
            along: .horizontal // or .vertical
        )
    }
}
```

---

## License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.
