import Foundation
import Combine

final class AnimationLog: ObservableObject {
    static let shared = AnimationLog()
    
    @Published var entries: [String] = []
    
    private let maxEntries = 500
    private let logFileURL: URL
    private let fileQueue = DispatchQueue(label: "AnimationLog.fileQueue")
    
    private init() {
        let cachesDirectory = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first!
        logFileURL = cachesDirectory.appendingPathComponent("animation_debug.log")
        
        fileQueue.sync {
            if !FileManager.default.fileExists(atPath: logFileURL.path) {
                FileManager.default.createFile(atPath: logFileURL.path, contents: nil, attributes: nil)
            } else {
                if let content = try? String(contentsOf: logFileURL, encoding: .utf8) {
                    let lines = content.components(separatedBy: .newlines).filter { !$0.isEmpty }
                    DispatchQueue.main.async {
                        self.entries = Array(lines.suffix(self.maxEntries))
                    }
                }
            }
        }
    }
    
    func add(_ message: String) {
        let timestamp = ISO8601DateFormatter().string(from: Date())
        let logEntry = "[\(timestamp)] \(message)"
        
        DispatchQueue.main.async {
            self.entries.append(logEntry)
            if self.entries.count > self.maxEntries {
                self.entries.removeFirst(self.entries.count - self.maxEntries)
            }
        }
        
        fileQueue.async {
            if let handle = try? FileHandle(forWritingTo: self.logFileURL) {
                defer { try? handle.close() }
                try? handle.seekToEnd()
                if let data = (logEntry + "\n").data(using: .utf8) {
                    try? handle.write(contentsOf: data)
                }
            } else {
                try? (logEntry + "\n").write(to: self.logFileURL, atomically: true, encoding: .utf8)
            }
        }
    }
    
    func clear() {
        DispatchQueue.main.async {
            self.entries.removeAll()
        }
        fileQueue.async {
            try? "".write(to: self.logFileURL, atomically: true, encoding: .utf8)
        }
    }
    
    func exportURL() -> URL {
        return logFileURL
    }
}
