import SwiftUI

struct ActionAreaView: View {
    @Binding var isConverting: Bool
    let onStartOptimization: () async -> Void
    
    var body: some View {
        Button(action: {
            Task {
                await onStartOptimization()
            }
        }) {
            HStack(spacing: 16) {
                if isConverting {
                    ProgressView()
                        .scaleEffect(1.2)
                        .frame(width: 24, height: 24)
                } else {
                    Image(systemName: "wand.and.stars")
                        .font(.title)
                }
                
                Text(isConverting ? "Optimizing with AI..." : "Start Optimization")
                    .font(.title2)
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
        }
        .background {
            if isConverting {
                RoundedRectangle(cornerRadius: 16)
                    .fill(buttonMaterial)
            } else {
                RoundedRectangle(cornerRadius: 16)
                    .fill(LinearGradient(colors: [.blue, .blue.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing))
            }
        }
        .foregroundColor(isConverting ? .primary : .white)
        .disabled(isConverting)
        .buttonStyle(.plain)
        .scaleEffect(isConverting ? 0.98 : 1.0)
        .animation(.easeInOut(duration: 0.1), value: isConverting)
    }
    
    private var buttonMaterial: AnyShapeStyle {
        if #available(macOS 12.0, *) {
            return AnyShapeStyle(Material.regularMaterial)
        } else {
            return AnyShapeStyle(Color(NSColor.controlBackgroundColor))
        }
    }
}

#Preview {
    ActionAreaView(
        isConverting: .constant(false),
        onStartOptimization: {
            // Preview action
        }
    )
    .padding()
} 