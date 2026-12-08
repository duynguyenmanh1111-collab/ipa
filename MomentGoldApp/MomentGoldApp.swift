import SwiftUI
import UIKit
import Photos
import CoreImage
import CoreImage.CIFilterBuiltins

@main
struct MomentGoldApp: App {
    var body: some Scene {
        WindowGroup {
            MainView()
        }
    }
}

private enum CaptureKind {
    case photo
    case video
}

private enum PickerRoute: String, Identifiable {
    case cameraPhoto
    case cameraVideo
    case photoLibraryCover
    case photoLibraryBooth
    case photoLibraryBackground

    var id: String { rawValue }
}

private enum BoothStyle: String, CaseIterable, Identifiable {
    case portrait = "Chân dung"
    case film = "Phim analog"
    case glow = "Ánh sáng"
    case noir = "Đen trắng"

    var id: String { rawValue }

    var filterName: String {
        switch self {
        case .portrait: return "CIPhotoEffectTransfer"
        case .film: return "CIPhotoEffectInstant"
        case .glow: return "CISepiaTone"
        case .noir: return "CIPhotoEffectNoir"
        }
    }

    var symbol: String {
        switch self {
        case .portrait: return "face.smiling"
        case .film: return "film"
        case .glow: return "sun.max"
        case .noir: return "circle.lefthalf.filled"
        }
    }
}

private struct ProfileBadge: Identifiable {
    let title: String
    let symbol: String
    let tint: Color

    var id: String { title }
}

struct MainView: View {
    @State private var activePicker: PickerRoute?
    @State private var boothInput: UIImage?
    @State private var boothResult: UIImage?
    @State private var coverImage: UIImage?
    @State private var appBackgroundImage: UIImage?
    @State private var message: String?
    @State private var selectedTab = 0
    @AppStorage("appBackgroundFilename") private var appBackgroundFilename = ""
    @AppStorage("selectedAppIcon") private var selectedAppIcon = "default"

    private let badges = [
        ProfileBadge(title: "Gold member", symbol: "crown.fill", tint: Color.yellow),
        ProfileBadge(title: "Nhà sáng tạo", symbol: "sparkles", tint: Color.purple),
        ProfileBadge(title: "Huy hiệu demo", symbol: "checkmark.seal.fill", tint: Color.blue)
    ]

    var body: some View {
        TabView(selection: $selectedTab) {
            homeTab
                .tabItem { Label("Khoảnh khắc", systemImage: "square.grid.2x2.fill") }
                .tag(0)

            boothTab
                .tabItem { Label("Photobooth", systemImage: "camera.filters") }
                .tag(1)

            profileTab
                .tabItem { Label("Hồ sơ", systemImage: "person.crop.circle.fill") }
                .tag(2)
        }
        .tint(Color(red: 0.79, green: 0.56, blue: 0.16))
        .sheet(item: $activePicker) { route in
            switch route {
            case .cameraPhoto:
                DeviceMediaPicker(source: .camera, kind: .photo, onPhoto: receiveCameraPhoto, onVideo: receiveVideo)
                    .ignoresSafeArea()
            case .cameraVideo:
                DeviceMediaPicker(source: .camera, kind: .video, onPhoto: receiveCameraPhoto, onVideo: receiveVideo)
                    .ignoresSafeArea()
            case .photoLibraryCover:
                DeviceMediaPicker(source: .photoLibrary, kind: .photo, onPhoto: receiveCoverPhoto, onVideo: receiveVideo)
                    .ignoresSafeArea()
            case .photoLibraryBooth:
                DeviceMediaPicker(source: .photoLibrary, kind: .photo, onPhoto: receiveBoothPhoto, onVideo: receiveVideo)
                    .ignoresSafeArea()
            case .photoLibraryBackground:
                DeviceMediaPicker(source: .photoLibrary, kind: .photo, onPhoto: saveBackground, onVideo: receiveVideo)
                    .ignoresSafeArea()
            }
        }
        .onAppear(perform: loadSavedBackground)
        .alert("Thông báo", isPresented: Binding(
            get: { message != nil },
            set: { if !$0 { message = nil } }
        )) {
            Button("Đóng", role: .cancel) {}
        } message: {
            Text(message ?? "")
        }
    }

    private var homeTab: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    header
                    coverCard

                    Text("Chia sẻ khoảnh khắc")
                        .font(.title2.bold())

