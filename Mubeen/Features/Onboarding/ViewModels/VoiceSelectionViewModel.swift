import Foundation
import Observation

@MainActor
@Observable
final class VoiceSelectionViewModel {
    // فاضي = ما اختار للحين، فيطلع الكارد
    var selectedVoice: VoiceChoice?

    func choose(_ voice: VoiceChoice) {
        selectedVoice = voice
        // لما تجهز الأصوات، نستخدم الاختيار من هنا
    }
}
