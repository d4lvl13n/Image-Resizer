import SwiftUI

struct SelectedFilesHeaderView: View {
    @Binding var inputFolder: URL?
    @Binding var selectedFiles: [URL]
    @Binding var outputFolder: URL?
    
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
                return "\(selectedFiles.count) files"
            }
        } else {
            return inputFolder?.lastPathComponent ?? "No folder selected"
        }
    }
    
    var body: some View {
        HStack {
            Button(action: {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                    inputFolder = nil
                    selectedFiles = []
                    outputFolder = nil
                }
            }) {
                Image(systemName: "chevron.left")
                    .font(.title2)
                    .foregroundColor(.blue)
            }
            .buttonStyle(.plain)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Ready to Optimize")
                    .font(.largeTitle)
                    .fontWeight(.semibold)
                
                HStack(spacing: 8) {
                    Image(systemName: isFileMode ? "doc.on.doc.fill" : "folder.fill")
                        .foregroundColor(.blue)
                    Text(inputDisplayName)
                        .foregroundColor(.secondary)
                }
                .font(.title3)
            }
            
            Spacer()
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
} 