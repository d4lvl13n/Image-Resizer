import SwiftUI
import AppKit
@preconcurrency import Models
import Utils
import Components

@MainActor
struct ContentView: View {
    
    @State private var inputFolder: URL?       = nil
    @State private var selectedFiles: [URL]   = []  // New: track individual files
    @State private var outputFolder: URL?      = nil
    @State private var widthString: String     = "1600" // default width
    @State private var isConverting: Bool      = false
    @State private var statusMessage: String   = ""
    @State private var progress: Double = 0
    @State private var isSmartMode: Bool = true  // AI ON by default
    @State private var targetFileSize: Double = 500 // KB
    @State private var optimizationPreset: OptimizationPreset = .balanced
    @State private var showComparison: Bool = false
    @State private var currentComparison: (original: NSImage, optimized: NSImage)? = nil
    @State private var currentAnalysis: (type: ImageContentType, quality: Float)? = nil
    @State private var currentSizes: (original: Int64, optimized: Int64)? = nil
    @State private var processedImages: [(
        original: NSImage,
        optimized: NSImage,
        originalSize: Int64,
        optimizedSize: Int64,
        quality: Float,
        contentType: ImageContentType
    )] = []
    @State private var showLaunchAnimation = true
    @State private var totalSpaceSaved: Int64 = 0
    @State private var showSuccessPopup = false
    @State private var comparisonMode: ComparisonMode = .sideBySide
    @StateObject private var windowManager = WindowManager.shared
    @State private var showProMode = false  // Pro mode for advanced settings
    @State private var hoveredCard: String? = nil
    
    // Computed properties
    private var hasInput: Bool {
        inputFolder != nil || !selectedFiles.isEmpty
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Modern gradient background
                LinearGradient(
                    colors: [
                        Color(NSColor.windowBackgroundColor),
                        Color(NSColor.windowBackgroundColor).opacity(0.95),
                        Color(NSColor.controlBackgroundColor).opacity(0.3)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                if hasInput {
                    // Processing Interface - Now using extracted component
                    ProcessingInterfaceView(
                        inputFolder: $inputFolder,
                        selectedFiles: $selectedFiles,
                        outputFolder: $outputFolder,
                        optimizationPreset: $optimizationPreset,
                        widthString: $widthString,
                        targetFileSize: $targetFileSize,
                        showProMode: $showProMode,
                        isSmartMode: $isSmartMode,
                        isConverting: $isConverting,
                        progress: $progress,
                        statusMessage: $statusMessage,
                        onStartOptimization: {
                            await startConversion(isFinalResult: true)
                        }
                    )
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)
                    ))
                } else {
                    // Hero Landing Interface - Now using extracted component
                    HeroInterfaceView(
                        inputFolder: $inputFolder,
                        selectedFiles: $selectedFiles,
                        outputFolder: $outputFolder,
                        showLaunchAnimation: $showLaunchAnimation,
                        processedImages: processedImages,
                        totalSpaceSaved: totalSpaceSaved
                    )
                    .transition(.asymmetric(
                        insertion: .move(edge: .leading).combined(with: .opacity),
                        removal: .move(edge: .trailing).combined(with: .opacity)
                    ))
                }
                
