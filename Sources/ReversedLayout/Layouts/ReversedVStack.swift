//
//  ReversedVStack.swift
//  ReversedLayout
//
//  Created by Huigyun Jeong on 7/2/26.
//

import SwiftUI

public struct ReversedVStack: Layout {
    public struct CacheData {
        var proposal: ProposedViewSize = .unspecified
        var sizes: [CGSize] = []
        var pairSpacings: [CGFloat] = []
    }

    private let alignment: HorizontalAlignment
    private let spacing: CGFloat?

    public init(
        alignment: HorizontalAlignment = .center,
        spacing: CGFloat? = nil
    ) {
        self.alignment = alignment
        self.spacing = spacing
    }

    public func makeCache(subviews: Subviews) -> CacheData {
        return .init()
    }

    public func updateCache(_ cache: inout CacheData, subviews: Subviews) {
        cache.sizes = []
        cache.pairSpacings = []
    }

    public func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout CacheData
    ) -> CGSize {
        updateCacheIfNeeded(&cache, proposal: proposal, subviews: subviews)

        let totalHeight =
            cache.sizes.map(\.height).reduce(0, +)
            + cache.pairSpacings.reduce(0, +)
        let maxWidth = cache.sizes.map(\.width).reduce(0, max)

        return CGSize(width: maxWidth, height: totalHeight)
    }

    public func placeSubviews(
        in bounds: CGRect,
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout CacheData
    ) {
        updateCacheIfNeeded(&cache, proposal: proposal, subviews: subviews)

        let layoutDirection: LayoutDirection = subviews.layoutDirection
        var currentY: CGFloat = bounds.minY
        let order = Array(subviews.indices.reversed())

        for (position, index) in order.enumerated() {
            let size = cache.sizes[index]
            let x =
                bounds.minX + (bounds.width - size.width)
                * alignmentRatio(for: layoutDirection)

            subviews[index].place(
                at: CGPoint(x: x, y: currentY),
                anchor: .topLeading,
                proposal: ProposedViewSize(size)
            )

            if position < order.count - 1 {
                let nextIndex = order[position + 1]
                currentY +=
                    size.height + cache.pairSpacings[min(index, nextIndex)]
            }
        }
    }
}

extension ReversedVStack {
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
                along: .vertical
            )
        }
    }

    private func alignmentRatio(
        for layoutDirection: LayoutDirection
    ) -> CGFloat {
        let base: CGFloat
        switch alignment {
        case .leading: base = 0
        case .trailing: base = 1
        default: base = 0.5
        }
        return layoutDirection == .rightToLeft ? 1 - base : base
    }
}

#Preview {
    let content: some View =
        Group {
            Text("First")
            Text("Second")
            Text("Third")
        }

    Section {
        HStack {
            GroupBox {
                Text("VStack")
                    .monospaced()
                VStack {
                    content
                }
            }
            GroupBox {
                Text("ReversedVStack")
                    .monospaced()
                ReversedVStack {
                    content
                }
            }
        }
    } header: {
        Text("Basic")
            .font(.headline)
            .bold()
    }
}
