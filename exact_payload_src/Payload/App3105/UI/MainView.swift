import SwiftUI

struct PatchFeature: Identifiable {
    let id: String
    let name: String
    let filename: String
    let sizeText: String
    let accentHex: String
    let icon: String
}

struct MainView: View {
    @ObservedObject private var logger = Logger.shared
    @State private var selectedTab: Int = 0
    @State private var enabledStates: [String: Bool] = [
        "AIM_BODY_70_ATEN": false,
        "AIM_ATEN": false,
        "AIMBODY_70": false,
        "AIMDRAG_FIX": false,
        "AIMLOCK_ATEN": false,
        "CHAMS_7_MAU": false,
        "CHAMS_HONG": false
    ]
    @State private var statusBanner: String = "Sẵn sàng"

    private let features: [PatchFeature] = [
        PatchFeature(id: "AIM_BODY_70_ATEN", name: "AIM BODY 70- x ATEN FFVN", filename: "AIM BODY 70- x ATEN FFVN.3105", sizeText: "48 KB", accentHex: "2ED5B8", icon: "scope"),
        PatchFeature(id: "AIM_ATEN", name: "AIM x ATEN FFVN", filename: "AIM x ATEN FFVN.3105", sizeText: "48 KB", accentHex: "38BDF8", icon: "target"),
        PatchFeature(id: "AIMBODY_70", name: "AIMBODY 70- FFVN", filename: "AIMBODY 70- FFVN.3105", sizeText: "48 KB", accentHex: "818CF8", icon: "figure.stand"),
        PatchFeature(id: "AIMDRAG_FIX", name: "AIMDRAG FIX FFVN", filename: "AIMDRAG FIX FFVN.3105", sizeText: "48 KB", accentHex: "FBBF24", icon: "hand.draw.fill"),
        PatchFeature(id: "AIMLOCK_ATEN", name: "AIMLOCK x ATEN FFVN", filename: "AIMLOCK x ATEN FFVN.3105", sizeText: "48 KB", accentHex: "F87171", icon: "lock.fill"),
        PatchFeature(id: "CHAMS_7_MAU", name: "CHAMS 7 MÀU FFVN", filename: "CHAMS 7 MÀU FFVN.3105", sizeText: "1.7 MB", accentHex: "A78BFA", icon: "paintpalette.fill"),
        PatchFeature(id: "CHAMS_HONG", name: "CHAMS HỒNG FFVN", filename: "CHAMS HỒNG FFVN.3105", sizeText: "387 KB", accentHex: "F472B6", icon: "sparkles")
    ]

