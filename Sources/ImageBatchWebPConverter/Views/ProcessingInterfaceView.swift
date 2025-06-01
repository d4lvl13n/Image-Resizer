import SwiftUI
import Models

struct ProcessingInterfaceView: View {
    @Binding var inputFolder: URL?
    @Binding var selectedFiles: [URL]
    @Binding var outputFolder: URL?
    @Binding var optimizationPreset: OptimizationPreset
    @Binding var widthString: String
    @Binding var targetFileSize: Double
    @Binding var showProMode: Bool
    @Binding var isSmartMode: Bool
    @Binding var isConverting: Bool
    @Binding var progress: Double
    @Binding var statusMessage: String
    
    let onStartOptimization: () async -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            // Header with selected files
            SelectedFilesHeaderView(
                inputFolder: $inputFolder,
                selectedFiles: $selectedFiles,
                outputFolder: $outputFolder
            )
            .padding(.horizontal, 40)
            .padding(.top, 30)
            
            // AI Optimization Panel
            AIOptimizationPanelView(
                optimizationPreset: $optimizationPreset,
                widthString: $widthString,
                targetFileSize: $targetFileSize,
                showProMode: $showProMode,
                isSmartMode: $isSmartMode
            )
            .padding(.horizontal, 40)
            
            // Action Area
            ActionAreaView(
                isConverting: $isConverting,
                onStartOptimization: onStartOptimization
            )
            .padding(.horizontal, 40)
            
            Spacer()
            
            // Processing Log (if converting)
            if isConverting || !statusMessage.isEmpty {
                ProcessingLogView(
                    isConverting: $isConverting,
                    progress: $progress,
                    statusMessage: $statusMessage
                )
                .padding(.horizontal, 40)
                .padding(.bottom, 30)
            }
        }
    }
}

#Preview {
    ProcessingInterfaceView(
        inputFolder: .constant(URL(fileURLWithPath: "/Users/test/Images")),
        selectedFiles: .constant([]),
        outputFolder: .constant(nil),
        optimizationPreset: .constant(.balanced),
        widthString: .constant("1600"),
        targetFileSize: .constant(500),
        showProMode: .constant(false),
        isSmartMode: .constant(true),
        isConverting: .constant(false),
        progress: .constant(0),
        statusMessage: .constant(""),
        onStartOptimization: {
            // Preview action
        }
    )
} 