import SwiftUI

@main
struct IceTrailApp: App {
    var body: some Scene {
        WindowGroup { ContentView().preferredColorScheme(.dark) }
    }
}

typealias GameState<T> = SwiftUI.State<T>

struct ContentView: View {
    @GameState private var game = Game()
    @GameState private var falling = false
    @GameState private var showResult = false
    let gold = Color(red: 1, green: 0.77, blue: 0.32)
    var finalLevel: Bool { game.level == levels.count - 1 }

    var body: some View {
        ZStack {
            Color(red: 0.06, green: 0.14, blue: 0.23).ignoresSafeArea()
            ScrollView {
                VStack(spacing: 22) {
                    HStack {
                        Text("薄冰小徑").font(.title.bold())
                        Spacer()
                        Button {
                            game = Game(level: game.level)
                        } label: {
                            Label("重來", systemImage: "arrow.counterclockwise")
                                .padding(12).background(.white.opacity(0.1), in: Capsule())
                        }
                    }
                    VStack(spacing: 12) {
                        HStack {
                            Text("第 \(game.level + 1) / \(levels.count) 關").bold()
                            Spacer()
                            Text("已踩 \(game.visited.count) / \(game.tiles.count) 格").monospacedDigit()
                        }
                    }
                    board
                    Text("點相鄰冰塊，或上下左右滑動。\n每格只能踩一次，走完所有冰塊就過關。")
                        .font(.subheadline).lineSpacing(5).multilineTextAlignment(.center)
                        .foregroundStyle(.white.opacity(0.85))
                    HStack(spacing: 20) {
                        Label("你", systemImage: "circle.fill").foregroundStyle(gold)
                        Label("未踩", systemImage: "square.fill").foregroundStyle(.cyan)
                        Label("已踩", systemImage: "bolt.fill").foregroundStyle(.white.opacity(0.7))
                    }.font(.footnote.bold())
                }
                .frame(maxWidth: 470).padding(20).frame(maxWidth: .infinity)
            }
            .disabled(game.result != .playing)

            if showResult {
                Color.black.opacity(0.58).ignoresSafeArea()
                VStack(spacing: 20) {
                    Image(systemName: game.result == .won ? "trophy.fill" : "snowflake")
                        .font(.largeTitle).foregroundStyle(gold)
                    Text(message).font(.title2.bold())
                    Button {
                        showResult = false
                        falling = false
                        game.restartOrAdvance()
                    } label: {
                        Text(game.result == .won ? (finalLevel ? "從頭挑戰" : "下一關") : "再試一次")
                            .bold().padding().frame(maxWidth: .infinity)
                            .background(gold, in: Capsule()).foregroundStyle(.black)
                    }
                }
                .padding(28).frame(maxWidth: 300)
                .background(Color(red: 0.09, green: 0.19, blue: 0.31), in: RoundedRectangle(cornerRadius: 26))
            }
        }
        .foregroundStyle(.white)
    }

    var message: String {
        if game.result == .won { return finalLevel ? "十關全部完成！" : "成功走過冰面！" }
        else if game.result == .stuck { return "沒有路可以走了" }
        else { return "掉進冰水裡了！" }
    }

    var board: some View {
        GeometryReader { geo in
            let unit = geo.size.width / CGFloat(game.size)
            ZStack(alignment: .topLeading) {
                ForEach(0..<game.size * game.size, id: \.self) { i in
                    IceTile(exists: game.tiles.contains(i), cracked: game.visited.contains(i),
                            broken: game.result == .fell && i == game.position)
                        .padding(3).frame(width: unit, height: unit)
                        .contentShape(Rectangle())
                        .onTapGesture { step(i) }
                        .offset(x: CGFloat(i % game.size) * unit, y: CGFloat(i / game.size) * unit)
                }
                // 玩家圖形可以直接替換成自己的 Image
                Player().frame(width: unit * 0.60, height: unit * 0.60)
                    .scaleEffect(falling ? 0.05 : 1).opacity(falling ? 0 : 1)
                    .position(x: (CGFloat(game.position % game.size) + 0.5) * unit,
                              y: (CGFloat(game.position / game.size) + 0.5) * unit + (falling ? unit * 0.4 : 0))
                    .allowsHitTesting(false)
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
            .contentShape(Rectangle())
            .highPriorityGesture(DragGesture(minimumDistance: 18).onEnded { value in
                let dx = value.translation.width
                let dy = value.translation.height
                if abs(dx) > abs(dy) {
                    step(game.position + (dx > 0 ? 1 : -1))
                } else {
                    step(game.position + (dy > 0 ? game.size : -game.size))
                }
            })
        }
        .aspectRatio(1, contentMode: .fit)
        .padding(8).background(.black.opacity(0.24), in: RoundedRectangle(cornerRadius: 22))
    }

    func step(_ i: Int) {
        guard game.result == .playing else { return }
        withAnimation(.easeOut(duration: 0.14)) { game.move(to: i) }
        guard game.result != .playing else { return }
        Task { @MainActor in
            if game.result == .fell {
                try? await Task.sleep(for: .milliseconds(150))
                withAnimation(.easeIn(duration: 0.32)) { falling = true }
            }
            try? await Task.sleep(for: .milliseconds(380))
            withAnimation(.easeIn(duration: 0.15)) { showResult = true }
        }
    }
}