                // Floating History Panel (always visible if has history)
                if !processedImages.isEmpty {
                    VStack {
                        Spacer()
                        HStack {
                            HistoryPanelView(
                                processedImages: processedImages,
                                onShowComparison: showComparison,
                                hoveredCard: $hoveredCard
                            )
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                            Spacer()
                        }
                    }
                    .padding()
                }
            }
        }
        .navigationTitle("")
        .onAppear {
            withAnimation(.easeOut(duration: 0.8).delay(0.2)) {
                showLaunchAnimation = false
            }
        }
        .onChange(of: showComparison) { newValue in
            if newValue, 
               let comparison = currentComparison,
               let sizes = currentSizes {
                let window = windowManager.createComparisonWindow(content: 
                    ComparisonImagesView(
                        originalImage: comparison.original,
                        optimizedImage: comparison.optimized,
                        originalSize: sizes.original,
                        optimizedSize: sizes.optimized,
                        zoomLevel: 1.0,
                        processedImages: processedImages,
                        selectedMode: $comparisonMode,
                        onImageSelected: { index in
                            let image = processedImages[index]
                            currentComparison = (image.original, image.optimized)
                            currentSizes = (image.originalSize, image.optimizedSize)
                            currentAnalysis = (image.contentType, image.quality)
                        }
                    )
                )
                window.makeKeyAndOrderFront(nil)
            }
        }
        .sheet(isPresented: $showSuccessPopup) {
            SuccessPopup(
                imagesCount: processedImages.count,
                totalSaved: totalSpaceSaved,
                isPresented: $showSuccessPopup
            )
        }
    }
    
    // MARK: - Helper Functions
    
    private func showComparison(for index: Int) {
        let image = processedImages[index]
        currentComparison = (image.original, image.optimized)
        currentSizes = (image.originalSize, image.optimizedSize)
        currentAnalysis = (image.contentType, image.quality)
        showComparison = true
    }
    
    // MARK: - Business Logic Functions (to be extracted to ViewModel in next refactor)
    
    private func startConversion(isFinalResult: Bool = true) async {
        isConverting = true
        progress = 0
        
        // Don't create comparison window yet - wait for first image to be processed
        
        // Determine images to process
        let imagesToProcess: [URL]
        let baseOutputFolder: URL
        
        if !selectedFiles.isEmpty {
            // File mode: process only selected files
            imagesToProcess = selectedFiles
            
            // Create output folder based on first file's location
            if let firstFile = selectedFiles.first {
                baseOutputFolder = outputFolder ?? firstFile.deletingLastPathComponent()
                    .appendingPathComponent("optimized-images")
            } else {
                await MainActor.run {
                    self.statusMessage.append("[ERROR] No files selected.\n")
                    self.isConverting = false
                }
                return
            }
        } else {
            // Folder mode: process all images in the folder
            guard let inFolder = inputFolder else {
                await MainActor.run {
                    self.statusMessage.append("[ERROR] No input folder selected.\n")
                    self.isConverting = false
                }
                return
            }
            
            // Auto-create output folder if not set
            baseOutputFolder = outputFolder ?? inFolder.deletingLastPathComponent()
                .appendingPathComponent("\(inFolder.lastPathComponent)-optimized")
            
            // Get all image files in input folder
            do {
                let fileManager = FileManager.default
                let allFiles = try fileManager.contentsOfDirectory(at: inFolder, includingPropertiesForKeys: nil)
                imagesToProcess = allFiles.filter { url in
                    let pathExtension = url.pathExtension.lowercased()
                    return ["jpg", "jpeg", "png", "heic", "tiff", "bmp"].contains(pathExtension)
                }
                
                if imagesToProcess.isEmpty {
                    await MainActor.run {
                        self.statusMessage.append("[INFO] No image files found in selected folder.\n")
                        self.isConverting = false
                    }
                    return
                }
            } catch {
                await MainActor.run {
                    self.statusMessage.append("[ERROR] Failed to read input folder: \(error.localizedDescription)\n")
                    self.isConverting = false
                }
                return
            }
        }
        
        // Process the images
        await processImages(imagesToProcess, outputFolder: baseOutputFolder, isFinalResult: isFinalResult)
        
        await MainActor.run {
            self.isConverting = false
            if isFinalResult && !processedImages.isEmpty {
                self.showSuccessPopup = true
            }
        }
    }
    
    private func processImages(_ imagesToProcess: [URL], outputFolder: URL, isFinalResult: Bool) async {
        let fileManager = FileManager.default
        
        // Create output folder if it doesn't exist
        do {
            try fileManager.createDirectory(at: outputFolder, withIntermediateDirectories: true, attributes: nil)
        } catch {
            await MainActor.run {
                self.statusMessage.append("[ERROR] Failed to create output folder: \(error.localizedDescription)\n")
            }
            return
        }
        
        await MainActor.run {
            self.statusMessage.append("[INFO] Starting batch conversion of \(imagesToProcess.count) images...\n")
            self.statusMessage.append("[INFO] Output folder: \(outputFolder.path)\n")
        }
        
        guard let cwebpPath = findCWebP() else {
            await MainActor.run {
                self.statusMessage.append("[ERROR] cwebp not found. Please ensure WebP tools are installed.\n")
            }
            return
        }
        
        var batchSpaceSaved: Int64 = 0
        let totalImages = imagesToProcess.count
        
        for (index, imageURL) in imagesToProcess.enumerated() {
            let fileName = imageURL.deletingPathExtension().lastPathComponent
            let outputURL = outputFolder.appendingPathComponent("\(fileName).webp")
            
            await MainActor.run {
                self.progress = Double(index) / Double(totalImages)
                self.statusMessage.append("[INFO] Processing \(fileName)...\n")
            }
            
            // Get target width from widthString
            let _ = Int(widthString) ?? 1600
            
            // Analyze image with AI before processing
            do {
                let contentType = try await ImageAnalyzer.analyzeImage(NSImage(contentsOfFile: imageURL.path)!)
                
                await MainActor.run {
                    self.statusMessage.append("[AI] Detected: \(contentType.rawValue.capitalized)\n")
                }
                
                // Use AI-recommended quality based on analysis and preset
                let targetSizeKB = optimizationPreset == .custom ? targetFileSize : optimizationPreset.targetSize
                
                // Process the image with AI settings
                let _ = await optimizeImage(
                    inputPath: imageURL.path,
                    outputPath: outputURL.path,
                    targetSize: targetSizeKB,
                    cwebpPath: cwebpPath
                )
                
                // Load and compare images for the UI
                if let (originalImage, optimizedImage, finalQuality) = try await loadAndCompare(
                    inputPath: imageURL.path,
                    outputPath: outputURL.path
                ) {
                    let originalSize = try fileManager.attributesOfItem(atPath: imageURL.path)[.size] as? Int64 ?? 0
                    let optimizedSize = try fileManager.attributesOfItem(atPath: outputURL.path)[.size] as? Int64 ?? 0
                    let spaceSaved = originalSize - optimizedSize
                    batchSpaceSaved += spaceSaved
                    
                    await MainActor.run {
                        // Add to processed images for UI
                        self.processedImages.append((
                            original: originalImage,
                            optimized: optimizedImage,
                            originalSize: originalSize,
                            optimizedSize: optimizedSize,
                            quality: finalQuality,
                            contentType: contentType
                        ))
                        
                        // Update current comparison if this is the first image
                        if self.currentComparison == nil {
                            self.currentComparison = (originalImage, optimizedImage)
                            self.currentSizes = (originalSize, optimizedSize)
                            self.currentAnalysis = (contentType, finalQuality)
                            
                            // Create and show comparison window for the first image
                            if self.windowManager.comparisonWindow == nil {
                                let window = self.windowManager.createComparisonWindow(content: 
                                    ComparisonImagesView(
                                        originalImage: originalImage,
                                        optimizedImage: optimizedImage,
                                        originalSize: originalSize,
                                        optimizedSize: optimizedSize,
                                        zoomLevel: 1.0,
                                        processedImages: self.processedImages,
                                        selectedMode: self.$comparisonMode,
                                        onImageSelected: { index in
                                            let image = self.processedImages[index]
                                            self.currentComparison = (image.original, image.optimized)
                                            self.currentSizes = (image.originalSize, image.optimizedSize)
                                            self.currentAnalysis = (image.contentType, image.quality)
                                        }
                                    )
                                )
                                window.makeKeyAndOrderFront(nil)
                            }
                        }
                        
                        let reduction = Int64.calculateReduction(original: originalSize, optimized: optimizedSize)
                        self.statusMessage.append("[SUCCESS] \(fileName): \(reduction)% smaller (\(Double(spaceSaved).formatFileSize()) saved)\n")
                    }
                }
                
            } catch {
                await MainActor.run {
                    self.statusMessage.append("[ERROR] Failed to process \(fileName): \(error.localizedDescription)\n")
                }
            }
        }
        
        await MainActor.run {
            self.totalSpaceSaved += batchSpaceSaved
            self.progress = 1.0
            self.statusMessage.append("[COMPLETE] Batch processing finished. Total saved: \(Double(batchSpaceSaved).formatFileSize())\n")
        }
    }
    
    // MARK: - Utility Functions (to be moved to Services)
    
    private func shell(_ command: String) -> String {
        let task = Process()
        let pipe = Pipe()
        
        task.standardOutput = pipe
        task.standardError = pipe
        task.arguments = ["-c", command]
        task.launchPath = "/bin/zsh"
        task.standardInput = nil
        
        do {
            try task.run()
            
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            let output = String(data: data, encoding: .utf8) ?? ""
            
            task.waitUntilExit()
            return output
        } catch {
            return "Error: \(error.localizedDescription)"
        }
    }
    
    private func findCWebP() -> String? {
        // First check if cwebp is in the app bundle
        if let bundlePath = Bundle.main.path(forResource: "cwebp", ofType: nil) {
            return bundlePath
        }
        
        // Check common installation paths
        let commonPaths = [
            "/opt/homebrew/bin/cwebp",
            "/usr/local/bin/cwebp",
            "/usr/bin/cwebp"
        ]
        
        for path in commonPaths {
            if FileManager.default.fileExists(atPath: path) {
                return path
            }
        }
        
        // Try to find via which command
        let whichOutput = shell("which cwebp").trimmingCharacters(in: .whitespacesAndNewlines)
        if !whichOutput.isEmpty && !whichOutput.contains("not found") && !whichOutput.contains("Error") {
            return whichOutput
        }
        
        return nil
    }
    
    private func optimizeImage(inputPath: String, outputPath: String, targetSize: Double, cwebpPath: String) async -> (quality: Int, size: Double) {
        // Capture main actor values before entering background queue
        let capturedWidthString = widthString
        let capturedPreset = optimizationPreset
        
        return await withUnsafeContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                // Get target width
                let targetWidth = Int(capturedWidthString) ?? 1600
                
                // Start with AI-recommended quality based on preset
                var currentQuality = capturedPreset.baseQuality
                var bestQuality = currentQuality
                var bestSize: Double = 0
                
                let maxAttempts = 5
                for _ in 1...maxAttempts {
                    let resizeArgs = targetWidth > 0 ? "-resize \(targetWidth) 0" : ""
                    let command = "\(cwebpPath) \(resizeArgs) -q \(currentQuality) \"\(inputPath)\" -o \"\(outputPath)\""
                    
                    // Create a simple shell execution here since we can't call the main actor method
                    let task = Process()
                    let pipe = Pipe()
                    task.standardOutput = pipe
                    task.standardError = pipe
                    task.arguments = ["-c", command]
                    task.launchPath = "/bin/zsh"
                    task.standardInput = nil
                    
                    do {
                        try task.run()
                        let data = pipe.fileHandleForReading.readDataToEndOfFile()
                        let output = String(data: data, encoding: .utf8) ?? ""
                        task.waitUntilExit()
                        
                        if output.contains("Error") {
                            // If error, try without resize
                            let fallbackCommand = "\(cwebpPath) -q \(currentQuality) \"\(inputPath)\" -o \"\(outputPath)\""
                            let fallbackTask = Process()
                            let fallbackPipe = Pipe()
                            fallbackTask.standardOutput = fallbackPipe
                            fallbackTask.standardError = fallbackPipe
                            fallbackTask.arguments = ["-c", fallbackCommand]
                            fallbackTask.launchPath = "/bin/zsh"
                            fallbackTask.standardInput = nil
                            
                            try fallbackTask.run()
                            let fallbackData = fallbackPipe.fileHandleForReading.readDataToEndOfFile()
                            let fallbackOutput = String(data: fallbackData, encoding: .utf8) ?? ""
                            fallbackTask.waitUntilExit()
                            
                            if fallbackOutput.contains("Error") {
                                continue
                            }
                        }
                        
                        // Check file size
                        let attributes = try FileManager.default.attributesOfItem(atPath: outputPath)
                        let fileSize = attributes[.size] as? Int64 ?? 0
                        let fileSizeKB = Double(fileSize) / 1024.0
                        
                        bestSize = fileSizeKB
                        bestQuality = currentQuality
                        
                        // If we're close to target size, we're done
                        if abs(fileSizeKB - targetSize) < targetSize * 0.1 {
                            break
                        }
                        
                        // Adjust quality for next attempt
                        if fileSizeKB > targetSize {
                            currentQuality = max(10, currentQuality - 10)
                        } else {
                            currentQuality = min(95, currentQuality + 5)
                        }
                        
                    } catch {
                        break
                    }
                }
                
                continuation.resume(returning: (quality: bestQuality, size: bestSize))
            }
        }
    }
    
    private func trackOptimizationResults(_ results: [(quality: Int, size: Double)]) async {
        // This could be used to improve AI recommendations over time
        let avgQuality = results.map(\.quality).reduce(0, +) / results.count
        let avgSize = results.map(\.size).reduce(0, +) / Double(results.count)
        
        await MainActor.run {
            self.statusMessage.append("[ANALYTICS] Avg Quality: \(avgQuality)%, Avg Size: \(String(format: "%.1f", avgSize))KB\n")
        }
    }
    
    private func loadAndCompare(inputPath: String, outputPath: String) async throws -> (NSImage, NSImage, Float)? {
        return try await withUnsafeThrowingContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    guard let originalImage = NSImage(contentsOfFile: inputPath),
                          let optimizedImage = NSImage(contentsOfFile: outputPath) else {
                        continuation.resume(returning: nil)
                        return
                    }
                    
                    // Calculate a simple quality metric based on file sizes
                    let originalSize = try FileManager.default.attributesOfItem(atPath: inputPath)[.size] as? Int64 ?? 0
                    let optimizedSize = try FileManager.default.attributesOfItem(atPath: outputPath)[.size] as? Int64 ?? 0
                    
                    let compressionRatio = Float(optimizedSize) / Float(originalSize)
                    let qualityScore = 1.0 - compressionRatio // Simplified quality metric
                    
                    continuation.resume(returning: (originalImage, optimizedImage, qualityScore))
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }
}

