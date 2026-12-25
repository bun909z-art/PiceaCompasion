import SwiftUI

@main
struct PiceaCompanionApp: App {
    @StateObject private var model = AppModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(model)
        }
    }
}

@MainActor
final class AppModel: ObservableObject {
    @Published var selectedTab: AppTab = .devices
    @Published var isSignedIn = false
    @Published var accountName = ""
    @Published var serverURL = "https://your-server.example"
    @Published var selectedDevice: DeviceSummary?
    @Published var lastError: String?
    let ble = BLEManager()
    let api = APIClient()

    init() {
        api.baseURL = serverURL
    }

    func signIn(username: String, password: String) async {
        do {
            let response = try await api.signIn(username: username, password: password)
            isSignedIn = true
            accountName = response.displayName ?? username
            lastError = nil
        } catch {
            lastError = error.localizedDescription
        }
    }

    func signOut() {
        api.clearSession()
        isSignedIn = false
        accountName = ""
    }
}

enum AppTab: Hashable {
    case devices, dashboard, account, settings
}

struct DeviceSummary: Identifiable, Hashable {
    let id: UUID
    var name: String
    var model: String
    var serialNumber: String?
    var firmware: String?
    var rssi: Int?
    var isConnected: Bool = false
}

enum BLEProfile: String, CaseIterable, Identifiable {
    case picea, anker, aohi, ugreen, ecoflow, dao
    var id: String { rawValue }
    var title: String { rawValue.uppercased() }
}
import SwiftUI

struct RootView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        TabView(selection: $model.selectedTab) {
            NavigationStack { DevicesView() }
                .tabItem { Label("Thiết bị", systemImage: "dot.radiowaves.left.and.right") }
                .tag(AppTab.devices)
            NavigationStack { DashboardView() }
                .tabItem { Label("Tổng quan", systemImage: "rectangle.3.group") }
                .tag(AppTab.dashboard)
            NavigationStack { AccountView() }
                .tabItem { Label("Tài khoản", systemImage: "person.crop.circle") }
                .tag(AppTab.account)
            NavigationStack { SettingsView() }
                .tabItem { Label("Cài đặt", systemImage: "gearshape") }
                .tag(AppTab.settings)
        }
    }
}

struct DevicesView: View {
    @EnvironmentObject private var model: AppModel
    @State private var isScanning = false
    @State private var profile: BLEProfile = .picea

    var body: some View {
        List {
            Section("Loại thiết bị") {
                Picker("Profile", selection: $profile) {
                    ForEach(BLEProfile.allCases) { Text($0.title).tag($0) }
                }
                .onChange(of: profile) { _, value in model.ble.setProfile(value) }
            }
            Section("Thiết bị gần đây") {
                if model.ble.devices.isEmpty {
                    ContentUnavailableView("Chưa có thiết bị", systemImage: "antenna.radiowaves.left.and.right", description: Text("Bật Bluetooth rồi bắt đầu quét thiết bị BLE."))
                } else {
                    ForEach(model.ble.devices) { device in
                        Button {
                            model.selectedDevice = device
                            model.ble.connect(to: device.id)
                        } label: { DeviceRow(device: device) }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .navigationTitle("Thiết bị")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(isScanning ? "Dừng" : "Quét") {
                    isScanning.toggle()
                    isScanning ? model.ble.startScan() : model.ble.stopScan()
                }
            }
        }
        .onDisappear { if isScanning { model.ble.stopScan() } }
    }
}

struct DeviceRow: View {
    let device: DeviceSummary
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: device.isConnected ? "checkmark.circle.fill" : "bolt.horizontal.circle")
                .foregroundStyle(device.isConnected ? Color.green : Color.accentColor)
            VStack(alignment: .leading) {
                Text(device.name).font(.headline)
                Text(device.model).font(.subheadline).foregroundStyle(.secondary)
                if let rssi = device.rssi { Text("RSSI \(rssi) dBm").font(.caption).foregroundStyle(.secondary) }
            }
            Spacer()
            if let firmware = device.firmware { Text(firmware).font(.caption).foregroundStyle(.secondary) }
        }
        .padding(.vertical, 4)
    }
}

