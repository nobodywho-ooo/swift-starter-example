import SwiftUI

struct ScoreAxis: View {
    let levels: [String]
    var score: Double?

    private let markerSize: CGFloat = 18

    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width

            VStack(alignment: .leading, spacing: 6) {
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(.quaternary)
                        .frame(height: 6)

                    if let score {
                        Capsule()
                            .fill(.green)
                            .frame(width: position(of: score, in: width), height: 6)

                        Circle()
                            .fill(.green)
                            .stroke(.background, lineWidth: 3)
                            .frame(width: markerSize, height: markerSize)
                            .centered(at: position(of: score, in: width), in: width)
                    }
                }
                .frame(height: markerSize)

                ZStack(alignment: .leading) {
                    ForEach(Array(levels.enumerated()), id: \.offset) { index, level in
                        Text(level.prefix(1).uppercased() + level.dropFirst())
                            .font(.subheadline)
                            .foregroundStyle(isClosest(index) ? .primary : .secondary)
                            .bold(isClosest(index))
                            .centered(at: position(of: Double(index), in: width), in: width)
                    }
                }
                .frame(height: 20)
            }
        }
        .frame(height: 72)
    }

    private func position(of value: Double, in width: CGFloat) -> CGFloat {
        guard levels.count > 1 else { return 0 }
        let fraction = min(max(value / Double(levels.count - 1), 0), 1)
        return width * fraction
    }

    private func isClosest(_ index: Int) -> Bool {
        guard let score else { return false }
        return Int(score.rounded()) == index
    }
}

private extension View {
    func centered(at x: CGFloat, in width: CGFloat) -> some View {
        alignmentGuide(.leading) { dimensions in
            let leading = min(max(x - dimensions.width / 2, 0), width - dimensions.width)
            return -leading
        }
    }
}

#Preview {
    VStack(spacing: 24) {
        ScoreAxis(levels: ["bad", "okay", "great"])
        ScoreAxis(levels: ["bad", "okay", "great"], score: 1.62)
    }
    .padding()
}
