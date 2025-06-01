import SwiftUI

struct ProcessingLogView: View {
    @Binding var isConverting: Bool
    @Binding var progress: Double
    @Binding var statusMessage: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Processing Log")
                    .font(.title2)
                Spacer()
                if isConverting {
                    ProgressView(value: progress)
                        .frame(width: 200)
                }
            }
            
            ScrollView {
                Text(statusMessage)
                    .font(.system(.caption, design: .monospaced))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxHeight: 120)
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 8).fill(
                    if #available(macOS 12.0, *) {
                        .regularMaterial
                    } else {
                        Color(NSColor.controlBackgroundColor)
                    }
                )
            )
        }
    }
}

#Preview {
    ProcessingLogView(
        isConverting: .constant(true),
        progress: .constant(0.6),
        statusMessage: .constant("Processing image1.jpg...\nOptimizing with AI preset...\nQuality: 85%, Size reduced by 67%")
    )
    .padding()
} 