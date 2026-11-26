import UIKit
import WebKit

class ViewController: UIViewController, WKScriptMessageHandler, WKNavigationDelegate {
    private var webView: WKWebView!

    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .lightContent
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 15/255, green: 23/255, blue: 42/255, alpha: 1.0)

        let contentController = WKUserContentController()
        contentController.add(self, name: "iosPrint")
        contentController.add(self, name: "iosShareCSV")

        let config = WKWebViewConfiguration()
        config.userContentController = contentController
        config.defaultWebpagePreferences.allowsContentJavaScript = true

        webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = self
        webView.translatesAutoresizingMaskIntoConstraints = false
        webView.scrollView.bounces = false
        webView.isOpaque = false
        webView.backgroundColor = UIColor(red: 241/255, green: 245/255, blue: 249/255, alpha: 1.0)
        view.addSubview(webView)

        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.topAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])

        if let htmlURL = Bundle.main.url(forResource: "SBC_Safety_App_iOS", withExtension: "html") {
            webView.loadFileURL(htmlURL, allowingReadAccessTo: htmlURL.deletingLastPathComponent())
        }
    }

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        if message.name == "iosPrint" {
            let dict = message.body as? [String: Any]
            let jobName = (dict?["title"] as? String) ?? "SBC Safety Report"
            let printInfo = UIPrintInfo(dictionary: nil)
            printInfo.outputType = .general
            printInfo.jobName = jobName

            let printController = UIPrintInteractionController.shared
            printController.printInfo = printInfo
            printController.printFormatter = webView.viewPrintFormatter()
            printController.present(animated: true, completionHandler: nil)
        } else if message.name == "iosShareCSV" {
            guard let dict = message.body as? [String: Any],
                  let filename = dict["filename"] as? String,
                  let content = dict["content"] as? String else { return }

            let safeName = filename.replacingOccurrences(of: "/", with: "_")
            let tmpURL = FileManager.default.temporaryDirectory.appendingPathComponent(safeName)
            do {
                try content.write(to: tmpURL, atomically: true, encoding: .utf8)
                let activityVC = UIActivityViewController(activityItems: [tmpURL], applicationActivities: nil)
                if let pop = activityVC.popoverPresentationController {
                    pop.sourceView = self.view
                    pop.sourceRect = CGRect(x: self.view.bounds.midX, y: 80, width: 0, height: 0)
                }
                present(activityVC, animated: true, completion: nil)
            } catch {
                print("CSV export error: \(error)")
            }
        }
    }
}
