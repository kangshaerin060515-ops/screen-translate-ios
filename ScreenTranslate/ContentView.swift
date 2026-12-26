import SwiftUI
import ReplayKit

struct ContentView: View {
    @State private var original = ""
    @State private var translated = "点下面按钮开始录屏翻译，然后切到要看的 App，字幕会更新到这里。切回来就能看译文。"
    @State private var source = "en"
    @State private var target = "zh-CN"
    private let defaults = UserDefaults(suiteName: "group.com.kang.screentranslate")
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    let langs = [("English", "en"), ("한국어", "ko"), ("日本語", "ja"), ("中文", "zh-CN")]

    var body: some View {
        VStack(spacing: 16) {
            Text("屏幕实时翻译").font(.title2.bold())
            HStack {
                Picker("源", selection: $source) { ForEach(langs, id: \.1) { Text($0.0).tag($0.1) } }
                Text("→")
                Picker("目标", selection: $target) { ForEach(langs, id: \.1) { Text($0.0).tag($0.1) } }
            }.pickerStyle(.menu)
            BroadcastPicker()
                .frame(width: 220, height: 54)
            Text("开始后选「屏幕翻译」这个扩展。iPhone 不允许字幕直接盖在别的 App 上，所以译文显示在这里；录屏时切回来查看。")
                .font(.caption).foregroundStyle(.secondary)
            VStack(alignment: .leading, spacing: 8) {
                Text(original).font(.headline)
                Text(translated).font(.title3.bold()).foregroundStyle(.green)
            }.frame(maxWidth: .infinity, alignment: .leading)
             .padding().background(.black.opacity(0.85), in: RoundedRectangle(cornerRadius: 16))
             .foregroundStyle(.white)
            Spacer()
        }.padding()
        .onChange(of: source) { defaults?.set(source, forKey: "sourceLang") }
        .onChange(of: target) { defaults?.set(target, forKey: "targetLang") }
        .onReceive(timer) { _ in
            original = defaults?.string(forKey: "original") ?? original
            translated = defaults?.string(forKey: "translated") ?? translated
        }
    }
}

struct BroadcastPicker: UIViewRepresentable {
    func makeUIView(context: Context) -> RPSystemBroadcastPickerView {
        let v = RPSystemBroadcastPickerView(frame: CGRect(x: 0, y: 0, width: 220, height: 54))
        v.preferredExtension = "com.kang.screentranslate.BroadcastExtension"
        v.showsMicrophoneButton = false
        return v
    }
    func updateUIView(_ uiView: RPSystemBroadcastPickerView, context: Context) {}
}
