import Foundation
import CoreBluetooth
import Combine

@MainActor
final class BLEManager: NSObject, ObservableObject {
    @Published private(set) var devices: [DeviceSummary] = []
    @Published private(set) var isBluetoothReady = false
    @Published private(set) var selectedProfile: BLEProfile = .picea
    @Published private(set) var lastReceivedHex = ""
    private var central: CBCentralManager!
    private var peripherals: [UUID: CBPeripheral] = [:]
    private var characteristics: [UUID: CBCharacteristic] = [:]

    override init() {
        super.init()
        central = CBCentralManager(delegate: self, queue: nil)
    }

    func setProfile(_ profile: BLEProfile) { selectedProfile = profile }

    func startScan() {
        guard central.state == .poweredOn else { return }
        central.scanForPeripherals(withServices: nil, options: [CBCentralManagerScanOptionAllowDuplicatesKey: false])
    }

    func stopScan() { central.stopScan() }

    func connect(to id: UUID) {
        guard let peripheral = peripherals[id] else { return }
        peripheral.delegate = self
        central.connect(peripheral)
    }

    func disconnect(id: UUID) {
        if let peripheral = peripherals[id] { central.cancelPeripheralConnection(peripheral) }
    }

    func writeHex(_ hex: String, to id: UUID) {
        guard let peripheral = peripherals[id], let characteristic = characteristics[id], let data = Data(hex: hex) else { return }
        peripheral.writeValue(data, for: characteristic, type: characteristic.properties.contains(.writeWithoutResponse) ? .withoutResponse : .withResponse)
    }
}

extension BLEManager: CBCentralManagerDelegate {
    nonisolated func centralManagerDidUpdateState(_ central: CBCentralManager) {
        Task { @MainActor in self.isBluetoothReady = central.state == .poweredOn }
    }

    nonisolated func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String : Any], rssi RSSI: NSNumber) {
        Task { @MainActor in
            peripherals[peripheral.identifier] = peripheral
            let name = peripheral.name?.isEmpty == false ? peripheral.name! : "Thiết bị BLE"
            if let index = devices.firstIndex(where: { $0.id == peripheral.identifier }) {
                devices[index].rssi = RSSI.intValue
            } else {
                devices.append(DeviceSummary(id: peripheral.identifier, name: name, model: selectedProfile.title, serialNumber: nil, firmware: nil, rssi: RSSI.intValue))
            }
        }
    }

    nonisolated func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        Task { @MainActor in
            if let index = devices.firstIndex(where: { $0.id == peripheral.identifier }) { devices[index].isConnected = true }
            peripheral.discoverServices(nil)
        }
    }

    nonisolated func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        Task { @MainActor in
            if let index = devices.firstIndex(where: { $0.id == peripheral.identifier }) { devices[index].isConnected = false }
        }
    }
}

extension BLEManager: CBPeripheralDelegate {
    nonisolated func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        peripheral.services?.forEach { peripheral.discoverCharacteristics(nil, for: $0) }
    }

    nonisolated func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        Task { @MainActor in
            for characteristic in service.characteristics ?? [] {
                characteristics[peripheral.identifier] = characteristic
                if characteristic.properties.contains(.notify) { peripheral.setNotifyValue(true, for: characteristic) }
            }
        }
    }

    nonisolated func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        guard let value = characteristic.value else { return }
        Task { @MainActor in lastReceivedHex = value.map { String(format: "%02x", $0) }.joined() }
    }
}

private extension Data {
    init?(hex: String) {
        let cleaned = hex.filter { $0.isHexDigit }
        guard cleaned.count % 2 == 0 else { return nil }
        var data = Data(capacity: cleaned.count / 2)
        var index = cleaned.startIndex
        while index < cleaned.endIndex {
            let next = cleaned.index(index, offsetBy: 2)
            guard let byte = UInt8(cleaned[index..<next], radix: 16) else { return nil }
            data.append(byte)
            index = next
        }
        self = data
    }
}
