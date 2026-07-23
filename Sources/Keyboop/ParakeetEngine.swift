import Foundation

/// Intel-сборка: FluidAudio (Parakeet · CoreML · Apple Neural Engine) недоступен на x86_64,
/// поэтому движок Parakeet заглушён. Голосовой набор работает через whisper.cpp (см. VoiceController).
/// Публичный API сохранён 1:1, чтобы остальной код собирался без изменений: модель всегда «не
/// установлена», транскрипция и скачивание — no-op. UI просто не предложит Parakeet.
final class ParakeetEngine {
    static let shared = ParakeetEngine()
    private(set) var ready = false

    static var modelDir: URL { FileManager.default.temporaryDirectory.appendingPathComponent("parakeet-unavailable") }
    /// На Intel модель Parakeet не поддерживается — всегда false, весь голос идёт через whisper.
    static var modelInstalled: Bool { false }

    func loadIfNeeded() async -> Bool {
        kbLog("parakeet: недоступен на Intel (x86_64) — используйте whisper")
        return false
    }

    func transcribe(samples: [Float]) async -> String { "" }

    func download(progress: @escaping (Double) -> Void) async -> Bool {
        kbLog("parakeet: скачивание недоступно на Intel (x86_64)")
        return false
    }

    @discardableResult
    func deleteModel() -> Bool { true }
}
