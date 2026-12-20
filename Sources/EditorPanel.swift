import AppKit
import Combine
import SwiftUI

/// Плавающая стеклянная панель, которая не активирует наше приложение: исходное окно
/// (Telegram и т. п.) остаётся активным, и ⌘V потом попадёт куда нужно.
final class EditorPanel: NSPanel {
    override var canBecomeKey: Bool { true }


    private let model: EditorModel
    private var host: NSHostingController<AnyView>!
    private var changes: AnyCancellable?
    /// Верхний край стекла: он стоит на месте, а окно растёт вниз во время стрима.
    private var anchorTop: CGFloat = 0
    private var screenFrame: NSRect = .zero

    static let width: CGFloat = 460
    /// Прозрачные поля вокруг стекла под собственную тень. Системная тень окна считается
    /// по прямоугольнику с системным скруглением и даёт второй контур вокруг стекла.
    static let margin: CGFloat = 28

    init(model: EditorModel) {
        self.model = model
        // без рамки и заголовка: форму, стекло и тень рисует сам SwiftUI-контент
        super.init(contentRect: .zero, styleMask: [.nonactivatingPanel, .borderless],
                   backing: .buffered, defer: false)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        isMovableByWindowBackground = true
        level = .floating
        hidesOnDeactivate = false
        isReleasedWhenClosed = false
        animationBehavior = .utilityWindow // мягкое появление вместо мгновенного
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]

        host = NSHostingController(rootView: AnyView(EditorView(model: model)))
        host.sizingOptions = []
        host.safeAreaRegions = []
        contentViewController = host
        // фон хост-вью прозрачный: видна только стеклянная форма, без прямоугольной подложки
        host.view.wantsLayer = true
        host.view.layer?.backgroundColor = .clear
        // SwiftUI-содержимое растёт во время стрима — подгоняем окно, держа якорный край на месте
        changes = model.objectWillChange.sink { [weak self] _ in
            DispatchQueue.main.async { self?.fit() }
        }
        NotificationCenter.default.addObserver(forName: NSWindow.didMoveNotification, object: self,
                                               queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.followMove() }
        }
    }

    /// Окно встаёт по центру экрана, где `target` — строка с текстовым курсором (если приложение
    /// её отдаёт) или точка мыши. Раньше окно цеплялось к строке, но рамки от приложений бывают
    /// странными, и оно всплывало где попало.
    func show(at target: NSRect) {
        let probe = NSPoint(x: target.midX, y: target.midY)
        let screen = NSScreen.screens.first { $0.frame.contains(probe) } ?? NSScreen.main!
        center(on: screen)
        makeKeyAndOrderFront(nil)
    }

    /// По центру экрана. Верхний край стекла фиксируем так, чтобы по центру встало окно текущей
    /// высоты, — при стриме оно растёт вниз, а не дёргается в обе стороны.
    private func center(on screen: NSScreen) {
        screenFrame = screen.visibleFrame
        updateMaxResultHeight()
        let m = Self.margin
        let glass = host.sizeThatFits(in: NSSize(width: Self.width + 2 * m, height: 10_000)).height - 2 * m
        // сдвиг окна шлёт didMove и переписывает якорь — поэтому якорь ставим после
        setFrameOrigin(NSPoint(x: screenFrame.midX - Self.width / 2 - m, y: frame.minY))
        anchorTop = screenFrame.midY + min(glass, screenFrame.height - 16) / 2
        fit()
    }

    /// Окно двигают за свободное место — дальше оно растёт от нового положения, а не прыгает назад.
    private func followMove() {
        anchorTop = frame.maxY - Self.margin
        if let s = screen {
            screenFrame = s.visibleFrame
            // На меньшем дисплее результат должен стать прокручиваемым, а не обрезать кнопки окна.
            updateMaxResultHeight()
        }
    }

    /// Высота стекла ограничена экраном; текст прокручивается над закреплёнными действиями.
    private func updateMaxResultHeight() {
        let height = max(180, min(680, screenFrame.height - 16))
        if model.maxResultHeight != height { model.maxResultHeight = height }
    }

    /// Как системное «Окно → Переместить → По центру» (Fn+Control+C): к нашей панели без
    /// заголовка системная команда не применяется, поэтому ловим сочетание сами.
    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        let mods = event.modifierFlags.intersection([.command, .control, .option, .shift])
        if mods == .control, event.charactersIgnoringModifiers?.lowercased() == "c" {
            center(on: screen ?? NSScreen.main!)
            return true
        }
        return super.performKeyEquivalent(with: event)
    }

    private func fit() {
        guard host != nil else { return }
        let m = Self.margin
        let size = host.sizeThatFits(in: NSSize(width: Self.width + 2 * m, height: 10_000))
        let h = min(size.height, screenFrame.height - 16 + 2 * m)
        // якорь задаёт край стекла, а у окна вокруг стекла ещё поля под тень
        var top = anchorTop + m
        // не влезает — сдвигаем внутрь экрана, а не обрезаем (раньше срезались кнопки)
        top = min(max(top, screenFrame.minY + 8 + h - m), screenFrame.maxY - 8 + m)
        let frame = NSRect(x: self.frame.minX, y: top - h, width: size.width, height: h)
        if frame != self.frame { setFrame(frame, display: true) }
    }
}
