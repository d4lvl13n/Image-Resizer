import SwiftUI
import Models

struct OutputSettingsView: View {
    @Binding var outputFolder: URL?
    let isFolderMode: Bool
    @Binding var includeSubfolders: Bool
    @Binding var openOutputOnCompletion: Bool
    @Binding var showComparisonOnFirstImage: Bool
    @Binding var outputConflictPolicy: OutputConflictPolicy
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Output & Workflow")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                Spacer()
            }
            
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Destination")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                    Text(outputFolderLabel)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
                
                Spacer()
                
                Button("Choose...") {
                    chooseOutputFolder()
                }
                .buttonStyle(.bordered)
                
                if outputFolder != nil {
                    Button("Auto") {
                        outputFolder = nil
                    }
                    .buttonStyle(.borderless)
                }
            }
            
            HStack {
                Text("If output exists")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
                Spacer()
                Picker("", selection: $outputConflictPolicy) {
                    ForEach(OutputConflictPolicy.allCases, id: \.self) { policy in
                        Text(policy.displayName).tag(policy)
                    }
                }
                .labelsHidden()
                .pickerStyle(.menu)
            }
            
            Toggle("Open output folder when finished", isOn: $openOutputOnCompletion)
                .toggleStyle(.switch)
            
            Toggle("Show comparison window after first image", isOn: $showComparisonOnFirstImage)
                .toggleStyle(.switch)
            
            if isFolderMode {
                Toggle("Include subfolders", isOn: $includeSubfolders)
                    .toggleStyle(.switch)
            }
        }
        .padding(16)
        .background(PremiumStyle.cardBackground(cornerRadius: 14))
    }
    
    private var outputFolderLabel: String {
        if let outputFolder {
            return outputFolder.path
        }
        return "Auto (next to input)"
    }
    
    private func chooseOutputFolder() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.prompt = "Choose"
        panel.title = "Choose Output Folder"
        if let outputFolder {
            panel.directoryURL = outputFolder
        }
        
        panel.begin { response in
            if response == .OK, let selectedFolder = panel.url {
                outputFolder = selectedFolder
            }
        }
    }
}

#Preview {
    OutputSettingsView(
        outputFolder: .constant(URL(fileURLWithPath: "/Users/test/Output")),
        isFolderMode: true,
        includeSubfolders: .constant(false),
        openOutputOnCompletion: .constant(true),
        showComparisonOnFirstImage: .constant(true),
        outputConflictPolicy: .constant(.createCopy)
    )
    .padding()
    .frame(width: 640)
}