    private func documentsPatchesDir() -> URL? {
        guard let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return nil
        }
        let dir = docs.appendingPathComponent("ActivePatches", isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    private func bundledPatchURL(for filename: String) -> URL? {
        let base = (filename as NSString).deletingPathExtension
        let ext = (filename as NSString).pathExtension
        if let url = Bundle.main.url(forResource: base, withExtension: ext, subdirectory: "PreloadedPatches") {
            return url
        }
        return Bundle.main.resourceURL?.appendingPathComponent("PreloadedPatches").appendingPathComponent(filename)
    }

    private func togglePatch(_ item: PatchFeature, isOn: Bool) {
        enabledStates[item.id] = isOn
        guard let destDir = documentsPatchesDir() else {
            statusBanner = "Không mở được thư mục Documents"
            logger.log("[Lỗi] Không mở được thư mục Documents")
            return
        }
        let destURL = destDir.appendingPathComponent(item.filename)
        if isOn {
            if let srcURL = bundledPatchURL(for: item.filename),
               FileManager.default.fileExists(atPath: srcURL.path) {
                do {
                    if FileManager.default.fileExists(atPath: destURL.path) {
                        try FileManager.default.removeItem(at: destURL)
                    }
                    try FileManager.default.copyItem(at: srcURL, to: destURL)
                    statusBanner = "Đã bật: \(item.name)"
                    logger.log("[BẬT] Đã nạp \(item.filename) vào ActivePatches")
                } catch {
                    statusBanner = "Lỗi nạp \(item.name)"
                    logger.log("[Lỗi] \(error.localizedDescription)")
                }
            } else {
                statusBanner = "Không tìm thấy gói \(item.filename) trong app"
                logger.log("[Cảnh báo] Thiếu file \(item.filename) trong PreloadedPatches")
            }
        } else {
            do {
                if FileManager.default.fileExists(atPath: destURL.path) {
                    try FileManager.default.removeItem(at: destURL)
                }
                statusBanner = "Đã tắt: \(item.name)"
                logger.log("[TẮT] Đã gỡ \(item.filename) khỏi ActivePatches")
            } catch {
                statusBanner = "Lỗi gỡ \(item.name)"
                logger.log("[Lỗi] \(error.localizedDescription)")
            }
        }
    }

    private func activeCount() -> Int {
        enabledStates.values.filter { $0 }.count
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            // Tab 1: Trang chủ (trống)
            ZStack {
                Color(hex: "0A0E17")
                    .ignoresSafeArea()
            }
            .tabItem {
                Image(systemName: "house.fill")
                Text("Trang chủ")
            }
            .tag(0)

            // Tab 2: Chức năng (7 gói AIM/CHAMS bật/tắt)
            NavigationView {
                ZStack {
                    Color(hex: "0A0E17")
                        .ignoresSafeArea()

                    ScrollView {
                        VStack(spacing: 12) {
                            HStack {
                                Text(statusBanner)
                                    .font(.caption.weight(.medium))
                                    .foregroundColor(.white.opacity(0.75))
                                    .lineLimit(1)
                                Spacer()
                                Text("\(activeCount())/\(features.count) đang bật")
                                    .font(.caption2.monospacedDigit().weight(.semibold))
                                    .foregroundColor(Color(hex: "2ED5B8"))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color(hex: "2ED5B8").opacity(0.14))
                                    .clipShape(Capsule())
                            }
                            .padding(.horizontal, 4)
                            .padding(.bottom, 2)

                            ForEach(features) { item in
                                let isOn = Binding<Bool>(
                                    get: { enabledStates[item.id] ?? false },
                                    set: { newValue in
                                        togglePatch(item, isOn: newValue)
                                    }
                                )

                                HStack(spacing: 14) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .fill(Color(hex: item.accentHex).opacity(0.16))
                                            .frame(width: 44, height: 44)
                                        Image(systemName: item.icon)
                                            .font(.system(size: 18, weight: .semibold))
                                            .foregroundColor(Color(hex: item.accentHex))
                                    }

                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(item.name)
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundColor(.white)
                                            .lineLimit(1)
                                        Text("\(item.filename) · \(item.sizeText)")
                                            .font(.caption2)
                                            .foregroundColor(.white.opacity(0.55))
                                            .lineLimit(1)
                                    }

                                    Spacer(minLength: 8)

                                    Toggle("", isOn: isOn)
                                        .labelsHidden()
                                        .tint(Color(hex: item.accentHex))
                                }
                                .padding(14)
                                .background(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .fill(Color(hex: "141A28"))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                                .stroke(
                                                    (enabledStates[item.id] ?? false)
                                                        ? Color(hex: item.accentHex).opacity(0.55)
                                                        : Color.white.opacity(0.07),
                                                    lineWidth: 1
                                                )
                                        )
                                )
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                    }
                }
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .principal) {
                        Text("Chức năng")
                            .font(.headline.weight(.semibold))
                            .foregroundColor(.white)
                    }
                }
            }
            .navigationViewStyle(StackNavigationViewStyle())
            .tabItem {
                Image(systemName: "slider.horizontal.3")
                Text("Chức năng")
            }
            .tag(1)
        }
        .accentColor(Color(hex: "2ED5B8"))
        .preferredColorScheme(.dark)
    }
}