                    HStack(spacing: 12) {
                        actionCard(
                            title: "Quay video",
                            subtitle: "Tối đa 60 giây · có âm thanh",
                            symbol: "video.fill",
                            color: Color(red: 0.82, green: 0.57, blue: 0.17)
                        ) {
                            openCamera(for: .video)
                        }

                        actionCard(
                            title: "Chụp ảnh",
                            subtitle: "Ghi lại ngay",
                            symbol: "camera.fill",
                            color: Color(red: 0.42, green: 0.36, blue: 0.75)
                        ) {
                            openCamera(for: .photo)
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Label("Không gian riêng của bạn", systemImage: "lock.fill")
                            .font(.headline)
                        Text("Bản mẫu hiện lưu ảnh/video vào thư viện trên thiết bị. Chưa có đăng nhập hoặc chia sẻ lên máy chủ.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 18))
                }
                .padding()
            }
            .background { appBackground }
            .navigationTitle("Moment Gold")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(Color(red: 0.91, green: 0.79, blue: 0.50))
                Image(systemName: "person.fill")
                    .font(.title2)
                    .foregroundStyle(.white)
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 18))
                    .foregroundStyle(.blue)
                    .background(.white, in: Circle())
                    .offset(x: 22, y: 22)
            }
            .frame(width: 56, height: 56)

            VStack(alignment: .leading, spacing: 3) {
                Text("Xin chào!")
                    .font(.title2.bold())
                Text("Dấu xác nhận hiển thị chỉ là minh họa")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "crown.fill")
                .font(.title2)
                .foregroundStyle(Color(red: 0.79, green: 0.56, blue: 0.16))
        }
    }

    private var coverCard: some View {
        ZStack(alignment: .bottomLeading) {
            if let coverImage {
                Image(uiImage: coverImage)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 190)
                    .clipped()
            } else {
                LinearGradient(
                    colors: [Color(red: 0.38, green: 0.30, blue: 0.19), Color(red: 0.83, green: 0.67, blue: 0.35)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .overlay {
                    Image(systemName: "sparkles")
                        .font(.system(size: 62))
                        .foregroundStyle(.white.opacity(0.35))
                        .offset(x: 92, y: -18)
                }
            }

            LinearGradient(colors: [.clear, .black.opacity(0.65)], startPoint: .center, endPoint: .bottom)
            VStack(alignment: .leading, spacing: 4) {
                Text("BÌA HỒ SƠ")
                    .font(.caption.bold())
                    .tracking(1.3)
                Text("Những ngày đáng nhớ")
                    .font(.title3.bold())
            }
            .foregroundStyle(.white)
            .padding(16)
        }
        .frame(height: 190)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .overlay(alignment: .topTrailing) {
            Button {
                activePicker = .photoLibraryCover
            } label: {
                Image(systemName: "pencil")
                    .font(.subheadline.bold())
                    .foregroundStyle(.primary)
                    .padding(11)
                    .background(.regularMaterial, in: Circle())
            }
            .padding(12)
            .accessibilityLabel("Chọn ảnh bìa")
        }
    }

    private var boothTab: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Photobooth sáng tạo")
                            .font(.title2.bold())
                        Text("Chọn ảnh và thử các hiệu ứng chân dung chạy ngay trên thiết bị.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    Group {
                        if let boothResult {
                            Image(uiImage: boothResult)
                                .resizable()
                                .scaledToFit()
                        } else if let boothInput {
                            Image(uiImage: boothInput)
                                .resizable()
                                .scaledToFit()
                        } else {
                            VStack(spacing: 12) {
                                Image(systemName: "camera.macro")
                                    .font(.system(size: 48))
                                Text("Chọn ảnh để bắt đầu")
                            }
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
                            .frame(height: 300)
                            .background(Color(.secondarySystemGroupedBackground))
                        }
                    }
                    .frame(maxHeight: 360)
                    .clipShape(RoundedRectangle(cornerRadius: 22))

                    Button {
                        activePicker = .photoLibraryBooth
                    } label: {
                        Label("Chọn ảnh", systemImage: "photo.on.rectangle")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        ForEach(BoothStyle.allCases) { style in
                            Button {
                                apply(style)
                            } label: {
                                Label(style.rawValue, systemImage: style.symbol)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                            }
                            .buttonStyle(.bordered)
                            .disabled(boothInput == nil)
                        }
                    }

                    if boothResult != nil {
                        Button {
                            savePhoto(boothResult)
                        } label: {
                            Label("Lưu ảnh hiệu ứng", systemImage: "square.and.arrow.down")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                    }

                    Text("Đây là photobooth hiệu ứng mẫu trên máy, chưa kết nối dịch vụ AI tạo ảnh.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding()
            }
            .background { appBackground }
            .navigationTitle("Photobooth")
        }
    }

    private var profileTab: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    ZStack(alignment: .bottomTrailing) {
                        Circle()
                            .fill(Color(red: 0.91, green: 0.79, blue: 0.50))
                            .frame(width: 104, height: 104)
                            .overlay {
                                Image(systemName: "person.fill")
                                    .font(.system(size: 46))
                                    .foregroundStyle(.white)
                            }
                        Image(systemName: "checkmark.seal.fill")
                            .font(.title)
                            .foregroundStyle(.blue)
                            .background(.white, in: Circle())
                    }
                    .padding(.top, 16)

                    VStack(spacing: 5) {
                        HStack(spacing: 6) {
                            Text("Người dùng")
                                .font(.title2.bold())
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundStyle(.blue)
                        }
                        Text("Hồ sơ mẫu · dấu xác nhận minh họa")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Huy hiệu")
                            .font(.headline)
                        ForEach(badges) { badge in
                            HStack(spacing: 12) {
                                Image(systemName: badge.symbol)
                                    .font(.title3)
                                    .foregroundStyle(badge.tint)
                                    .frame(width: 36)
                                Text(badge.title)
                                    .font(.subheadline.weight(.medium))
                                Spacer()
                                Text("MẪU")
                                    .font(.caption2.bold())
                                    .foregroundStyle(.secondary)
                            }
                            .padding(12)
                            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    customizationSection
                }
                .padding()
            }
            .background { appBackground }
            .navigationTitle("Hồ sơ")
        }
    }

    private var customizationSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Tùy chỉnh ứng dụng")
                .font(.headline)

            Button {
                activePicker = .photoLibraryBackground
            } label: {
                Label("Chọn ảnh nền từ thư viện", systemImage: "photo.fill")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.bordered)

            Button(action: clearBackground) {
                Label("Dùng nền mặc định", systemImage: "arrow.counterclockwise")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.bordered)

            Text("Icon ứng dụng")
                .font(.subheadline.weight(.semibold))

            HStack(spacing: 10) {
                appIconButton(title: "Vàng", color: Color(red: 0.76, green: 0.53, blue: 0.18), iconName: nil)
                appIconButton(title: "Xanh", color: Color(red: 0.16, green: 0.52, blue: 0.76), iconName: "AppIconBlue")
                appIconButton(title: "Hồng", color: Color(red: 0.82, green: 0.36, blue: 0.51), iconName: "AppIconRose")
            }

            Text("Tên dưới icon iPhone được chọn lúc tạo IPA trong GitHub Actions.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18))
    }

    private var appBackground: some View {
        GeometryReader { proxy in
            ZStack {
                if let appBackgroundImage {
                    Image(uiImage: appBackgroundImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: proxy.size.width, height: proxy.size.height)
                        .clipped()
                    Color.white.opacity(0.76)
                } else {
                    Color(red: 0.97, green: 0.96, blue: 0.93)
                }
            }
        }
        .ignoresSafeArea()
    }

    private func actionCard(
        title: String,
        subtitle: String,
        symbol: String,
        color: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: symbol)
                    .font(.title2)
                    .foregroundStyle(color)
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, minHeight: 118, alignment: .leading)
            .padding(14)
            .background(.white, in: RoundedRectangle(cornerRadius: 20))
        }
        .buttonStyle(.plain)
    }

    private func appIconButton(title: String, color: Color, iconName: String?) -> some View {
        Button {
            setAppIcon(iconName)
        } label: {
            VStack(spacing: 8) {
                Image(systemName: "camera.fill")
                    .font(.title2)
                    .foregroundStyle(.white)
                    .frame(width: 48, height: 48)
                    .background(color, in: RoundedRectangle(cornerRadius: 14))
                Text(title)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.primary)
            }
            .frame(maxWidth: .infinity)
            .padding(10)
            .background(.white.opacity(0.75), in: RoundedRectangle(cornerRadius: 14))
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .stroke(selectedAppIcon == (iconName ?? "default") ? color : .clear, lineWidth: 2)
            }
        }
        .buttonStyle(.plain)
    }

    private func openCamera(for kind: CaptureKind) {
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
            message = "Thiết bị hiện tại không có camera."
            return
        }
        activePicker = kind == .video ? .cameraVideo : .cameraPhoto
    }

    private func receiveCameraPhoto(_ image: UIImage) {
        boothInput = image
        boothResult = nil
        savePhoto(image)
    }

    private func receiveCoverPhoto(_ image: UIImage) {
        coverImage = image
    }

    private func receiveBoothPhoto(_ image: UIImage) {
        boothInput = image
        boothResult = nil
    }

    private func saveBackground(_ image: UIImage) {
        guard let data = image.jpegData(compressionQuality: 0.85),
              let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?
                .appendingPathComponent("moment-gold-background.jpg") else {
            message = "Không thể chuẩn bị ảnh nền để lưu."
            return
        }

        do {
            try data.write(to: url, options: .atomic)
            appBackgroundFilename = url.lastPathComponent
            appBackgroundImage = image
            message = "Đã cập nhật ảnh nền."
        } catch {
            message = "Không lưu được ảnh nền: \(error.localizedDescription)"
        }
    }

    private func loadSavedBackground() {
        guard !appBackgroundFilename.isEmpty else { return }
        guard let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?
            .appendingPathComponent(appBackgroundFilename),
              let image = UIImage(contentsOfFile: url.path) else {
            message = "Không tìm thấy ảnh nền đã lưu. Hãy chọn lại ảnh."
            appBackgroundFilename = ""
            return
        }
        appBackgroundImage = image
    }

    private func clearBackground() {
        if !appBackgroundFilename.isEmpty,
           let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?
            .appendingPathComponent(appBackgroundFilename) {
            do {
                if FileManager.default.fileExists(atPath: url.path) {
                    try FileManager.default.removeItem(at: url)
                }
            } catch {
                message = "Không xóa được ảnh nền đã lưu: \(error.localizedDescription)"
                return
            }
        }
        appBackgroundFilename = ""
        appBackgroundImage = nil
        message = "Đã khôi phục nền mặc định."
    }

    private func setAppIcon(_ name: String?) {
        guard UIApplication.shared.supportsAlternateIcons else {
            message = "Thiết bị này không hỗ trợ đổi icon ứng dụng."
            return
        }

        UIApplication.shared.setAlternateIconName(name) { error in
            DispatchQueue.main.async {
                if let error {
                    message = "Không đổi được icon: \(error.localizedDescription)"
                    return
                }
                selectedAppIcon = name ?? "default"
                message = "Đã đổi icon ứng dụng."
            }
        }
    }

    private func receiveVideo(_ url: URL) {
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            guard status == .authorized || status == .limited else {
                DispatchQueue.main.async {
                    message = "Cần cấp quyền thêm video vào thư viện Ảnh."
                }
                return
            }

            PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: url)
            } completionHandler: { success, error in
                DispatchQueue.main.async {
                    message = success
                        ? "Đã lưu video (tối đa 60 giây, có âm thanh) vào thư viện Ảnh."
                        : "Không lưu được video: \(error?.localizedDescription ?? "lỗi không xác định")"
                }
            }
        }
    }

    private func savePhoto(_ image: UIImage?) {
        guard let image else { return }
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            guard status == .authorized || status == .limited else {
                DispatchQueue.main.async {
                    message = "Cần cấp quyền thêm ảnh vào thư viện Ảnh."
                }
                return
            }
            PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            } completionHandler: { success, error in
                DispatchQueue.main.async {
                    message = success
                        ? "Đã lưu ảnh vào thư viện Ảnh."
                        : "Không lưu được ảnh: \(error?.localizedDescription ?? "lỗi không xác định")"
                }
            }
        }
    }

    private func apply(_ style: BoothStyle) {
        guard let image = boothInput, let input = CIImage(image: image),
              let filter = CIFilter(name: style.filterName) else {
            message = "Không thể áp dụng hiệu ứng cho ảnh này."
            return
        }

        filter.setValue(input, forKey: kCIInputImageKey)
        if style == .glow {
            filter.setValue(0.35, forKey: kCIInputIntensityKey)
        }
        guard let output = filter.outputImage,
              let cgImage = CIContext().createCGImage(output, from: output.extent) else {
            message = "Không thể xử lý ảnh."
            return
        }
        boothResult = UIImage(cgImage: cgImage, scale: image.scale, orientation: image.imageOrientation)
    }
}

