import SwiftUI

struct SelectedFilesHeaderView: View {
    @Binding var inputFolder: URL?
    @Binding var selectedFiles: [URL]
    @Binding var outputFolder: URL?
    
    @State private var headerScale: CGFloat = 0.98
    @State private var headerOpacity: Double = 0.8
    
    // Computed property to determine if we're in file mode or folder mode
    private var isFileMode: Bool {
        !selectedFiles.isEmpty
    }
    
    // Helper to get a display name for the input
    private var inputDisplayName: String {
        if isFileMode {
            if selectedFiles.count == 1 {
                return selectedFiles.first?.lastPathComponent ?? "Unknown file"
            } else {
                return "\(selectedFiles.count) files selected"
            }
        } else {
            return inputFolder?.lastPathComponent ?? "No folder selected"
        }
    }
    
    var body: some View {
        ZStack {
            // More compact floating glass background
            PremiumStyle.cardBackground(cornerRadius: 16)
                .scaleEffect(headerScale)
                .opacity(headerOpacity)
            
            HStack(spacing: 16) {
                // Back button
                Button(action: {
                    withAnimation(.smooth(duration: 0.6)) {
                        inputFolder = nil
                        selectedFiles = []
                        outputFolder = nil
                    }
                }) {
                    ZStack {
                        Circle()
                            .fill(.ultraThinMaterial)
                            .frame(width: 32, height: 32)
                            .overlay(
                                Circle().stroke(PremiumStyle.border, lineWidth: 1)
                            )
                        
                        Image(systemName: "chevron.left")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(PremiumStyle.accent)
                    }
                }
                .buttonStyle(.plain)
                
                VStack(alignment: .leading, spacing: 6) {
                    // More compact title
                    HStack(spacing: 10) {
                        if #available(macOS 14.0, *) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundStyle(PremiumStyle.accent)
                                .symbolEffect(.variableColor.iterative.reversing, options: .speed(0.6))
                        } else {
                            Image(systemName: "sparkles")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundStyle(PremiumStyle.accent)
                        }
                        
                        Text("Ready to Optimize")
                            .font(.system(size: 20, weight: .semibold, design: .rounded))
                            .foregroundStyle(.primary)
                    }
                    
                    // Compact subtitle
                    HStack(spacing: 10) {
                        ZStack {
                            Circle()
                                .fill(PremiumStyle.accent.opacity(0.12))
                                .frame(width: 24, height: 24)
                            
                            Image(systemName: isFileMode ? "doc.on.doc.fill" : "folder.fill")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(PremiumStyle.accent)
                        }
                        
                        VStack(alignment: .leading, spacing: 1) {
                            Text(inputDisplayName)
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundColor(.primary)
                            
                            Text("AI-powered optimization ready")
                                .font(.system(size: 11, weight: .regular))
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
        .onAppear {
            withAnimation(.smooth(duration: 0.8).delay(0.1)) {
                headerScale = 1.0
                headerOpacity = 1.0
            }
        }
    }
}

#Preview {
    SelectedFilesHeaderView(
        inputFolder: .constant(URL(fileURLWithPath: "/Users/test/Images")),
        selectedFiles: .constant([]),
        outputFolder: .constant(nil)
    )
    .padding()
    .frame(width: 600)
    .background(Color(NSColor.windowBackgroundColor))
} 
