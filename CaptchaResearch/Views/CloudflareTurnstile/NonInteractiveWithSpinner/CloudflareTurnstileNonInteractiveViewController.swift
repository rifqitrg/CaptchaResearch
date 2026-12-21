//
//  CloudflareTurnstileNonInteractiveViewController.swift
//  CaptchaResearch
//
//  Created by rifqi triginandri on 17/12/26.
//

import UIKit
import WebKit

// MARK: - Cloudflare Turnstile Non-Interactive View Controller

final class CloudflareTurnstileNonInteractiveViewController: UIViewController {

    // MARK: - Properties

    private let helper = CloudflareTurnstileNonInteractiveHelper()
    private let statusLabel = UILabel()
    private var webView: WKWebView!
    private var messageHandler: WeakScriptMessageHandler?

    private let mainStackView = UIStackView()
    private let contentStackView = UIStackView()
    private let successView = UIView()
    private let tokenTextView = UITextView()

    var onTokenReceived: ((String) -> Void)?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        setupWebView()
        setupLayout()
        setupSuccessView()
        loadTurnstile()
    }

    deinit {
        webView?.configuration.userContentController
            .removeScriptMessageHandler(forName: "turnstile")
    }

    // MARK: - Setup

    private func setupView() {
        title = "Cloudflare Turnstile - Non-Interactive"
        view.backgroundColor = .systemBackground

        statusLabel.text = "Initializing Cloudflare Turnstile..."
        statusLabel.font = .systemFont(ofSize: 14)
        statusLabel.textColor = .secondaryLabel
        statusLabel.textAlignment = .center
        statusLabel.numberOfLines = 0
    }

    private func setupWebView() {
        let configuration = WKWebViewConfiguration()
        configuration.defaultWebpagePreferences
            .allowsContentJavaScript = true
        configuration.websiteDataStore = .default()

        let contentController = configuration.userContentController
        messageHandler = WeakScriptMessageHandler(delegate: self)

        if let messageHandler {
            contentController.add(messageHandler, name: "turnstile")
        }

        webView = WKWebView(
            frame: .zero,
            configuration: configuration
        )

        webView.navigationDelegate = self
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.scrollView.isScrollEnabled = false
    }

    private func setupLayout() {
        let resetButton = UIButton(type: .system)
        resetButton.setTitle("Reset Verification", for: .normal)
        resetButton.addTarget(
            self,
            action: #selector(resetVerification),
            for: .touchUpInside
        )

        contentStackView.axis = .vertical
        contentStackView.spacing = 16
        contentStackView.alignment = .fill

        contentStackView.addArrangedSubview(statusLabel)
        contentStackView.addArrangedSubview(webView)
        contentStackView.addArrangedSubview(resetButton)

        mainStackView.axis = .vertical
        mainStackView.spacing = 24
        mainStackView.alignment = .fill

        mainStackView.addArrangedSubview(contentStackView)
        mainStackView.addArrangedSubview(successView)

        view.addSubview(mainStackView)

        mainStackView.translatesAutoresizingMaskIntoConstraints = false
        webView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            mainStackView.topAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.topAnchor,
                constant: 24
            ),
            mainStackView.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: 20
            ),
            mainStackView.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -20
            ),

            webView.heightAnchor.constraint(equalToConstant: 100)
        ])
    }
    
    
    // MARK: - Success View

    private func setupSuccessView() {
        successView.backgroundColor = .systemBackground
        successView.isHidden = true

        let iconView = UIImageView(
            image: UIImage(systemName: "checkmark.circle.fill")
        )
        iconView.tintColor = .systemGreen
        iconView.contentMode = .scaleAspectFit

        NSLayoutConstraint.activate([
            iconView.widthAnchor.constraint(equalToConstant: 64),
            iconView.heightAnchor.constraint(equalToConstant: 64)
        ])

        let titleLabel = UILabel()
        titleLabel.text = "CAPTCHA Successful"
        titleLabel.font = .boldSystemFont(ofSize: 22)
        titleLabel.textAlignment = .center
        titleLabel.textColor = .label

        let descriptionLabel = UILabel()
        descriptionLabel.text =
            "Cloudflare Turnstile Non-Interactive verification completed successfully."
        descriptionLabel.font = .systemFont(ofSize: 14)
        descriptionLabel.textColor = .secondaryLabel
        descriptionLabel.textAlignment = .center
        descriptionLabel.numberOfLines = 0

        let tokenLabel = UILabel()
        tokenLabel.text = "Token"
        tokenLabel.font = .boldSystemFont(ofSize: 15)
        tokenLabel.textColor = .label

        tokenTextView.font = .monospacedSystemFont(
            ofSize: 12,
            weight: .regular
        )
        tokenTextView.textColor = .label
        tokenTextView.backgroundColor = .secondarySystemBackground
        tokenTextView.layer.cornerRadius = 12
        tokenTextView.isEditable = false
        tokenTextView.isScrollEnabled = true
        tokenTextView.textContainerInset = UIEdgeInsets(
            top: 12,
            left: 10,
            bottom: 12,
            right: 10
        )

        let stackView = UIStackView(
            arrangedSubviews: [
                iconView,
                titleLabel,
                descriptionLabel,
                tokenLabel,
                tokenTextView
            ]
        )

        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.alignment = .fill

        successView.addSubview(stackView)
        stackView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(
                equalTo: successView.topAnchor
            ),
            stackView.leadingAnchor.constraint(
                equalTo: successView.leadingAnchor
            ),
            stackView.trailingAnchor.constraint(
                equalTo: successView.trailingAnchor
            ),
            stackView.bottomAnchor.constraint(
                equalTo: successView.bottomAnchor
            ),
            tokenTextView.heightAnchor.constraint(
                equalToConstant: 180
            )
        ])
    }

    // MARK: - Show Success

    private func showSuccessView(token: String) {
        tokenTextView.text = token.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        contentStackView.isHidden = false

        successView.isHidden = false

        statusLabel.text = "Cloudflare verification successful."

        print("Turnstile Non-Interactive token received successfully.")
    }
    
    // MARK: - Load Turnstile

    private func loadTurnstile() {
        statusLabel.text = "Loading Cloudflare Turnstile..."

        webView.loadHTMLString(
            helper.makeHTML(),
            baseURL: helper.baseURL
        )
    }

    // MARK: - Reset

    @objc
    private func resetVerification() {
        statusLabel.text = "Resetting verification..."

        webView.evaluateJavaScript(
            "window.resetTurnstile();"
        ) { [weak self] _, error in
            if let error {
                self?.statusLabel.text =
                    "Unable to reset: \(error.localizedDescription)"
            }
        }
    }

    // MARK: - Handle Result

    private func handleMessage(_ message: WKScriptMessage) {
        guard
            let payload = message.body as? [String: Any],
            let type = payload["type"] as? String
        else {
            return
        }

        switch type {
        case "loading":
            statusLabel.text = "Loading Cloudflare Turnstile script..."

        case "initialized":
            statusLabel.text =
                "Turnstile initialized. Waiting for automatic verification..."

        case "success":
            guard
                let token = payload["token"] as? String,
                !token.isEmpty
            else {
                statusLabel.text = "Invalid token received."
                return
            }

            showSuccessView(token: token)
            onTokenReceived?(token)

        case "error":
            let error = payload["error"] as? String ?? "Unknown error"
            statusLabel.text = "Verification error: \(error)"
            print("Turnstile Error: \(error)")

        case "expired":
            statusLabel.text =
                "Verification token expired. Please try again."

        case "timeout":
            statusLabel.text =
                "Verification timed out. Please try again."

        case "reset":
            statusLabel.text = "Verification has been reset."

        default:
            break
        }
    }
}

