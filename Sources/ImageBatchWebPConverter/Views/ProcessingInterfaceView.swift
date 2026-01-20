import SwiftUI
import Models

struct ProcessingInterfaceView: View {
    @Binding var inputFolder: URL?
    @Binding var selectedFiles: [URL]
    @Binding var outputFolder: URL?
    @Binding var includeSubfolders: Bool
    @Binding var openOutputOnCompletion: Bool
    @Binding var showComparisonOnFirstImage: Bool
    @Binding var outputConflictPolicy: OutputConflictPolicy
    @Binding var optimizationPreset: OptimizationPreset
    @Binding var widthString: String
    @Binding var targetFileSize: Double
    @Binding var showProMode: Bool
    @Binding var isConverting: Bool
    @Binding var progress: Double
    @Binding var statusMessage: String
    @Binding var showLogs: Bool
    
    let onStartOptimization: () -> Void
    let onCancelOptimization: () -> Void
    
    @State private var containerScale: CGFloat = 0.98
    @State private var containerOpacity: Double = 0.0
    @State private var backgroundBlur: CGFloat = 0
    @State private var contentOffset: CGFloat = 10
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                PremiumStyle.backgroundGradient
                    .blur(radius: backgroundBlur)
                    .ignoresSafeArea()
                
                if isConverting {
                    PremiumStyle.accent.opacity(0.03)
                        .ignoresSafeArea()
                }
                
                // Main content with native macOS spacing
                VStack(spacing: 0) {
                    // Header section - compact
                    SelectedFilesHeaderView(
                        inputFolder: $inputFolder,
                        selectedFiles: $selectedFiles,
                        outputFolder: $outputFolder
                    )
                    .padding(.horizontal, 32)
                    .padding(.top, 24)
                    .offset(y: contentOffset)
                    
                    Spacer(minLength: 24)
                    
                    // Central optimization panel - properly sized
                    AIOptimizationPanelView(
                        optimizationPreset: $optimizationPreset,
                        widthString: $widthString,
                        targetFileSize: $targetFileSize,
                        showProMode: $showProMode
                    )
                    .padding(.horizontal, 32)
                    .offset(y: contentOffset * 0.5)
                    
                    Spacer(minLength: 16)
                    
                    OutputSettingsView(
                        outputFolder: $outputFolder,
                        isFolderMode: inputFolder != nil,
                        includeSubfolders: $includeSubfolders,
                        openOutputOnCompletion: $openOutputOnCompletion,
                        showComparisonOnFirstImage: $showComparisonOnFirstImage,
                        outputConflictPolicy: $outputConflictPolicy
                    )
                    .padding(.horizontal, 32)
                    .offset(y: contentOffset * 0.4)
                    
                    Spacer(minLength: 16)
                    
                    // Compact action button
                    ActionAreaView(
                        isConverting: $isConverting,
                        onStartOptimization: onStartOptimization,
                        onCancel: onCancelOptimization
                    )
                    .padding(.horizontal, 32)
                    .offset(y: contentOffset * 0.3)
                    
                    Spacer(minLength: 24)
                    
                    // Processing log with native spacing
                    if showLogs && (isConverting || !statusMessage.isEmpty) {
                        ProcessingLogView(
                            isConverting: $isConverting,
                            progress: $progress,
                            statusMessage: $statusMessage
                        )
                        .padding(.horizontal, 32)
                        .padding(.bottom, 24)
                        .transition(.asymmetric(
                            insertion: .move(edge: .bottom).combined(with: .opacity),
                            removal: .move(edge: .bottom).combined(with: .opacity)
                        ))
                    } else {
                        Spacer(minLength: 24)
                    }
                }
                .scaleEffect(containerScale)
                .opacity(containerOpacity)
                .frame(maxWidth: 800) // Limit width for better proportions
            }
        }
        .onAppear {
            // Subtle entrance animations
            withAnimation(.smooth(duration: 0.6, extraBounce: 0.1)) {
                containerScale = 1.0
                containerOpacity = 1.0
                contentOffset = 0
            }
        }
        .onChange(of: isConverting) { converting in
            withAnimation(.smooth(duration: 0.4)) {
                if converting {
                    backgroundBlur = 1.5
                } else {
                    backgroundBlur = 0
                }
            }
        }
    }
}

#Preview {
    ProcessingInterfaceView(
        inputFolder: .constant(URL(fileURLWithPath: "/Users/test/Images")),
        selectedFiles: .constant([]),
        outputFolder: .constant(nil),
        includeSubfolders: .constant(false),
        openOutputOnCompletion: .constant(true),
        showComparisonOnFirstImage: .constant(true),
        outputConflictPolicy: .constant(.createCopy),
        optimizationPreset: .constant(.balanced),
        widthString: .constant("1600"),
        targetFileSize: .constant(500),
        showProMode: .constant(false),
        isConverting: .constant(false),
        progress: .constant(0),
        statusMessage: .constant(""),
        showLogs: .constant(false),
        onStartOptimization: {
            // Preview action
        },
        onCancelOptimization: {}
    )
    .frame(width: 1000, height: 700)
    .background(Color(NSColor.windowBackgroundColor))
} 
