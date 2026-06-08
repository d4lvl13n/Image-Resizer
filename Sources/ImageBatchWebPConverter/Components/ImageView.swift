import SwiftUI
import AppKit
import Utils

public struct ImageView: View {
    let image: NSImage
    let size: Int64
    let label: String
    let zoomLevel: CGFloat
    
    public init(image: NSImage, size: Int64, label: String, zoomLevel: CGFloat) {
        self.image = image
        self.size = size
        self.label = label
        self.zoomLevel = zoomLevel
    }
    
    public var body: some View {
        VStack(spacing: 0) {
            // Modern header with glass morphism
            HStack {
                Text(label)
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Text(Double(size).formatFileSize())
                    .font(.callout)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background {
                        if #available(macOS 12.0, *) {
                            Capsule().fill(Material.regularMaterial)
                        } else {
                            Capsule().fill(Color(NSColor.controlBackgroundColor))
                        }
                    }
            }
            .padding(16)
            .background(headerMaterial)
            
            // Image container
            GeometryReader { geometry in
                ScrollView([.horizontal, .vertical]) {
                    Image(nsImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(
                            width: geometry.size.width * zoomLevel,
                            height: geometry.size.height * zoomLevel
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                .background(containerMaterial)
            }
        }
    }
    
    private var headerMaterial: AnyShapeStyle {
        if #available(macOS 12.0, *) {
            return AnyShapeStyle(Material.ultraThinMaterial)
        } else {
            return AnyShapeStyle(Color(NSColor.windowBackgroundColor))
        }
    }
    
    private var containerMaterial: AnyShapeStyle {
        if #available(macOS 12.0, *) {
            return AnyShapeStyle(Material.regularMaterial)
        } else {
            return AnyShapeStyle(Color(NSColor.controlBackgroundColor))
        }
    }
} 