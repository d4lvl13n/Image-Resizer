import Foundation

public enum OutputConflictPolicy: String, CaseIterable, Codable, Sendable {
    case createCopy = "Create Copy"
    case overwrite = "Overwrite"
    case skip = "Skip"
    
    public var displayName: String {
        rawValue
    }
}
