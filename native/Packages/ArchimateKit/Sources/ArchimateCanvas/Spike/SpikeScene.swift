import CoreGraphics

/// The generated view of the spike: boxes with labels and lines between them.
/// It stands in for a diagram until the model types exist.
public struct SpikeScene: Sendable {
    public private(set) var boxes: [SpikeBox]
    public let lines: [SpikeLine]
    public let size: CGSize
    /// For every box, the lines that end on it.
    private let linesOfBox: [[Int]]

    /// The same view for the same seed: boxes on a jittered grid, most lines between neighbours.
    public static func generated(boxCount: Int = 2_000, lineCount: Int = 3_000, seed: UInt64 = 4) -> SpikeScene {
        var random = SeededGenerator(seed: seed)
        let columns = 50
        let rows = (boxCount + columns - 1) / columns
        let cell = CGSize(width: 200, height: 110)
        let margin = 40.0
        let subjects = [
            "Customer", "Order", "Payment", "Invoice", "Inventory", "Shipping", "Billing", "Identity",
            "Reporting", "Catalogue", "Contract", "Claims", "Pricing", "Notification",
        ]
        let kinds = [
            "Service", "Process", "Data Object", "Interface", "Component", "Management System", "Function", "Event",
        ]

        var boxes: [SpikeBox] = []
        for index in 0..<boxCount {
            let origin = CGPoint(
                x: margin + Double(index % columns) * cell.width + Double.random(in: 0...60, using: &random),
                y: margin + Double(index / columns) * cell.height + Double.random(in: 0...40, using: &random)
            )
            let name = "\(subjects.randomElement(using: &random) ?? "") \(kinds.randomElement(using: &random) ?? "") \(index + 1)"
            boxes.append(SpikeBox(
                id: index,
                frame: CGRect(origin: origin, size: CGSize(width: 120, height: 55)),
                name: name,
                fill: Int.random(in: 0..<3, using: &random)
            ))
        }

        var lines: [SpikeLine] = []
        var linesOfBox = [[Int]](repeating: [], count: boxCount)
        while lines.count < lineCount, boxCount > 1 {
            let source = Int.random(in: 0..<boxCount, using: &random)
            var target = Int.random(in: 0..<boxCount, using: &random)
            // One line in twenty crosses the whole view; the rest stay within two cells.
            if Int.random(in: 0..<20, using: &random) != 0 {
                let column = min(max(source % columns + Int.random(in: -2...2, using: &random), 0), columns - 1)
                let row = min(max(source / columns + Int.random(in: -2...2, using: &random), 0), rows - 1)
                target = row * columns + column
            }
            guard target != source, target < boxCount else { continue }
            linesOfBox[source].append(lines.count)
            linesOfBox[target].append(lines.count)
            lines.append(SpikeLine(source: source, target: target))
        }

        let size = CGSize(
            width: 2 * margin + Double(columns) * cell.width,
            height: 2 * margin + Double(rows) * cell.height
        )
        return SpikeScene(boxes: boxes, lines: lines, size: size, linesOfBox: linesOfBox)
    }

    /// The topmost box under a point.
    public func box(at point: CGPoint) -> Int? {
        boxes.lastIndex { $0.frame.contains(point) }
    }

    public func boxes(in rect: CGRect) -> Set<Int> {
        Set(boxes.indices.filter { boxes[$0].frame.intersects(rect) })
    }

    /// Where a line leaves its source box and reaches its target box.
    public func endpoints(of line: SpikeLine) -> (start: CGPoint, end: CGPoint) {
        let source = boxes[line.source].frame
        let target = boxes[line.target].frame
        return (
            Self.edgePoint(of: source, toward: CGPoint(x: target.midX, y: target.midY)),
            Self.edgePoint(of: target, toward: CGPoint(x: source.midX, y: source.midY))
        )
    }

    public func bounds(of line: SpikeLine) -> CGRect {
        let (start, end) = endpoints(of: line)
        return CGRect(
            x: min(start.x, end.x), y: min(start.y, end.y),
            width: abs(start.x - end.x), height: abs(start.y - end.y)
        ).insetBy(dx: -1, dy: -1)
    }

    /// The lines that touch `clip`, as one path.
    public func linePath(clip: CGRect) -> CGPath {
        let path = CGMutablePath()
        for line in lines where bounds(of: line).intersects(clip) {
            let (start, end) = endpoints(of: line)
            path.move(to: start)
            path.addLine(to: end)
        }
        return path
    }

    /// The area that a set of boxes and the lines on them cover.
    public func area(of indices: Set<Int>) -> CGRect {
        var area = CGRect.null
        for index in indices {
            area = area.union(boxes[index].frame)
            for line in linesOfBox[index] {
                area = area.union(bounds(of: lines[line]))
            }
        }
        return area
    }

    public mutating func move(_ indices: Set<Int>, by delta: CGSize) {
        for index in indices {
            boxes[index].frame = boxes[index].frame.offsetBy(dx: delta.width, dy: delta.height)
        }
    }

    public mutating func rename(_ index: Int, to name: String) {
        boxes[index].name = name
    }

    /// The point on a box's edge on the way from its centre to another point.
    private static func edgePoint(of rect: CGRect, toward target: CGPoint) -> CGPoint {
        let dx = target.x - rect.midX
        let dy = target.y - rect.midY
        guard dx != 0 || dy != 0 else { return CGPoint(x: rect.midX, y: rect.midY) }
        // Dividing by zero gives infinity, which min() then ignores.
        let scale = min(rect.width / 2 / abs(dx), rect.height / 2 / abs(dy))
        return CGPoint(x: rect.midX + dx * scale, y: rect.midY + dy * scale)
    }
}
