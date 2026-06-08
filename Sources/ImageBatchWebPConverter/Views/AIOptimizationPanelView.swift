import SwiftUI
import Models

struct AIOptimizationPanelView: View {
    @Binding var optimizationPreset: OptimizationPreset
    @Binding var widthString: String
    @Binding var targetFileSize: Double
    @Binding var showProMode: Bool
    
    @State private var panelScale: CGFloat = 0.98
    
    var body: some View {
        ZStack {
            PremiumStyle.cardBackground(cornerRadius: 18)
                .scaleEffect(panelScale)
            VStack(spacing: 18) {
                // More compact AI Status Header
                HStack(spacing: 12) {
                    // Smaller AI icon
                    ZStack {
                        if #available(macOS 14.0, *) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(PremiumStyle.accent)
                                .symbolEffect(.variableColor.iterative.reversing, options: .speed(0.4))
                        } else {
                            Image(systemName: "sparkles")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(PremiumStyle.accent)
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Optimization")
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                            .foregroundStyle(.primary)
                        
                        HStack(spacing: 6) {
                            Circle()
                                .fill(Color.green)
                                .frame(width: 6, height: 6)
                            
                            Text("\(optimizationPreset.name) preset - Smart quality detection")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Spacer()
                    
                    // Smaller preset selector
                    Menu {
                        ForEach(OptimizationPreset.allCases, id: \.self) { preset in
                            Button(action: {
                                withAnimation(.smooth(duration: 0.3)) {
                                    optimizationPreset = preset
                                }
                            }) {
                                HStack {
                                    Text(preset.name)
                                    Spacer()
                                    if preset == optimizationPreset {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.blue)
                                    }
                                }
                            }
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Text(optimizationPreset.name)
                                .font(.system(size: 13, weight: .medium))
                            
                            Image(systemName: "chevron.down")
                                .font(.system(size: 10, weight: .medium))
                        }
                        .foregroundColor(.primary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background {
                            Capsule()
                                .fill(.ultraThinMaterial)
                                .overlay {
                                    Capsule()
                                        .stroke(PremiumStyle.border, lineWidth: 1)
                                }
                                .shadow(color: .black.opacity(0.06), radius: 2, x: 0, y: 1)
                        }
                    }
                    .menuStyle(.borderlessButton)
                    .scaleEffect(1.0)
                }
                
                // More compact Pro Mode
                DisclosureGroup(
                    isExpanded: $showProMode
                ) {
                    VStack(spacing: 12) {
                        Divider()
                            .overlay(Color(NSColor.separatorColor))
                        
                        VStack(spacing: 10) {
                            // Compact parameter row
                            HStack {
                                VStack(alignment: .leading, spacing: 1) {
                                    Text("Target Width")
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundColor(.primary)
                                    Text("Higher = better quality, larger files")
                                        .font(.system(size: 10, weight: .regular))
                                        .foregroundColor(.secondary.opacity(0.7))
                                }
                                
                                Spacer()
                                
                                HStack(spacing: 6) {
                                    TextField("1600", text: $widthString)
                                        .textFieldStyle(.plain)
                                        .font(.system(size: 12, weight: .medium, design: .monospaced))
                                        .multilineTextAlignment(.trailing)
                                        .frame(width: 50)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 6)
                                        .background {
                                            RoundedRectangle(cornerRadius: 6)
                                                .fill(.thinMaterial)
                                                .overlay {
                                                    RoundedRectangle(cornerRadius: 6)
                                                        .stroke(.quaternary, lineWidth: 0.5)
                                                }
                                        }
                                    
                                    Text("px")
                                        .font(.system(size: 11, weight: .medium))
                                        .foregroundColor(.secondary)
                                }
                            }
                            
                            if optimizationPreset == .custom {
                                HStack {
                                    VStack(alignment: .leading, spacing: 1) {
                                        Text("Target Size")
                                            .font(.system(size: 13, weight: .medium))
                                            .foregroundColor(.primary)
                                        Text("AI optimizes to this file size")
                                            .font(.system(size: 10, weight: .regular))
                                            .foregroundColor(.secondary.opacity(0.7))
                                    }
                                    
                                    Spacer()
                                    
                                    HStack(spacing: 6) {
                                        TextField("500", value: $targetFileSize, format: .number)
                                            .textFieldStyle(.plain)
                                            .font(.system(size: 12, weight: .medium, design: .monospaced))
                                            .multilineTextAlignment(.trailing)
                                            .frame(width: 50)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 6)
                                            .background {
                                                RoundedRectangle(cornerRadius: 6)
                                                    .fill(.thinMaterial)
                                                    .overlay {
                                                        RoundedRectangle(cornerRadius: 6)
                                                            .stroke(.quaternary, lineWidth: 0.5)
                                                    }
                                            }
                                        
                                        Text("KB")
                                            .font(.system(size: 11, weight: .medium))
                                            .foregroundColor(.secondary)
                                    }
                                }
                                .transition(.asymmetric(
                                    insertion: .move(edge: .top).combined(with: .opacity),
                                    removal: .move(edge: .bottom).combined(with: .opacity)
                                ))
                            }
                        }
                    }
                    .padding(.top, 6)
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "gearshape")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(PremiumStyle.accent)
                        
                        Text("Pro Settings")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(.secondary)
                            .rotationEffect(.degrees(showProMode ? 90 : 0))
                    }
                }
                .disclosureGroupStyle(ModernDisclosureStyle())
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
        }
        .onAppear {
            withAnimation(.smooth(duration: 1.0).delay(0.2)) {
                panelScale = 1.0
            }
        }
    }
}

// Updated disclosure group style for compact look
struct ModernDisclosureStyle: DisclosureGroupStyle {
    func makeBody(configuration: Configuration) -> some View {
        VStack(spacing: 0) {
            Button(action: {
                withAnimation(.smooth(duration: 0.3)) {
                    configuration.isExpanded.toggle()
                }
            }) {
                configuration.label
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(.thinMaterial)
                            .overlay {
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(.quaternary.opacity(0.5), lineWidth: 0.5)
                            }
                    }
            }
            .buttonStyle(.plain)
            
            if configuration.isExpanded {
                configuration.content
                    .padding(.horizontal, 12)
                    .transition(.asymmetric(
                        insertion: .move(edge: .top).combined(with: .opacity),
                        removal: .move(edge: .bottom).combined(with: .opacity)
                    ))
            }
        }
    }
}

#Preview {
    AIOptimizationPanelView(
        optimizationPreset: .constant(.balanced),
        widthString: .constant("1600"),
        targetFileSize: .constant(500),
        showProMode: .constant(false)
    )
    .padding()
    .frame(width: 600)
    .background(Color(NSColor.windowBackgroundColor))
} 
