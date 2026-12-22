import UIKit
import UniformTypeIdentifiers

/// Exports/imports the full board set as a single JSON file so a configured
/// board can be moved between test iPads without any backend.
@MainActor
enum BoardFileService {
    static let contentType: UTType = .json

    static func exportData(pages: [BoardPage]) -> Data? {
        try? JSONEncoder().encode(pages)
    }

    static func importData(_ data: Data) -> [BoardPage]? {
        try? JSONDecoder().decode([BoardPage].self, from: data)
    }

    /// Presents a share sheet to save the board file (Files, AirDrop, Mail...).
    static func share(exportData: Data, from sourceView: UIView?) {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("ChoiceBoard-boards.json")
        do {
            try exportData.write(to: url)
        } catch {
            return
        }
        let controller = UIActivityViewController(
            activityItems: [url],
            applicationActivities: nil
        )
        if let popover = controller.popoverPresentationController {
            popover.sourceView = sourceView
            popover.sourceRect = CGRect(x: sourceView?.bounds.midX ?? 0,
                                        y: sourceView?.bounds.midY ?? 0,
                                        width: 0, height: 0)
            popover.permittedArrowDirections = []
        }
        topViewController()?.present(controller, animated: true)
    }

    /// Presents a document picker to load a board file.
    static func importBoard(completion: @escaping ([BoardPage]) -> Void) {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [contentType])
        picker.allowsMultipleSelection = false
        picker.delegate = ImportPickerDelegate(onPick: { url in
            guard let data = try? Data(contentsOf: url) else { return }
            if let pages = importData(data) {
                completion(pages)
            }
        })
        topViewController()?.present(picker, animated: true)
    }

    private static func topViewController() -> UIViewController? {
        var vc = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)?
            .rootViewController
        while let presented = vc?.presentedViewController {
            vc = presented
        }
        return vc
    }
}

private final class ImportPickerDelegate: NSObject, UIDocumentPickerDelegate {
    private let onPick: (URL) -> Void

    init(onPick: @escaping (URL) -> Void) {
        self.onPick = onPick
        super.init()
    }

    func documentPicker(_ controller: UIDocumentPickerViewController,
                        didPickDocumentsAt urls: [URL]) {
        guard let url = urls.first else { return }
        // Security-scoped URLs need to be read while the picker is alive;
        // Data(contentsOf:) works synchronously here before dismissal.
        onPick(url)
    }
}