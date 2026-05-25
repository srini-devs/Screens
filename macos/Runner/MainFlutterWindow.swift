import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    self.contentViewController = flutterViewController

    let fixedSize = CGSize(width: 430, height: 932)
    let origin = self.frame.origin
    self.setFrame(NSRect(origin: origin, size: fixedSize), display: true)
    self.minSize = fixedSize
    self.maxSize = fixedSize
    self.styleMask.remove(.resizable)

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()
  }
}