// Supporting views
struct FolderSelectionRow: View {
    let label: String
    let folder: URL?
    let action: () -> Void
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(label)
                    .fontWeight(.medium)
                if let folder = folder {
                    Text(folder.lastPathComponent)
                        .foregroundColor(.blue)
                } else {
                    Text("No folder selected")
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            Button("Choose...", action: action)
                .buttonStyle(.bordered)
        }
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color.accentColor)
            .foregroundColor(.white)
            .cornerRadius(8)
            .opacity(configuration.isPressed ? 0.8 : 1.0)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}

// First, create a new view for the header
struct HeaderView: View {
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: "photo.stack.fill")
                .font(.system(size: 36))
                .foregroundStyle(.blue)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("WebP Batch Converter")
                    .font(.title)
                    .fontWeight(.semibold)
                Text("Convert and optimize your images")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.bottom, 8)
    }
}

// Create a styled section view
struct SectionView<Content: View>: View {
    let title: String
    let content: Content
    
    init(_ title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .foregroundColor(.secondary)
            
            content
                .padding()
                .background(Color(NSColor.controlBackgroundColor))
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
}

// Add a new view for history items
struct HistoryItemView: View {
    let image: (
        original: NSImage,
        optimized: NSImage,
        originalSize: Int64,
        optimizedSize: Int64,
        quality: Float,
        contentType: ImageContentType
    )
    let index: Int
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                // Thumbnail
                Image(nsImage: image.optimized)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 40, height: 40)
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                
                // Info
                VStack(alignment: .leading, spacing: 4) {
                    Text("Image \(index + 1)")
                        .fontWeight(.medium)
                    HStack {
                        Image(systemName: "arrow.down.circle.fill")
                            .foregroundColor(.green)
                            .font(.caption2)
                        Text("\(Int64.calculateReduction(original: image.originalSize, optimized: image.optimizedSize))%")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(.plain)
    }
}