import SwiftUI
import UIKit

struct PhotoEditorView: View {
    var image: UIImage
    var onSend: (UIImage, String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var caption = ""
    @State private var selectedColor = Color.white
    @State private var strokes: [DrawStroke] = []
    @State private var currentStroke = DrawStroke(color: .white)

    private let palette: [Color] = [.white, .black, PittoTheme.peach, PittoTheme.mint, PittoTheme.butter, .blue]

    var body: some View {
        NavigationStack {
            VStack(spacing: 14) {
                GeometryReader { proxy in
                    ZStack {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: proxy.size.width, height: proxy.size.height)
                            .clipped()

                        DoodleCanvas(strokes: strokes + [currentStroke])

                        if !caption.isEmpty {
                            Text(caption)
                                .font(.title2.weight(.bold))
                                .foregroundStyle(.white)
                                .padding(10)
                                .background(.black.opacity(0.35))
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                .padding()
                                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                currentStroke.color = selectedColor
                                currentStroke.points.append(value.location)
                            }
                            .onEnded { _ in
                                strokes.append(currentStroke)
                                currentStroke = DrawStroke(color: selectedColor)
                            }
                    )
                }
                .frame(height: 420)

                TextField("ひとことを書く", text: $caption)
                    .textFieldStyle(.roundedBorder)
                    .accessibilityIdentifier("editor.caption")

                HStack {
                    ForEach(Array(palette.enumerated()), id: \.offset) { _, color in
                        Button {
                            selectedColor = color
                            currentStroke.color = color
                        } label: {
                            Circle()
                                .fill(color)
                                .frame(width: 32, height: 32)
                                .overlay(Circle().stroke(.secondary, lineWidth: color == selectedColor ? 3 : 1))
                        }
                        .accessibilityLabel("落書き色")
                    }

                    Spacer()

                    Button {
                        strokes.removeAll()
                    } label: {
                        Image(systemName: "arrow.uturn.backward")
                    }
                    .buttonStyle(.bordered)
                    .accessibilityLabel("落書きを消す")
                }
            }
            .padding()
            .navigationTitle("編集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("送信") {
                        onSend(renderedImage(), caption)
                        dismiss()
                    }
                    .accessibilityIdentifier("editor.send")
                }
            }
        }
    }

    @MainActor
    private func renderedImage() -> UIImage {
        let renderer = ImageRenderer(
            content: ZStack {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 1080, height: 1350)
                    .clipped()
                DoodleCanvas(strokes: strokes)
                    .frame(width: 1080, height: 1350)
                if !caption.isEmpty {
                    Text(caption)
                        .font(.system(size: 72, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(28)
                        .background(.black.opacity(0.35))
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .padding(48)
                        .frame(width: 1080, height: 1350, alignment: .bottom)
                }
            }
            .frame(width: 1080, height: 1350)
        )
        renderer.scale = 1
        return renderer.uiImage ?? image
    }
}

struct DrawStroke: Identifiable {
    let id = UUID()
    var color: Color
    var points: [CGPoint] = []
}

struct DoodleCanvas: View {
    var strokes: [DrawStroke]

    var body: some View {
        Canvas { context, _ in
            for stroke in strokes where stroke.points.count > 1 {
                var path = Path()
                path.move(to: stroke.points[0])
                for point in stroke.points.dropFirst() {
                    path.addLine(to: point)
                }
                context.stroke(path, with: .color(stroke.color), style: StrokeStyle(lineWidth: 8, lineCap: .round, lineJoin: .round))
            }
        }
    }
}

