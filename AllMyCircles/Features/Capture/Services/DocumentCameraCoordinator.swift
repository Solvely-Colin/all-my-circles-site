import SwiftUI
import VisionKit

struct DocumentCameraCoordinator: UIViewControllerRepresentable {
    let onScanCompleted: @MainActor @Sendable (Data?) -> Void

    func makeUIViewController(context: Context) -> VNDocumentCameraViewController {
        let controller = VNDocumentCameraViewController()
        controller.delegate = context.coordinator
        return controller
    }

    func updateUIViewController(_ uiViewController: VNDocumentCameraViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onScanCompleted: onScanCompleted)
    }

    @MainActor
    final class Coordinator: NSObject, @preconcurrency VNDocumentCameraViewControllerDelegate {
        private let onScanCompleted: @MainActor @Sendable (Data?) -> Void

        init(onScanCompleted: @escaping @MainActor @Sendable (Data?) -> Void) {
            self.onScanCompleted = onScanCompleted
        }

        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan) {
            controller.dismiss(animated: true)

            guard scan.pageCount > 0 else {
                onScanCompleted(nil)
                return
            }

            let image = scan.imageOfPage(at: 0)
            let jpegData = image.jpegData(compressionQuality: 0.85)
            onScanCompleted(jpegData)
        }

        func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
            controller.dismiss(animated: true)
            onScanCompleted(nil)
        }

        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFailWithError error: Error) {
            controller.dismiss(animated: true)
            onScanCompleted(nil)
        }
    }
}
