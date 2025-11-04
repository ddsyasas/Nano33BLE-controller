import SwiftUI

struct ControlView: View {
    @ObservedObject var bluetoothManager: BluetoothManager
    @Binding var isPresented: Bool
    @State private var isLedOn = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                // Connection status
                HStack {
                    Circle()
                        .fill(bluetoothManager.isConnected ? Color.green : Color.red)
                        .frame(width: 12, height: 12)
                    Text(bluetoothManager.isConnected ? "Connected to \(bluetoothManager.connectedDeviceName)" : "Disconnected")
                        .font(.subheadline)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.gray.opacity(0.1))
                .cornerRadius(10)
                .padding(.horizontal)
                
                // Status message
                Text(bluetoothManager.statusMessage)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .padding()
                
                // LED visualization
                Circle()
                    .fill(isLedOn ? Color.yellow : Color.gray)
                    .frame(width: 100, height: 100)
                    .overlay(
                        Circle()
                            .stroke(isLedOn ? Color.orange : Color.gray, lineWidth: 3)
                    )
                    .shadow(color: isLedOn ? Color.yellow.opacity(0.8) : Color.clear, radius: 20)
                    .animation(.easeInOut(duration: 0.3), value: isLedOn)
                
                Text(isLedOn ? "LED is ON" : "LED is OFF")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(isLedOn ? .green : .red)
                
                Spacer()
                
                // Control buttons
                HStack(spacing: 20) {
                    // ON Button
                    Button(action: {
                        bluetoothManager.turnOn()
                        isLedOn = true
                    }) {
                        VStack {
                            Image(systemName: "lightbulb.fill")
                                .font(.system(size: 40))
                            Text("ON")
                                .font(.title)
                                .fontWeight(.bold)
                        }
                        .foregroundColor(.white)
                        .frame(width: 150, height: 150)
                        .background(Color.green)
                        .cornerRadius(20)
                        .shadow(radius: 5)
                    }
                    .disabled(!bluetoothManager.isConnected)
                    
                    // OFF Button
                    Button(action: {
                        bluetoothManager.turnOff()
                        isLedOn = false
                    }) {
                        VStack {
                            Image(systemName: "lightbulb")
                                .font(.system(size: 40))
                            Text("OFF")
                                .font(.title)
                                .fontWeight(.bold)
                        }
                        .foregroundColor(.white)
                        .frame(width: 150, height: 150)
                        .background(Color.red)
                        .cornerRadius(20)
                        .shadow(radius: 5)
                    }
                    .disabled(!bluetoothManager.isConnected)
                }
                .padding(.horizontal)
                
                Spacer()
                
                // Disconnect button
                Button(action: {
                    bluetoothManager.disconnect()
                    isPresented = false
                }) {
                    Text("Disconnect")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red)
                        .cornerRadius(10)
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
            .navigationTitle("LED Control")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        isPresented = false
                    }
                }
            }
        }
    }
}

