import SwiftUI
import Models

struct AIOptimizationPanelView: View {
    @Binding var optimizationPreset: OptimizationPreset
    @Binding var widthString: String
    @Binding var targetFileSize: Double
    @Binding var showProMode: Bool
    @Binding var isSmartMode: Bool
    
    var body: some View {
        VStack(spacing: 16) {
            // AI Status
            HStack {
                HStack(spacing: 12) {
                    if #available(macOS 14.0, *) {
                        Image(systemName: "sparkles")
                            .font(.title2)
                            .foregroundStyle(.blue.gradient)
                            .symbolEffect(.variableColor.iterative.reversing, value: isSmartMode)
                    } else {
                        Image(systemName: "sparkles")
                            .font(.title2)
                            .foregroundStyle(.blue.gradient)
                    }
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("AI Optimization")
                            .font(.title)
                        Text("\(optimizationPreset.name) preset • Smart quality detection")
                            .font(.title3)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                // Preset Selector
                Menu {
                    ForEach(OptimizationPreset.allCases, id: \.self) { preset in
                        Button(preset.name) {
                            optimizationPreset = preset
                        }
                    }
                } label: {
                    Text(optimizationPreset.name)
                        .font(.subheadline)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            Capsule().fill(capsuleMaterial)
                        )
                }
                .menuStyle(.borderlessButton)
            }
            
            // Pro Mode Toggle
            DisclosureGroup("Pro Settings", isExpanded: $showProMode) {
                VStack(spacing: 12) {
                    HStack {
                        Text("Target Width")
                            .font(.callout)
                        Spacer()
                        TextField("1600", text: $widthString)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 80)
                        Text("px")
                            .font(.callout)
                            .foregroundColor(.secondary)
                    }
                    
                    if optimizationPreset == .custom {
                        HStack {
                            Text("Target Size")
                                .font(.callout)
                            Spacer()
                            TextField("500", value: $targetFileSize, format: .number)
                                .textFieldStyle(.roundedBorder)
                                .frame(width: 80)
                            Text("KB")
                                .font(.callout)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .padding(.top, 8)
            }
            .font(.title3)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16).fill(panelMaterial)
        )
    }
    
    private var capsuleMaterial: AnyShapeStyle {
        if #available(macOS 12.0, *) {
            return AnyShapeStyle(Material.regularMaterial)
        } else {
            return AnyShapeStyle(Color(NSColor.controlBackgroundColor))
        }
    }
    
    private var panelMaterial: AnyShapeStyle {
        if #available(macOS 12.0, *) {
            return AnyShapeStyle(Material.regularMaterial)
        } else {
            return AnyShapeStyle(Color(NSColor.controlBackgroundColor))
        }
    }
}

#Preview {
    AIOptimizationPanelView(
        optimizationPreset: .constant(.balanced),
        widthString: .constant("1600"),
        targetFileSize: .constant(500),
        showProMode: .constant(false),
        isSmartMode: .constant(true)
    )
    .padding()
} 