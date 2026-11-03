import SwiftUI

struct PillOption {
    let label: String
    var probability: Double?
}

struct PillGroup: View {
    let options: [PillOption]

    private var best: Double? {
        options.compactMap(\.probability).max()
    }

    var body: some View {
        FlowLayout(spacing: 8) {
            ForEach(options, id: \.label) { option in
                Pill(
                    label: option.label,
                    probability: option.probability,
                    highlighted: best != nil && option.probability == best
                )
            }
        }
    }
}

struct Pill: View {
    let label: String
    var probability: Double?
    var highlighted: Bool = false

    var body: some View {
        VStack(spacing: 2) {
            Text(label.prefix(1).uppercased() + label.dropFirst())
                .font(.subheadline)
                .bold()
            if let probability {
                Text(probability, format: .percent.precision(.fractionLength(1)))
                    .font(.caption)
            }
        }
        .foregroundStyle(highlighted ? .white : .primary)
        .padding(.horizontal, 18)
        .padding(.vertical, 8)
        .background(highlighted ? AnyShapeStyle(.green) : AnyShapeStyle(.quaternary), in: Capsule())
    }
}

nonisolated struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = rows(for: subviews, maxWidth: proposal.width ?? .infinity)
        let width = rows.map(\.width).max() ?? 0
        let height = rows.map(\.height).reduce(0, +) + spacing * CGFloat(max(rows.count - 1, 0))
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for row in rows(for: subviews, maxWidth: bounds.width) {
            var x = bounds.minX
            for index in row.indices {
                let size = subviews[index].sizeThatFits(.unspecified)
                subviews[index].place(
                    at: CGPoint(x: x, y: y + (row.height - size.height) / 2),
                    proposal: ProposedViewSize(size)
                )
                x += size.width + spacing
            }
            y += row.height + spacing
        }
    }

    private struct Row {
        var indices: [Int] = []
        var width: CGFloat = 0
        var height: CGFloat = 0
    }

    private func rows(for subviews: Subviews, maxWidth: CGFloat) -> [Row] {
        var rows: [Row] = []
        var current = Row()
        for index in subviews.indices {
            let size = subviews[index].sizeThatFits(.unspecified)
            if !current.indices.isEmpty, current.width + spacing + size.width > maxWidth {
                rows.append(current)
                current = Row()
            }
            current.width += (current.indices.isEmpty ? 0 : spacing) + size.width
            current.height = max(current.height, size.height)
            current.indices.append(index)
        }
        rows.append(current)
        return rows
    }
}

#Preview {
    VStack(alignment: .leading, spacing: 16) {
        PillGroup(options: [
            PillOption(label: "billing", probability: 0.912),
            PillOption(label: "shipping", probability: 0.051),
            PillOption(label: "technical", probability: 0.037),
        ])
        PillGroup(options: [
            PillOption(label: "yes"),
            PillOption(label: "no"),
        ])
    }
    .padding()
}
