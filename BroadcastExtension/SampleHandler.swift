import ReplayKit
import Vision
import CoreImage

class SampleHandler: RPBroadcastSampleHandler {
    private var lastRun = Date.distantPast
    private var lastText = ""
    private let defaults = UserDefaults(suiteName: "group.com.kang.screentranslate")

    override func processSampleBuffer(_ sampleBuffer: CMSampleBuffer, with sampleBufferType: RPSampleBufferType) {
        guard sampleBufferType == .video else { return }
        let now = Date()
        guard now.timeIntervalSince(lastRun) > 2.5 else { return }
        lastRun = now
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }

        let request = VNRecognizeTextRequest { [weak self] req, _ in
            guard let self, let obs = req.results as? [VNRecognizedTextObservation] else { return }
            let lines = obs.compactMap { $0.topCandidates(1).first?.string }
                .filter { $0.count > 2 }
            let text = Array(lines.sorted { $0.count > $1.count }.prefix(4)).joined(separator: " ")
            guard !text.isEmpty, text != self.lastText else { return }
            self.lastText = text
            self.defaults?.set(text, forKey: "original")
            self.translate(text)
        }
        request.recognitionLevel = .accurate
        request.recognitionLanguages = ["en-US", "ko-KR", "ja-JP", "zh-Hans"]
        request.usesLanguageCorrection = true
        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, options: [:])
        try? handler.perform([request])
    }

    private func translate(_ text: String) {
        let src = defaults?.string(forKey: "sourceLang") ?? "en"
        let dst = defaults?.string(forKey: "targetLang") ?? "zh-CN"
        guard src != dst else { defaults?.set(text, forKey: "translated"); return }
        var comps = URLComponents(string: "https://api.mymemory.translated.net/get")!
        comps.queryItems = [URLQueryItem(name: "q", value: String(text.prefix(450))),
                            URLQueryItem(name: "langpair", value: "\(src)|\(dst)")]
        URLSession.shared.dataTask(with: comps.url!) { [weak self] data, _, _ in
            guard let data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let resp = json["responseData"] as? [String: Any],
                  let out = resp["translatedText"] as? String else { return }
            self?.defaults?.set(out, forKey: "translated")
            self?.defaults?.set(Date().timeIntervalSince1970, forKey: "updatedAt")
        }.resume()
    }
}
