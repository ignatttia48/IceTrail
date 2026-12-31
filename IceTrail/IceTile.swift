import SwiftUI

struct IceTile: View {
    let exists: Bool
    let cracked: Bool
    let broken: Bool

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 12)
        if broken || !exists {
            shape.fill(.black.opacity(0.22))
                .overlay { Circle().fill(.white.opacity(0.14)).frame(width: 5, height: 5) }
        } else if cracked {
            shape.fill(Color(red: 0.16, green: 0.32, blue: 0.48))
                .overlay { Image(systemName: "bolt.fill").foregroundStyle(.white.opacity(0.55)) }
        } else {
            shape.fill(Color.cyan)
        }
    }
}

struct Player: View {
    var body: some View {
        ZStack {
            Circle().fill(.yellow)
            HStack(spacing: 5) {
                Capsule().frame(width: 4, height: 8)
                Capsule().frame(width: 4, height: 8)
            }.foregroundStyle(.black)
        }
    }
}
