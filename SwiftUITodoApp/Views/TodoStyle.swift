import SwiftUI

extension Color {
    static let completedTodo = Color("TodoComplete")
    static let taskSecondary = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor(white: 0.69, alpha: 1) : UIColor(white: 0.38, alpha: 1)
    })
    static let paper = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.069, green: 0.067, blue: 0.083, alpha: 1)
            : UIColor(red: 0.976, green: 0.972, blue: 0.99, alpha: 1)
    })
}

extension Font {
    static func todoHeading(_ style: TextStyle) -> Font {
        .system(style, weight: .semibold)
    }
}

struct TodoPressStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.76 : 1)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.97 : 1)
            .animation(.timingCurve(0.23, 1, 0.32, 1, duration: 0.14), value: configuration.isPressed)
    }
}

struct VelvetBackground: View {
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        RadialGradient(
            colors: [Color.accentColor.opacity(scheme == .dark ? 0.19 : 0.13), .clear],
            center: UnitPoint(x: 0.92, y: 0), startRadius: 0, endRadius: 380
        )
        .background(Color.paper)
        .ignoresSafeArea()
    }
}

struct TaskProgress: View {
    let completed: Int
    let total: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var fraction: Double { Double(completed) / Double(max(1, total)) }

    var body: some View {
        VStack(spacing: 11) {
            HStack {
                Text(total == completed ? "All done" : "\(total - completed) remaining")
                    .foregroundStyle(Color.taskSecondary)
                Spacer()
                Text(fraction, format: .percent.precision(.fractionLength(0)))
                    .foregroundStyle(Color.accentColor)
                    .monospacedDigit()
            }
            .font(.subheadline.weight(.medium))

            // Keep each task visible on short lists and use a continuous bar on long lists.
            let segments = total <= 16 ? total : 1
            HStack(spacing: 5) {
                ForEach(0..<segments, id: \.self) { index in
                    GeometryReader { geometry in
                        let fill = min(1, max(0, fraction * Double(segments) - Double(index)))
                        Capsule().fill(Color.primary.opacity(0.10))
                            .overlay(alignment: .leading) {
                                Capsule().fill(Color.accentColor)
                                    .frame(width: geometry.size.width * fill)
                            }
                    }
                }
            }
            .frame(height: 5)
            .animation(reduceMotion ? nil : .snappy(duration: 0.24), value: completed)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Progress")
        .accessibilityValue("\(completed) of \(total) completed")
    }
}
