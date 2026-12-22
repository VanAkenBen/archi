import AppKit

/// The canvas the spike chose (D-15): one AppKit view the size of the diagram, inside a scroll view.
/// It draws the whole diagram in its draw method, and only the area that changed. It handles the mouse,
/// shows the selection and the marquee in layers on top, edits a name in place with a text field,
/// and gives VoiceOver one element per box. CNV-01 replaces it with the real canvas.
final class DrawingCanvasView: NSView, NSTextFieldDelegate {
    let model: SpikeCanvasModel
    private let renderer = SceneRenderer()

    private enum Drag {
        case move(last: CGPoint)
        case marquee(start: CGPoint)
    }

    private let overlay: LayerHostView
    private let selectionLayer = CAShapeLayer()
    private let marqueeLayer = CAShapeLayer()
    private var drag: Drag?
    private var editor: NSTextField?
    private var editedBox: Int?
    private var boxElements: [BoxAccessibilityElement]?

    init(model: SpikeCanvasModel) {
        self.model = model
        let frame = CGRect(origin: .zero, size: model.scene.size)
        overlay = LayerHostView(frame: frame)
        super.init(frame: frame)
        wantsLayer = true
        addSubview(overlay)

        let accent = NSColor.controlAccentColor
        selectionLayer.fillColor = nil
        selectionLayer.strokeColor = accent.cgColor
        marqueeLayer.fillColor = accent.withAlphaComponent(0.15).cgColor
        marqueeLayer.strokeColor = accent.cgColor
        overlay.layer?.addSublayer(selectionLayer)
        overlay.layer?.addSublayer(marqueeLayer)
        updateOverlay()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not used")
    }

    override var isFlipped: Bool { true }
    override var acceptsFirstResponder: Bool { true }

    private var zoom: Double { Double(enclosingScrollView?.magnification ?? 1) }

    override func draw(_ dirtyRect: NSRect) {
        guard let context = NSGraphicsContext.current?.cgContext else { return }
        renderer.draw(model.scene, in: context, clip: dirtyRect)
    }

    /// The scroll view scrolled, zoomed or changed size.
    func viewportDidChange() {
        updateOverlay()
    }

    // MARK: Selecting and moving

    func select(_ boxes: Set<Int>) {
        model.selection = boxes
        updateOverlay()
    }

    func moveSelection(by delta: CGSize) {
        // The area covers where the boxes and their lines were and are.
        setNeedsDisplay(model.moveSelection(by: delta))
        updateOverlay()
    }

    override func mouseDown(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        let hit = model.scene.box(at: point)
        if event.clickCount == 2, let hit {
            beginEditing(hit)
            return
        }
        // Taking the keyboard back ends an edit in progress.
        window?.makeFirstResponder(self)
        if let hit {
            if !model.selection.contains(hit) {
                select([hit])
            }
            drag = .move(last: point)
        } else {
            select([])
            drag = .marquee(start: point)
        }
    }

    override func mouseDragged(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        switch drag {
        case .move(let last):
            moveSelection(by: CGSize(width: point.x - last.x, height: point.y - last.y))
            drag = .move(last: point)
        case .marquee(let start):
            let rect = CGRect(
                x: min(start.x, point.x), y: min(start.y, point.y),
                width: abs(point.x - start.x), height: abs(point.y - start.y)
            )
            marqueeLayer.path = CGPath(rect: rect, transform: nil)
            select(model.scene.boxes(in: rect))
        case nil:
            break
        }
    }

    override func mouseUp(with event: NSEvent) {
        marqueeLayer.path = nil
        drag = nil
    }

    /// The selection outline and its handles keep their size on screen at every zoom.
    private func updateOverlay() {
        let path = CGMutablePath()
        let handle = 6 / zoom
        for index in model.selection {
            let frame = model.scene.boxes[index].frame
            path.addRect(frame)
            for x in [frame.minX, frame.maxX] {
                for y in [frame.minY, frame.maxY] {
                    path.addRect(CGRect(x: x - handle / 2, y: y - handle / 2, width: handle, height: handle))
                }
            }
        }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        selectionLayer.path = path
        selectionLayer.lineWidth = 2 / zoom
        marqueeLayer.lineWidth = 1 / zoom
        CATransaction.commit()
    }

    // MARK: Editing a name in place

    /// Puts a text field over the box. It is a subview, so it is drawn at the current zoom.
    func beginEditing(_ index: Int) {
        endEditing(commit: true)
        let box = model.scene.boxes[index]
        let field = NSTextField(wrappingLabelWithString: box.name)
        field.isEditable = true
        field.font = SceneRenderer.font
        field.alignment = .center
        field.textColor = .black
        field.drawsBackground = true
        field.backgroundColor = NSColor(cgColor: SceneRenderer.fills[box.fill])
        field.frame = box.frame.insetBy(dx: 1, dy: 1)
        field.delegate = self
        field.setAccessibilityLabel("Name")
        addSubview(field)
        editor = field
        editedBox = index
        window?.makeFirstResponder(field)
    }

    func endEditing(commit: Bool) {
        guard let editor, let index = editedBox else { return }
        // Cleared first: removing the field ends its editing, which comes back here.
        self.editor = nil
        editedBox = nil
        if commit, editor.stringValue != model.scene.boxes[index].name {
            model.rename(index, to: editor.stringValue)
            setNeedsDisplay(model.scene.boxes[index].frame)
        }
        editor.removeFromSuperview()
        window?.makeFirstResponder(self)
    }

    func controlTextDidEndEditing(_ notification: Notification) {
        endEditing(commit: true)
    }

    func control(_ control: NSControl, textView: NSTextView, doCommandBy selector: Selector) -> Bool {
        guard selector == #selector(cancelOperation(_:)) else { return false }
        endEditing(commit: false)
        return true
    }

    // MARK: Accessibility

    override func isAccessibilityElement() -> Bool { true }
    override func accessibilityRole() -> NSAccessibility.Role? { .layoutArea }
    override func accessibilityLabel() -> String? { "Diagram" }

    override func accessibilityChildren() -> [Any]? {
        if boxElements == nil {
            boxElements = model.scene.boxes.indices.map { BoxAccessibilityElement(index: $0, canvas: self) }
        }
        return (boxElements ?? []) + (editor.map { [$0] } ?? [])
    }

    func screenFrame(ofBox index: Int) -> CGRect {
        guard let window else { return .zero }
        return window.convertToScreen(convert(model.scene.boxes[index].frame, to: nil))
    }
}
