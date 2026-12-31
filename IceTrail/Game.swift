// 關卡設計，用#代表冰面，.代表空洞。
let levels = [
    ["..#","###","###"],
    ["###",".##","##."],
    [".###","####","##..","##.."],
    ["####","####","##.#","##.."],
    ["####","####","#.##","###."],
    ["...##",".####",".##.#","###.#","###.."],
    ["..###","#.#.#","#.#.#","###.#","#####"],
    ["##.##","#####",".####","##.#.","####."],
    ["######","#...##","#..##.","###...","####..","####.."],
    ["######","#..###","#..###","#.#..#","######","##..##"]
]

struct Game {
    enum Result { case playing, fell, stuck, won }
    let level: Int
    let size: Int
    let tiles: Set<Int>
    var position: Int
    var visited: Set<Int>
    var result = Result.playing

    init(level: Int = 0) {
        self.level = level
        let rows = levels[level]
        size = rows.count
        let cells = Array(rows.joined())
        tiles = Set(cells.indices.filter { cells[$0] == "#" })
        position = size * (size - 1)
        visited = [position]
    }

    // 格子編號轉換成列、欄，避免從右邊直接跳到下一列。
    func adjacent(_ cell: Int) -> Bool {
        let dx = abs(cell % size - position % size)
        let dy = abs(cell / size - position / size)
        return dx + dy == 1
    }

    mutating func move(to cell: Int) {
        guard result == .playing, (0..<size*size).contains(cell), adjacent(cell) else { return }
        position = cell
        if !tiles.contains(cell) || visited.contains(cell) {
            result = .fell
        } else {
            visited.insert(cell)
            if visited == tiles {
                result = .won
            } else if !tiles.subtracting(visited).contains(where: adjacent) {
                result = .stuck
            }
        }
    }

    mutating func restartOrAdvance() {
        if result == .won {
            self = Game(level: (level + 1) % levels.count)
        } else {
            self = Game(level: level)
        }
    }
}
