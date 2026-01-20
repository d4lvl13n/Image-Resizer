import SwiftUI
import AppKit
import Models

struct SmartOptimizationView: View {
    @Binding var preset: OptimizationPreset
    @Binding var targetFileSize: Double
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Smart Optimization", systemImage: "sparkles")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(PremiumStyle.accent)
                
                Spacer()
                
                Picker("", selection: $preset) {
                    ForEach(OptimizationPreset.allCases, id: \.self) { presetOption in
                        Text(presetOption.name).tag(presetOption)
                    }
                }
                .labelsHidden()
                .pickerStyle(.menu)
            }
            
            if preset == .custom {
                HStack(spacing: 10) {
                    Text("Target size")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    TextField("", value: $targetFileSize, formatter: NumberFormatter())
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 72)
                    
                    Text("KB")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    Spacer()
                }
            }
        }
        .padding(14)
        .background(PremiumStyle.cardBackground(cornerRadius: 12))
    }
}