struct DashboardView: View {
    @EnvironmentObject private var model: AppModel
    var body: some View {
        List {
            Section("Kết nối") {
                Label(model.ble.isBluetoothReady ? "Bluetooth sẵn sàng" : "Kiểm tra Bluetooth", systemImage: "wave.3.right")
                Label(model.selectedDevice?.name ?? "Chưa chọn thiết bị", systemImage: "cpu")
            }
            Section("Thông tin") {
                NavigationLink("Điều khiển thiết bị") { DeviceControlView() }
                NavigationLink("Cập nhật firmware") { FirmwareUpdateView() }
                NavigationLink("Nhật ký hoạt động") { ActivityLogView() }
            }
        }
        .navigationTitle("Tổng quan")
    }
}

struct DeviceControlView: View {
    @EnvironmentObject private var model: AppModel
    @State private var command = ""
    var body: some View {
        Form {
            Section("Gửi lệnh BLE dạng hex") {
                TextField("Ví dụ: 01020304", text: $command).textInputAutocapitalization(.never).autocorrectionDisabled()
                Button("Gửi lệnh") {
                    if let id = model.selectedDevice?.id { model.ble.writeHex(command, to: id) }
                }
            }
            Section("Dữ liệu nhận gần nhất") {
                Text(model.ble.lastReceivedHex.isEmpty ? "Chưa nhận dữ liệu" : model.ble.lastReceivedHex)
                    .font(.system(.footnote, design: .monospaced))
            }
        }
        .navigationTitle("Điều khiển")
    }
}

struct FirmwareUpdateView: View {
    @EnvironmentObject private var model: AppModel
    @State private var status = "Chưa kiểm tra"
    var body: some View {
        Form {
            Section("Firmware") {
                Text(status)
                Button("Kiểm tra bản cập nhật") {
                    Task {
                        do { _ = try await model.api.request(path: "/firmware/latest"); status = "Đã nhận thông tin bản cập nhật" }
                        catch { status = "Chưa kết nối được server của bạn" }
                    }
                }
            }
        }
        .navigationTitle("Cập nhật")
    }
}

struct ActivityLogView: View {
    var body: some View { ContentUnavailableView("Chưa có hoạt động", systemImage: "clock.arrow.circlepath").navigationTitle("Nhật ký") }
}

struct AccountView: View {
    @EnvironmentObject private var model: AppModel
    @State private var username = ""
    @State private var password = ""
    var body: some View {
        Form {
            Section("Tài khoản") {
                if model.isSignedIn {
                    Label(model.accountName, systemImage: "person.crop.circle.badge.checkmark")
                    Button("Đăng xuất", role: .destructive) { model.signOut() }
                } else {
                    TextField("Tên đăng nhập", text: $username).textInputAutocapitalization(.never).autocorrectionDisabled()
                    SecureField("Mật khẩu", text: $password)
                    Button("Đăng nhập") { Task { await model.signIn(username: username, password: password) } }
                    if let error = model.lastError { Text(error).font(.footnote).foregroundStyle(.red) }
                }
            }
        }
        .navigationTitle("Tài khoản")
    }
}

struct SettingsView: View {
    @EnvironmentObject private var model: AppModel
    var body: some View {
        Form {
            Section("Server của bạn") {
                TextField("Base URL", text: $model.serverURL)
                    .textInputAutocapitalization(.never).autocorrectionDisabled().keyboardType(.URL)
                    .onChange(of: model.serverURL) { _, value in model.api.baseURL = value }
            }
            Section("Quyền riêng tư") {
                Text("Ứng dụng chỉ dùng Bluetooth và quyền mạng khi bạn chủ động sử dụng tính năng tương ứng.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Cài đặt")
    }
}
