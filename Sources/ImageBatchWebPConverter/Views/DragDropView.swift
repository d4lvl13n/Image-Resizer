import SwiftUI
import UniformTypeIdentifiers

struct DragDropView: View {
    @Binding var inputFolder: URL?
    @Binding var selectedFiles: [URL]
    @State private var isDragging = false
    @State private var isHovered = false
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .strokeBorder(
                    isDragging ? PremiumStyle.accent : Color.secondary.opacity(0.25),
                    style: StrokeStyle(lineWidth: isDragging ? 2 : 1.25, dash: [5, 6])
                )
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.clear)
                )
                .shadow(color: isHovered ? PremiumStyle.accent.opacity(0.08) : .clear, radius: 12, x: 0, y: 6)
                .scaleEffect(isDragging ? 1.01 : (isHovered ? 1.004 : 1.0))
                .animation(.spring(response: 0.4, dampingFraction: 0.85), value: isDragging)
                .animation(.easeInOut(duration: 0.2), value: isHovered)
            
            VStack(spacing: 22) {
                ZStack {
                    Circle()
                        .fill(PremiumStyle.accent.opacity(isDragging ? 0.18 : 0.08))
                        .frame(width: 72, height: 72)
                    
                    Image(systemName: isDragging ? "arrow.down.circle.fill" : "plus.circle")
                        .font(.system(size: 32, weight: .light))
                        .foregroundStyle(isDragging ? PremiumStyle.accent : .secondary)
                }
                
                VStack(spacing: 10) {
                    Text(isDragging ? "Drop to optimize" : "Drag images or folders")
                        .font(.system(size: 22, weight: .semibold, design: .rounded))
                        .foregroundColor(isDragging ? PremiumStyle.accent : .primary)
                    
                    Group {
                        if !selectedFiles.isEmpty {
                            HStack(spacing: 6) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                                Text("\(selectedFiles.count) files selected")
                            }
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.green)
                        } else if inputFolder != nil {
                            HStack(spacing: 6) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                                Text("Folder selected")
                            }
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.green)
                        } else {
                            VStack(spacing: 6) {
                                Text("Click to browse")
                                    .font(.system(size: 13, weight: .medium, design: .rounded))
                                    .foregroundColor(PremiumStyle.accent)
                                
                                Text("JPEG, PNG, HEIC, TIFF")
                                    .font(.system(size: 12, weight: .regular))
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .animation(.easeInOut(duration: 0.2), value: selectedFiles.count)
                    .animation(.easeInOut(duration: 0.2), value: inputFolder != nil)
                }
            }
            .padding(36)
        }
        .frame(height: 320)
        .contentShape(Rectangle())
        .onDrop(of: [.fileURL], isTargeted: $isDragging) { providers in
            handleDrop(providers: providers)
            return true
        }
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.2)) {
                isHovered = hovering
            }
        }
        .onTapGesture {
            // Show an alert with options for files or folders
            let alert = NSAlert()
            alert.messageText = "What would you like to select?"
            alert.informativeText = "Choose whether to select individual files or an entire folder containing images."
            
            alert.addButton(withTitle: "Select Files")
            alert.addButton(withTitle: "Select Folder")
            alert.addButton(withTitle: "Cancel")
            
            let response = alert.runModal()
            
            switch response {
            case .alertFirstButtonReturn:
                selectFiles()
            case .alertSecondButtonReturn:
                selectFolder()
            default:
                break
            }
        }
    }
    
    private func handleDrop(providers: [NSItemProvider]) {
        var droppedFiles: [URL] = []
        var droppedFolder: URL? = nil
        
        let group = DispatchGroup()
        
        for provider in providers {
            group.enter()
            provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, error in
                defer { group.leave() }
                
                if let data = item as? Data,
                   let url = URL(dataRepresentation: data, relativeTo: nil) {
                    
                    var isDirectory: ObjCBool = false
                    if FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory) {
                        if isDirectory.boolValue {
                            droppedFolder = url
                        } else if isImageFile(url) {
                            droppedFiles.append(url)
                        }
                    }
                }
            }
        }
        
        group.notify(queue: .main) {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                // Clear previous selection
                self.selectedFiles = []
                self.inputFolder = nil
                
                // Prioritize folder if both files and folder are dropped
                if let folder = droppedFolder {
                    self.inputFolder = folder
                } else if !droppedFiles.isEmpty {
                    self.selectedFiles = droppedFiles
                }
            }
        }
    }
    
    private func isImageFile(_ url: URL) -> Bool {
        let imageExtensions = ["jpg", "jpeg", "png", "bmp", "tif", "tiff", "heic"]
        return imageExtensions.contains(url.pathExtension.lowercased())
    }
    
    private func selectFiles() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.allowsMultipleSelection = true
        panel.allowedContentTypes = [.jpeg, .png, .bmp, .tiff, .heic]
        panel.message = "Select image files to convert to WebP format"
        panel.prompt = "Select"
        panel.title = "Choose Images"
        
        // Set a default directory (Desktop or Pictures)
        if let picturesURL = FileManager.default.urls(for: .picturesDirectory, in: .userDomainMask).first {
            panel.directoryURL = picturesURL
        }
        
        panel.begin { response in
            if response == .OK {
                let selectedURLs = panel.urls
                
                // Validate all selected files are images
                let validImageFiles = selectedURLs.filter { url in
                    self.isImageFile(url)
                }
                
                if validImageFiles.isEmpty {
                    // Show error if no valid images
                    DispatchQueue.main.async {
                        let alert = NSAlert()
                        alert.messageText = "No valid image files selected"
                        alert.informativeText = "Please select image files (JPEG, PNG, BMP, TIFF, HEIC)."
                        alert.alertStyle = .warning
                        alert.runModal()
                    }
                    return
                }
                
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                    // Clear folder selection when files are selected
                    self.inputFolder = nil
                    self.selectedFiles = validImageFiles
                }
                
                // Show success feedback
                if validImageFiles.count != selectedURLs.count {
                    DispatchQueue.main.async {
                        let alert = NSAlert()
                        alert.messageText = "Some files were filtered out"
                        alert.informativeText = "\(validImageFiles.count) of \(selectedURLs.count) files were valid images and will be processed."
                        alert.alertStyle = .informational
                        alert.runModal()
                    }
                }
            }
        }
    }
    
    private func selectFolder() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.message = "Select a folder containing images to convert"
        panel.prompt = "Select Folder"
        panel.title = "Choose Image Folder"
        
        // Set a default directory (Desktop or Pictures)
        if let picturesURL = FileManager.default.urls(for: .picturesDirectory, in: .userDomainMask).first {
            panel.directoryURL = picturesURL
        }
        
        panel.begin { response in
            if response == .OK, let selectedFolder = panel.url {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                    // Clear file selection when folder is selected
                    self.selectedFiles = []
                    self.inputFolder = selectedFolder
                }
            }
        }
    }
    
}