private struct DeviceMediaPicker: UIViewControllerRepresentable {
    let source: UIImagePickerController.SourceType
    let kind: CaptureKind
    let onPhoto: (UIImage) -> Void
    let onVideo: (URL) -> Void
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = source
        picker.delegate = context.coordinator
        if source == .camera {
            picker.cameraCaptureMode = kind == .video ? .video : .photo
            picker.mediaTypes = [kind == .video ? "public.movie" : "public.image"]
            if kind == .video {
                picker.videoMaximumDuration = 60
                picker.videoQuality = .typeHigh
            }
        } else {
            picker.mediaTypes = ["public.image"]
        }
        return picker
    }

    func updateUIViewController(_ controller: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onPhoto: onPhoto, onVideo: onVideo, dismiss: dismiss)
    }

    final class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let onPhoto: (UIImage) -> Void
        let onVideo: (URL) -> Void
        let dismiss: DismissAction

        init(onPhoto: @escaping (UIImage) -> Void, onVideo: @escaping (URL) -> Void, dismiss: DismissAction) {
            self.onPhoto = onPhoto
            self.onVideo = onVideo
            self.dismiss = dismiss
        }

        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
        ) {
            if let image = info[.originalImage] as? UIImage {
                onPhoto(image)
            } else if let url = info[.mediaURL] as? URL {
                onVideo(url)
            }
            dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            dismiss()
        }
    }
}
