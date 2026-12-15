import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    self.contentViewController = flutterViewController

    // Keep in step with the Windows and Linux runners. Below this the pages
    // become too cramped to use.
    self.contentMinSize = NSSize(width: 900, height: 600)
    var size = NSSize(width: 1280, height: 800)
    if let visible = self.screen?.visibleFrame {
      size.width = min(size.width, visible.width)
      size.height = min(size.height, visible.height)
    }
    self.setContentSize(size)
    self.center()

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()
  }
}
