import SwiftUI
import AppKit
import Models
import Utils

struct HistoryPanelView: View {
    let processedImages: [(
        original: NSImage,
        optimized: NSImage,
        originalSize: Int64,
        optimizedSize: Int64,
        quality: Float,
        contentType: ImageContentType
    )]
    
    let onShowComparison: (Int) -> Void
    @Binding var hoveredCard: String?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent")
                    .font(.title2)
                Spacer()
                Button("View All") {
                    // Could open a dedicated history window
                }
                .font(.subheadline)
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(processedImages.prefix(5).indices, id: \.self) { index in
                        historyThumbnail(for: index)
                    }
                }
                .padding(.horizontal, 4)
            }
        }
        .padding(16)
        .frame(width: 320)
        .background(
            RoundedRectangle(cornerRadius: 16).fill(historyMaterial)
        )
    }
    
    private func historyThumbnail(for index: Int) -> some View {
        let image = processedImages[index]
        
        return Button(action: { onShowComparison(index) }) {
            VStack(spacing: 6) {
                Image(nsImage: image.optimized)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 50, height: 50)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                
                Text("\(Int64.calculateReduction(original: image.originalSize, optimized: image.optimizedSize))%")
                    .font(.caption2)
                    .foregroundColor(.green)
            }
        }
        .buttonStyle(.plain)
        .scaleEffect(hoveredCard == "history-\(index)" ? 1.05 : 1.0)
        .onHover { isHovered in
            withAnimation(.easeInOut(duration: 0.2)) {
                hoveredCard = isHovered ? "history-\(index)" : nil
            }
        }
    }
    
    private var historyMaterial: AnyShapeStyle {
        if #available(macOS 12.0, *) {
            return AnyShapeStyle(Material.ultraThinMaterial)
        } else {
            return AnyShapeStyle(Color(NSColor.windowBackgroundColor))
        }
    }
}

#Preview {
    HistoryPanelView(
        processedImages: [],
        onShowComparison: { _ in },
        hoveredCard: .constant(nil)
    )
    .padding()
} 