// MARK: - WKNavigationDelegate

extension CloudflareTurnstileNonInteractiveViewController: WKNavigationDelegate {

    func webView(
        _ webView: WKWebView,
        didFinish navigation: WKNavigation!
    ) {
        print("Turnstile Non-Interactive HTML loaded.")
    }

    func webView(
        _ webView: WKWebView,
        didFail navigation: WKNavigation!,
        withError error: Error
    ) {
        handleNavigationError(error)
    }

    func webView(
        _ webView: WKWebView,
        didFailProvisionalNavigation navigation: WKNavigation!,
        withError error: Error
    ) {
        handleNavigationError(error)
    }

    private func handleNavigationError(_ error: Error) {
        let nsError = error as NSError

        guard nsError.code != NSURLErrorCancelled else {
            return
        }

        statusLabel.text =
            "Failed to load CAPTCHA: \(nsError.localizedDescription)"

        print("WebView Error Domain: \(nsError.domain)")
        print("WebView Error Code: \(nsError.code)")
    }
}

// MARK: - WKScriptMessageHandler

extension CloudflareTurnstileNonInteractiveViewController: WKScriptMessageHandler {

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        handleMessage(message)
    }
}

// MARK: - Weak Script Message Handler

private final class WeakScriptMessageHandler: NSObject, WKScriptMessageHandler {

    weak var delegate: WKScriptMessageHandler?

    init(delegate: WKScriptMessageHandler) {
        self.delegate = delegate
    }

    func userContentController(
        _ userContentController: WKUserContentController,
        didReceive message: WKScriptMessage
    ) {
        delegate?.userContentController(
            userContentController,
            didReceive: message
        )
    }
}
