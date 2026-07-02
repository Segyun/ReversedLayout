//
//  ReversedHStack.swift
//  ReversedLayout
//
//  Created by Huigyun Jeong on 7/2/26.
//

import SwiftUI

public struct ReversedHStack: Layout {
    public struct CacheData {
        var proposal: ProposedViewSize = .unspecified
        var sizes: [CGSize] = []
        var pairSpacings: [CGFloat] = []
    }

    private let alignment: VerticalAlignment
    private let spacing: CGFloat?

    public init(
        alignment: VerticalAlignment = .center,
        spacing: CGFloat? = nil
    ) {
        self.alignment = alignment
        self.spacing = spacing
    }

    public func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout CacheData
    ) -> CGSize {
        updateCacheIfNeeded(&cache, proposal: proposal, subviews: subviews)

        let totalWidth =
            cache.sizes.map(\.width).reduce(0, +)
            + cache.pairSpacings.reduce(0, +)
        let maxHeight = cache.sizes.map(\.height).reduce(0, max)

        return CGSize(width: totalWidth, height: maxHeight)
    }

    public func placeSubviews(
        in bounds: CGRect,
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout CacheData
    ) {
        updateCacheIfNeeded(&cache, proposal: proposal, subviews: subviews)

        var currentX = bounds.minX
        let order = Array(subviews.indices.reversed())

        for (position, index) in order.enumerated() {
            let size = cache.sizes[index]
            let y = bounds.minY + (bounds.height - size.height) * alignmentRatio

            subviews[index].place(
                at: CGPoint(x: currentX, y: y),
                anchor: .topLeading,
                proposal: ProposedViewSize(size)
            )

            if position < order.count - 1 {
                let nextIndex = order[position + 1]
                currentX +=
                    size.width + cache.pairSpacings[min(index, nextIndex)]
            }
        }
    }

    public func makeCache(subviews: Subviews) -> CacheData {
        return .init()
    }

    public func updateCache(_ cache: inout CacheData, subviews: Subviews) {
        cache.sizes = []
        cache.pairSpacings = []
    }
}

extension ReversedHStack {
    private func updateCacheIfNeeded(
        _ cache: inout CacheData,
        proposal: ProposedViewSize,
        subviews: Subviews
    ) {
        guard cache.sizes.count == subviews.count, cache.proposal == proposal
        else {
            cache.proposal = proposal
            cache.sizes = subviews.map { $0.sizeThatFits(proposal) }
            cache.pairSpacings = computeSpacings(subviews: subviews)
            return
        }
    }

    private func computeSpacings(subviews: Subviews) -> [CGFloat] {
        guard subviews.count > 1 else { return [] }

        if let spacing {
            return Array(repeating: spacing, count: subviews.count - 1)
        }

        return subviews.indices.dropLast().map { index in
            subviews[index].spacing.distance(
                to: subviews[index + 1].spacing,
                along: .horizontal
            )
        }
    }

    private var alignmentRatio: CGFloat {
        switch alignment {
        case .top: return 0.0
        case .bottom: return 1.0
        default: return 0.5
        }
    }
}

#Preview {
    let content: some View =
        Group {
            Text("First")
            Text("Second")
            Text("Third")
        }

    VStack {
        Section {
            HStack {
                GroupBox {
                    Text("HStack")
                        .monospaced()
                    HStack {
                        content
                    }
                }
                GroupBox {
                    Text("ReversedHStack")
                        .monospaced()
                    ReversedHStack {
                        content
                    }
                }
            }
        } header: {
            Text("Basic")
                .font(.headline)
                .bold()
        }

        Section {
            HStack {
                Group {
                    GroupBox {
                        Text("HStack")
                            .monospaced()
                        HStack {
                            content
                        }
                    }
                    GroupBox {
                        Text("ReversedHStack")
                            .monospaced()
                        ReversedHStack {
                            content
                        }
                    }
                }
                .environment(\.layoutDirection, .rightToLeft)
            }
        } header: {
            Text("RTL")
                .font(.headline)
                .bold()
        }
    }
}
