import AppKit

/// Intel-сборка: Sparkle.framework не встраивается (ad-hoc подпись, без нотаризации и appcast),
/// поэтому автообновления отключены. Публичный API сохранён 1:1 — все методы no-op. Обновляться
/// нужно вручную: пересобрать из исходников. «Проверить сейчас» просто покажет сообщение.
final class UpdaterController: NSObject {
    static let shared = UpdaterController()

    private(set) var pendingVersion = ""
    var onUpdateReady: ((String) -> Void)?

    func start() { kbLog("updater: отключён в Intel-сборке (без Sparkle)") }

    /// Тумблер «Проверять обновления» — в Intel-сборке не активен, всегда false.
    var automaticChecks: Bool {
        get { false }
        set { _ = newValue }
    }

    func checkNow() {
        let a = NSAlert()
        a.messageText = "Автообновления недоступны"
        a.informativeText = "Эта Intel-сборка собрана из исходников без Sparkle. "
            + "Чтобы обновиться — пересоберите проект заново."
        a.runModal()
    }

    func installPendingNow() {}
    func enableSilentAndInstall() {}
}
