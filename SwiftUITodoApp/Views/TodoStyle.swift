import SwiftUI

extension Color {
    static let completedTodo = Color("TodoComplete")
}

extension Font {
    static func todoHeading(_ style: TextStyle) -> Font {
        .system(style, design: .serif, weight: .semibold)
    }
}

struct TodoPaper: View {
    var tint: Color = .accentColor

    var body: some View {
        LinearGradient(colors: [tint.opacity(0.09), .clear],
                       startPoint: .topLeading, endPoint: .center)
            .background(Color(uiColor: .systemBackground))
            .ignoresSafeArea()
    }
}

struct TodoIllustration: View {
    enum Subject { case checklist, selection }

    let subject: Subject
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private struct Frame {
        var lift: Double = 0
        var ink: CGFloat = 0
    }

    var body: some View {
        Group {
            if reduceMotion {
                artwork(Frame(ink: 1))
            } else {
                KeyframeAnimator(initialValue: Frame(), repeating: true) { frame in
                    artwork(frame)
                } keyframes: { _ in
                    KeyframeTrack(\.lift) {
                        CubicKeyframe(1, duration: 0.8)
                        CubicKeyframe(0, duration: 0.9)
                        LinearKeyframe(0, duration: 2.5)
                    }
                    KeyframeTrack(\.ink) {
                        LinearKeyframe(0, duration: 0.45)
                        LinearKeyframe(1, duration: 0.55)
                        LinearKeyframe(1, duration: 2.65)
                        CubicKeyframe(0, duration: 0.55)
                    }
                }
            }
        }
        .frame(width: subject == .checklist ? 94 : 164, height: 112)
        .padding(12)
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private func artwork(_ frame: Frame) -> some View {
        switch subject {
        case .checklist: checklist(frame)
        case .selection: selection(frame)
        }
    }

    private func selection(_ frame: Frame) -> some View {
        HStack(alignment: .center, spacing: 4) {
            VStack(alignment: .leading, spacing: 5) {
                ForEach(0..<3) { index in
                    HStack(spacing: 5) {
                        Circle().strokeBorder(Color.accentColor, lineWidth: 1)
                            .frame(width: 6, height: 6)
                        Capsule().fill(Color.primary.opacity(0.25))
                            .frame(width: index == 1 ? 24 : 18, height: 3)
                    }
                    .frame(width: 48, height: 15)
                    .background {
                        if index == 1 {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.accentColor.opacity(0.26 * frame.ink))
                        }
                    }
                }
            }
            .frame(width: 62, height: 84)
            .background(card)
            .rotationEffect(.degrees(-6))

            VStack(alignment: .leading, spacing: 10) {
                Capsule().fill(Color.completedTodo.opacity(0.65))
                    .frame(width: 16, height: 5)
                Capsule().fill(Color.accentColor.opacity(0.8))
                    .frame(width: 43, height: 5)
                Divider()
                VStack(alignment: .leading, spacing: 5) {
                    Capsule().frame(width: 44, height: 3)
                    Capsule().frame(width: 33, height: 3)
                }
                .foregroundStyle(.secondary.opacity(0.4))
                .scaleEffect(x: frame.ink, y: 1, anchor: .leading)
            }
            .padding(12)
            .frame(width: 82, height: 100)
            .background(card)
            .rotationEffect(.degrees(5 - 4 * frame.lift))
            .offset(y: -3 * frame.lift)
        }
    }

    private func checklist(_ frame: Frame) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.completedTodo.opacity(0.22))
                .rotationEffect(.degrees(-11))
                .offset(x: -6, y: 3)

            VStack(alignment: .leading, spacing: 12) {
                Capsule()
                    .fill(Color.accentColor.opacity(0.8))
                    .frame(width: 28, height: 4)
                checklistLine(width: 38, ink: frame.ink)
                checklistLine(width: 29)
                checklistLine(width: 34)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(card)
            .rotationEffect(.degrees(6 - 5 * frame.lift))
            .offset(y: -4 * frame.lift)
        }
    }

    private var card: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(Color(uiColor: .systemBackground))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.accentColor.opacity(0.06))
                    .strokeBorder(Color.accentColor.opacity(0.28), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.07), radius: 4, y: 3)
    }

    private func checklistLine(width: CGFloat, ink: CGFloat = 0) -> some View {
        HStack(spacing: 8) {
            ZStack {
                Circle().strokeBorder(Color.accentColor, lineWidth: 1)
                Circle().fill(Color.completedTodo).opacity(ink)
                Path { path in
                    path.move(to: CGPoint(x: 3, y: 6))
                    path.addLine(to: CGPoint(x: 5, y: 8))
                    path.addLine(to: CGPoint(x: 9, y: 4))
                }
                .trim(from: 0, to: ink)
                .stroke(Color(uiColor: .systemBackground),
                        style: StrokeStyle(lineWidth: 1.4, lineCap: .round, lineJoin: .round))
            }
            .frame(width: 12, height: 12)
            Capsule()
                .fill(Color.primary.opacity(0.16))
                .frame(width: width, height: 3)
        }
    }
}
