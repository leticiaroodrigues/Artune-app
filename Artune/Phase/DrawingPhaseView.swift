import SwiftUI

/// Drawing chapter screen, shared by every chapter
/// through `PhaseConfig`.
struct DrawingPhaseView: View {
    @State private var model: DrawingPhaseModel
    let onHome: () -> Void
    let onComplete: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(config: PhaseConfig, onHome: @escaping () -> Void, onComplete: @escaping () -> Void) {
        _model = State(initialValue: DrawingPhaseModel(config: config))
        self.onHome = onHome
        self.onComplete = onComplete
    }

    var body: some View {
        DesignCanvas {
            BlueBackground()
        } content: { k in
            Image("notebook")
                .resizable()
                .place(Layout.notebook, k)
                .accessibilityHidden(true)

            titles(k)

            if model.step == .prompt && !model.pencilPicked && !model.hasDrawing {
                PromptHint(k: k)
                    .position(x: k(Layout.paper.midX), y: k(700))
                    .transition(.opacity)
            }

            canvas(k)

            if model.step == .prompt {
                palette(k)
                    .transition(.move(edge: .leading).combined(with: .opacity))
                ToolRail(tool: model.tool, isUnlocked: model.pencilPicked, k: k) { tool in
                    model.selectTool(tool)
                }
                .transition(.move(edge: .trailing).combined(with: .opacity))
            }

            if model.step == .playing || model.step == .finished {
                MagicWandOverlay(model: model, k: k)
                    .transition(.opacity)
                playbackPill(k)
                    .transition(.move(edge: .leading).combined(with: .opacity))
            }

            topButtons(k)

            if let dialog = currentDialog {
                Color.black.opacity(0.35)
                    .frame(width: k(3000), height: k(3000))
                    .position(x: k(683), y: k(512))
                    .transition(.opacity)
                    .accessibilityHidden(true)

                ChatBubble(text: dialog.text, buttonLabel: dialog.buttonLabel, k: k, action: dialog.action)
                    .place(Layout.chatBubble, k)
                    .id(dialog.text)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(reduceMotion ? nil : .spring(duration: 0.55), value: model.step)
        .animation(reduceMotion ? nil : .spring(duration: 0.55), value: model.hasDrawing)
        .animation(reduceMotion ? nil : .easeOut(duration: 0.35), value: model.pencilPicked)
        .onDisappear { model.stopAudio() }
        // Start the audio engine early so the first sound doesn't stall the UI.
        .task { Synth.shared.warmUp() }
    }

    // MARK: - Subviews

    @ViewBuilder
    private func titles(_ k: DesignScale) -> some View {
        switch model.step {
        case .prompt where !model.pencilPicked:
            // Hidden once the pencil is picked up so it doesn't get in the way.
            Text(model.config.question)
                .font(Theme.title(k(36)))
                .foregroundStyle(Theme.plum)
                .multilineTextAlignment(.center)
                .lineSpacing(k(12))
                .position(x: k(Layout.paper.midX), y: k(model.hasDrawing ? 310 : 430))
                .allowsHitTesting(false)
                .transition(.opacity)
        case .playing, .finished, .ending:
            Text(model.config.soundTitle)
                .font(Theme.title(k(28)))
                .foregroundStyle(Theme.plum.opacity(0.55))
                .position(x: k(Layout.paper.midX), y: k(272))
                .allowsHitTesting(false)
                .transition(.opacity)
        default:
            EmptyView()
        }
    }

    @ViewBuilder
    private func palette(_ k: DesignScale) -> some View {
        switch model.config.paletteStyle {
        case .cyclingPairs:
            CyclingPalette(swatches: model.config.swatches, activeIndex: model.swatchIndex, k: k) { pair in
                model.selectPair(pair)
            }
            .place(Layout.cyclingPalette, k)
        case .instrumentPicker:
            InstrumentPalette(swatches: model.config.swatches, selectedIndex: model.swatchIndex, k: k) { index in
                model.selectSwatch(index)
            }
            .place(Layout.instrumentPalette, k)
        }
    }

    private func canvas(_ k: DesignScale) -> some View {
        let size = k(Layout.paper.size)
        return DrawingCanvas(
            drawing: $model.drawing,
            tool: model.tool,
            inkColor: model.currentSwatch.uiColor,
            inkWidth: k(13),
            eraserWidth: k(34),
            isEnabled: model.step == .prompt && model.pencilPicked,
            onStrokeEnded: { model.strokeEnded() },
            onPencilDoubleTap: { model.toggleTool() }
        )
        .place(Layout.paper, k)
        .accessibilityElement()
        .accessibilityLabel("Drawing area")
        .accessibilityHint("Pick up the pencil first. Then draw with your finger or Apple Pencil. Higher lines sound higher.")
        .accessibilityAction(named: "Draw for me") {
            model.drawSample(canvasSize: size, inkWidth: k(13))
        }
        .accessibilityAction(named: "Clear drawing") {
            model.retry()
        }
    }

    /// Playback controls: pause/resume and retry.
    private func playbackPill(_ k: DesignScale) -> some View {
        let isPlaying = model.step == .playing && !model.isPaused
        return VStack(spacing: k(22)) {
            CircleButton(systemImage: isPlaying ? "pause.fill" : "play.fill",
                         accessibilityLabel: isPlaying ? "Pause" : (model.step == .finished ? "Listen again" : "Resume"),
                         k: k) {
                model.togglePause()
            }
            // Retry is disabled while the music plays.
            CircleButton(systemImage: "arrow.counterclockwise", accessibilityLabel: "Draw again",
                         isEnabled: !isPlaying, k: k) {
                model.retry()
            }
        }
        .frame(width: k(Layout.playbackPill.width), height: k(Layout.playbackPill.height))
        .background(Capsule().fill(.white).shadow(color: .black.opacity(0.1), radius: k(6), y: k(2)))
        .position(x: k(Layout.playbackPill.midX), y: k(Layout.playbackPill.midY))
    }

    @ViewBuilder
    private func topButtons(_ k: DesignScale) -> some View {
        if !model.isShowingDialog {
            CircleButton(systemImage: "chevron.left", accessibilityLabel: "Home", k: k) {
                model.stopAudio()
                onHome()
            }
            .position(x: k(Layout.backButtonCenter.x), y: k(Layout.backButtonCenter.y))

            let size = k(Layout.paper.size)
            Group {
                switch model.step {
                case .prompt:
                    CircleButton(systemImage: model.config.doneSymbol, accessibilityLabel: "I'm done",
                                 isEnabled: model.canFinish, k: k) {
                        model.finishDrawing(canvasSize: size)
                    }
                case .playing:
                    CircleButton(systemImage: "play.fill", accessibilityLabel: "Playing", isEnabled: false, k: k) {}
                case .finished:
                    CircleButton(systemImage: "chevron.right", accessibilityLabel: "Continue", k: k) {
                        model.showFinal()
                    }
                default:
                    EmptyView()
                }
            }
            .position(x: k(Layout.rightButtonCenter.x), y: k(Layout.rightButtonCenter.y))
        }
    }

    private var currentDialog: (text: String, buttonLabel: String, action: () -> Void)? {
        switch model.step {
        case .intro:
            return (model.config.introText, "Start drawing", { model.startDrawing() })
        case .shaped(let index):
            return (model.config.shapedTexts[index], "Next", { model.nextShapedText() })
        case .ending:
            return (model.config.finalText, "Continue", {
                model.stopAudio()
                onComplete()
            })
        default:
            return nil
        }
    }
}
