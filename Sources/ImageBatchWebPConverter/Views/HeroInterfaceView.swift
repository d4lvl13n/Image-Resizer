import SwiftUI
import AppKit
import Models
import Utils

struct HeroInterfaceView: View {
    @Binding var inputFolder: URL?
    @Binding var selectedFiles: [URL]
    @Binding var outputFolder: URL?
    @Binding var showLaunchAnimation: Bool
    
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
            VStack(spacing: 24) {
                // App Icon & Title
                HStack(spacing: 16) {
                    if #available(macOS 14.0, *) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 48, weight: .light))
                            .foregroundStyle(.blue.gradient)
                            .symbolEffect(.variableColor.iterative, value: showLaunchAnimation)
                    } else {
                        Image(systemName: "sparkles")
                            .font(.system(size: 48, weight: .light))
                            .foregroundStyle(.blue.gradient)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("WebP Optimizer")
                            .font(.system(size: 48, weight: .light, design: .default))
                        Text("AI-powered image optimization")
                            .font(.title)
                            .foregroundColor(.secondary)
                    }
                }
                .opacity(showLaunchAnimation ? 0 : 1)
                .offset(y: showLaunchAnimation ? -30 : 0)
                
                // Stats Cards
                HStack(spacing: 20) {
                    statsCard("Processed", "\(processedImages.count)", "photo.stack")
                    statsCard("Saved", Double(totalSpaceSaved).formatFileSize(), "arrow.down.circle")
                    statsCard("Quality", "AI Optimized", "sparkles")
                }
                .opacity(showLaunchAnimation ? 0 : 1)
                .offset(y: showLaunchAnimation ? 20 : 0)
            }
            .padding(.top, 60)
            .padding(.horizontal, 40)
            
            Spacer()
            
            // Main Drop Zone
            modernDragDropZone
                .padding(.horizontal, 40)
            
            Spacer()
        }
    }
    
    // MARK: - Components
    private func statsCard(_ title: String, _ value: String, _ icon: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.largeTitle)
                .foregroundColor(.blue)
            
            Text(value)
                .font(.largeTitle)
                .fontWeight(.semibold)
            
            Text(title)
                .font(.title3)
                .foregroundColor(.secondary)
        }
        .frame(width: 120, height: 100)
        .background(
            RoundedRectangle(cornerRadius: 12).fill(backgroundMaterial)
        )
    }
    
    private var backgroundMaterial: AnyShapeStyle {
        if #available(macOS 12.0, *) {
            return AnyShapeStyle(Material.regularMaterial)
        } else {
            return AnyShapeStyle(Color(NSColor.controlBackgroundColor))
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