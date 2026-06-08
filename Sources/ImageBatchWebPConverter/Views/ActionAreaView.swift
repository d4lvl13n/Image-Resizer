import SwiftUI

struct ActionAreaView: View {
    @Binding var isConverting: Bool
    let onStartOptimization: () -> Void
    let onCancel: () -> Void
    
    @State private var isHovering = false
    @State private var progressRing: Double = 0.0
    
    var body: some View {
        HStack {
            Spacer()
            
            HStack(spacing: 12) {
                Button(action: onStartOptimization) {
                    HStack(spacing: 10) {
                        ZStack {
                            if isConverting {
                                Circle()
                                    .stroke(.white.opacity(0.35), lineWidth: 2)
                                    .frame(width: 16, height: 16)
                                
                                Circle()
                                    .trim(from: 0, to: progressRing)
                                    .stroke(.white, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                                    .frame(width: 16, height: 16)
                                    .rotationEffect(.degrees(-90))
                            } else {
                                Image(systemName: "wand.and.stars")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundStyle(.white)
                            }
                        }
                        
                        Text(isConverting ? "Optimizing..." : "Start Optimization")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white)
                        
                        if !isConverting {
                            Image(systemName: "arrow.right")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(.white.opacity(0.8))
                                .offset(x: isHovering ? 1 : 0)
                        }
                    }
                    .padding(.vertical, 12)
                    .padding(.horizontal, 20)
                    .background(buttonBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(.white.opacity(0.2), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.12), radius: 10, x: 0, y: 6)
                }
                .buttonStyle(.plain)
                .disabled(isConverting)
                .scaleEffect(isHovering ? 1.02 : 1.0)
                .animation(.easeInOut(duration: 0.18), value: isHovering)
                .onHover { hovering in
                    isHovering = hovering
                }
                
                if isConverting {
                    Button(action: onCancel) {
                        Text("Cancel")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundStyle(.primary)
                            .padding(.vertical, 10)
                            .padding(.horizontal, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(.ultraThinMaterial)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(PremiumStyle.border, lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            
            Spacer()
        }
        .onChange(of: isConverting) { converting in
            if converting {
                withAnimation(.linear(duration: 1.6).repeatForever(autoreverses: false)) {
                    progressRing = 1.0
                }
            } else {
                progressRing = 0.0
            }
        }
    }
    
    private var buttonBackground: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(
                LinearGradient(
                    colors: [
                        PremiumStyle.accent,
                        PremiumStyle.accentSoft
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .opacity(isConverting ? 0.9 : 1.0)
    }
}

#Preview {
    VStack(spacing: 20) {
        ActionAreaView(
            isConverting: .constant(false),
            onStartOptimization: {
                // Preview action
            },
            onCancel: {}
        )
        
        ActionAreaView(
            isConverting: .constant(true),
            onStartOptimization: {
                // Preview action
            },
            onCancel: {}
        )
    }
    .padding()
    .frame(width: 600)
    .background(Color(NSColor.windowBackgroundColor))
}
