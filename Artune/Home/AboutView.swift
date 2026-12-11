import SwiftUI

/// "About me" screen.
struct AboutView: View {
    let onBack: () -> Void

    private let intro = "Hi! My name is Letícia Rodrigues. I'm Brazilian and part of the Apple Developer Academy @IFCE. I love drawing, listening to music and exploring different forms of art!\n\nArt has always been a way for me to understand my feelings and express what I can't always put into words."
    private let story = "That's how Artune was born. I want to encourage more people to make art, not for perfection or recognition, but for the simple joy of creating and discovering a little more about themselves.\n\nI hope this experience awakens the artist that lives in you! ♡"
    private let credits = "Credits: @blablabla"

    var body: some View {
        DesignCanvas {
            PaperBackground()
        } content: { k in
            Image("notebook")
                .resizable()
                .place(Layout.notebook, k)
                .accessibilityHidden(true)

            CircleButton(systemImage: "chevron.left", accessibilityLabel: "Back", k: k, action: onBack)
                .position(x: k(Layout.backButtonCenter.x), y: k(Layout.backButtonCenter.y))

            Text("About me")
                .font(Theme.title(k(56)))
                .foregroundStyle(Theme.plum)
                .frame(width: k(500), alignment: .leading)
                .position(x: k(280 + 250), y: k(307))
                .accessibilityAddTraits(.isHeader)

            Text(intro)
                .font(Theme.body(k(22)))
                .foregroundStyle(Theme.plum)
                .lineSpacing(k(5))
                .frame(width: k(470), alignment: .topLeading)
                .position(x: k(280 + 235), y: k(545))

            RevealPolaroid()
                .rotationEffect(.degrees(-1.5))
                .place(CGRect(x: 745, y: 222, width: 410, height: 373), k)

            Text(story)
                .font(Theme.body(k(22)))
                .foregroundStyle(Theme.plum)
                .lineSpacing(k(5))
                .frame(width: k(800), alignment: .topLeading)
                .position(x: k(302 + 400), y: k(810))

            Text(credits)
                .font(Theme.body(k(28)))
                .foregroundStyle(Theme.plum)
                .position(x: k(400), y: k(980))

            Image("wand")
                .resizable()
                .frame(width: k(200), height: k(848))
                .rotationEffect(.degrees(-20), anchor: .top)
                .position(x: k(150), y: k(690 + 424))
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }
}
