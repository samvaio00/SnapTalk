import SwiftUI
import AVKit

/// A video player specifically designed for portrait fullscreen videos
struct PortraitVideoPlayer: UIViewControllerRepresentable {
    let player: AVPlayer
    
    func makeUIViewController(context: Context) -> PortraitVideoPlayerViewController {
        let controller = PortraitVideoPlayerViewController()
        controller.player = player
        return controller
    }
    
    func updateUIViewController(_ uiViewController: PortraitVideoPlayerViewController, context: Context) {
        uiViewController.player = player
    }
}

class PortraitVideoPlayerViewController: UIViewController {
    var player: AVPlayer? {
        didSet {
            playerLayer?.player = player
        }
    }
    
    private var playerLayer: AVPlayerLayer?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        
        // Create player layer
        let layer = AVPlayerLayer()
        layer.videoGravity = .resizeAspectFill // Fill screen, cropping if needed
        layer.frame = view.bounds
        view.layer.addSublayer(layer)
        playerLayer = layer
        
        // Set player
        layer.player = player
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        playerLayer?.frame = view.bounds
    }
    
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .portrait
    }
    
    override var prefersStatusBarHidden: Bool {
        return true
    }
}

// MARK: - Portrait Video View (SwiftUI)
struct PortraitVideoView: View {
    let player: AVPlayer
    
    var body: some View {
        PortraitVideoPlayer(player: player)
            .ignoresSafeArea()
            .background(Color.black)
    }
}
