import SwiftUI
import AppKit
import Models
import Utils

struct HeroInterfaceView: View {
    @Binding var inputFolder: URL?
    @Binding var selectedFiles: [URL]
    @Binding var outputFolder: URL?
    @Binding var showLaunchAnimation: Bool
    
    @StateObject private var licenseManager = LicenseManager.shared
    
    let processedImages: [(
        original: NSImage,
        optimized: NSImage,
        originalSize: Int64,
        optimizedSize: Int64,
        quality: Float,
        contentType: ImageContentType
    )]
    let totalSpaceSaved: Int64
    
    var body: some View {
        VStack(spacing: 0) {
            // Hero Header
            VStack(spacing: 20) {
                // App Icon & Title
                HStack(spacing: 16) {
                    if #available(macOS 14.0, *) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 40, weight: .medium))
                            .foregroundStyle(PremiumStyle.accent)
                            .symbolEffect(.variableColor.iterative, value: showLaunchAnimation)
                    } else {
                        Image(systemName: "sparkles")
                            .font(.system(size: 40, weight: .medium))
                            .foregroundStyle(PremiumStyle.accent)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("WebP Optimizer")
                            .font(.system(size: 36, weight: .semibold, design: .rounded))
                        Text("Batch conversion with intelligent compression")
                            .font(.system(size: 15, weight: .regular, design: .rounded))
                            .foregroundColor(.secondary)
                    }
                }
                .opacity(showLaunchAnimation ? 0 : 1)
                .offset(y: showLaunchAnimation ? -30 : 0)
                
                // Metrics row
                HStack(spacing: 20) {
                    metricView(title: "Processed", value: "\(processedImages.count)")
                    Divider().frame(height: 22)
                    metricView(title: "Saved", value: Double(totalSpaceSaved).formatFileSize())
                    Divider().frame(height: 22)
                    metricView(title: "Quality", value: "AI Optimized")
                    if !licenseManager.isLicensed {
                        Divider().frame(height: 22)
                        metricView(title: "Trial", value: "\(licenseManager.trialDaysRemaining) days left")
                    }
                }
                .opacity(showLaunchAnimation ? 0 : 1)
                .offset(y: showLaunchAnimation ? 20 : 0)
            }
            .padding(.top, 60)
            .padding(.horizontal, 40)
            
            Spacer()
            
            // Main Drop Zone
            VStack(spacing: 12) {
                modernDragDropZone
                
                HStack(spacing: 6) {
                    Image(systemName: "lock.shield")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(PremiumStyle.accent)
                    Text("Private by design. All conversions run locally.")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(.secondary)
                }
            }
                .padding(.horizontal, 40)
            
            Spacer()
        }
    }
    
    // MARK: - Components
    private func metricView(title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundColor(.primary)
            Text(title)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundColor(.secondary)
        }
    }
    
    private var modernDragDropZone: some View {
        DragDropView(inputFolder: $inputFolder, selectedFiles: $selectedFiles)
            .scaleEffect(showLaunchAnimation ? 0.9 : 1.0)
            .opacity(showLaunchAnimation ? 0 : 1)
            .onChange(of: inputFolder) { newValue in
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                    if let input = newValue, outputFolder == nil {
                        outputFolder = input.deletingLastPathComponent()
                            .appendingPathComponent("\(input.lastPathComponent)-optimized")
                    }
                }
            }
            .onChange(of: selectedFiles) { newValue in
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                    if !newValue.isEmpty, outputFolder == nil {
                        if let firstFile = newValue.first {
                            outputFolder = firstFile.deletingLastPathComponent()
                                .appendingPathComponent("optimized-images")
                        }
                    }
                }
            }
    }
}

#Preview {
    HeroInterfaceView(
        inputFolder: .constant(nil),
        selectedFiles: .constant([]),
        outputFolder: .constant(nil),
        showLaunchAnimation: .constant(false),
        processedImages: [],
        totalSpaceSaved: 0
    )
} 
