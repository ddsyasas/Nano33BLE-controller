import Foundation
import CoreBluetooth

class BluetoothManager: NSObject, ObservableObject {
    // Published properties for UI updates
    @Published var discoveredDevices: [CBPeripheral] = []
    @Published var isScanning = false
    @Published var isConnected = false
    @Published var statusMessage = "Ready to scan"
    @Published var connectedDeviceName = ""
    
    // Bluetooth objects
    private var centralManager: CBCentralManager!
    private var connectedPeripheral: CBPeripheral?
    private var ledCharacteristic: CBCharacteristic?
    
    // Arduino BLE Service and Characteristic UUIDs
    private let serviceUUID = CBUUID(string: "180A")
    private let characteristicUUID = CBUUID(string: "2A57")
    
    override init() {
        super.init()
        centralManager = CBCentralManager(delegate: self, queue: nil)
    }
    
    // Start scanning for BLE devices
    func startScanning() {
        discoveredDevices.removeAll()
        isScanning = true
        statusMessage = "Scanning for devices..."
        
        centralManager.scanForPeripherals(withServices: nil, options: nil)
        
        // Stop scanning after 10 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 10) { [weak self] in
            self?.stopScanning()
        }
    }
    
    // Stop scanning
    func stopScanning() {
        centralManager.stopScan()
        isScanning = false
        if discoveredDevices.isEmpty {
            statusMessage = "No devices found"
        } else {
            statusMessage = "Found \(discoveredDevices.count) device(s)"
        }
    }
    
    // Connect to a specific device
    func connect(to peripheral: CBPeripheral) {
        connectedPeripheral = peripheral
        connectedPeripheral?.delegate = self
        statusMessage = "Connecting to \(peripheral.name ?? "Unknown")..."
        centralManager.connect(peripheral, options: nil)
    }
    
    // Disconnect from the current device
    func disconnect() {
        if let peripheral = connectedPeripheral {
            centralManager.cancelPeripheralConnection(peripheral)
        }
    }
    
    // Send "ON" command
    func turnOn() {
        sendCommand("ON")
    }
    
    // Send "OFF" command
    func turnOff() {
        sendCommand("OFF")
    }
    
    // Send a command to the Arduino
    private func sendCommand(_ command: String) {
        guard let characteristic = ledCharacteristic,
              let data = command.data(using: .utf8) else {
            statusMessage = "Error: Cannot send command"
            return
        }
        
        connectedPeripheral?.writeValue(data, for: characteristic, type: .withResponse)
        statusMessage = "Sent: \(command)"
    }
}

// MARK: - CBCentralManagerDelegate
extension BluetoothManager: CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        switch central.state {
        case .poweredOn:
            statusMessage = "Bluetooth is ready"
        case .poweredOff:
            statusMessage = "Bluetooth is off"
        case .unauthorized:
            statusMessage = "Bluetooth is not authorized"
        case .unsupported:
            statusMessage = "Bluetooth is not supported"
        default:
            statusMessage = "Bluetooth state unknown"
        }
    }
    
    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String : Any], rssi RSSI: NSNumber) {
        // Only add devices with names containing "Nano" or "NanoLED"
        if let name = peripheral.name,
           (name.contains("Nano") || name.contains("LED")) {
            if !discoveredDevices.contains(where: { $0.identifier == peripheral.identifier }) {
                discoveredDevices.append(peripheral)
            }
        }
    }
    
    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        isConnected = true
        connectedDeviceName = peripheral.name ?? "Unknown Device"
        statusMessage = "Connected to \(connectedDeviceName)"
        
        // Discover services
        peripheral.discoverServices([serviceUUID])
    }
    
    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        isConnected = false
        connectedDeviceName = ""
        ledCharacteristic = nil
        statusMessage = "Disconnected"
    }
    
    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        statusMessage = "Failed to connect: \(error?.localizedDescription ?? "Unknown error")"
    }
}

// MARK: - CBPeripheralDelegate
extension BluetoothManager: CBPeripheralDelegate {
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        guard let services = peripheral.services else { return }
        
        for service in services {
            if service.uuid == serviceUUID {
                peripheral.discoverCharacteristics([characteristicUUID], for: service)
            }
        }
    }
    
    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        guard let characteristics = service.characteristics else { return }
        
        for characteristic in characteristics {
            if characteristic.uuid == characteristicUUID {
                ledCharacteristic = characteristic
                statusMessage = "Ready to control LED"
            }
        }
    }
    
    func peripheral(_ peripheral: CBPeripheral, didWriteValueFor characteristic: CBCharacteristic, error: Error?) {
        if let error = error {
            statusMessage = "Write error: \(error.localizedDescription)"
        }
    }
}

