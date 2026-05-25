import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    self.contentViewController = flutterViewController

    // Fixed mobile portrait size (iPhone 14 Pro: 393 × 852)
    let mobileSize = CGSize(width: 393, height: 852)
    let screenFrame = NSScreen.main?.visibleFrame ?? .zero
    let origin = CGPoint(
      x: screenFrame.midX - mobileSize.width / 2,
      y: screenFrame.midY - mobileSize.height / 2
    )
    self.setFrame(CGRect(origin: origin, size: mobileSize), display: true)
    self.styleMask.remove(.resizable)

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()
  }
}
