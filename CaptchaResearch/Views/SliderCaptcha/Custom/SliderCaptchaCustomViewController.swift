//
//  SliderCaptchaCustomViewController.swift
//  CaptchaResearch
//
//  Created by rifqi triginandri on 12/12/26.
//


import UIKit
import WebKit

final class SliderCaptchaCustomViewController: UIViewController {

    // MARK: - UI Components

    private let captchaContainer: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBackground
        view.layer.cornerRadius = 8
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.separator
            .withAlphaComponent(0.2).cgColor
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.08
        view.layer.shadowRadius = 8
        view.layer.shadowOffset = CGSize(width: 0, height: 3)
        view.clipsToBounds = false
        return view
    }()

    private let statusLabel: UILabel = {
        let label = UILabel()
        label.text = "Waiting for CAPTCHA verification"
        label.font = .systemFont(ofSize: 13)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    private let challengeIDLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 10)
        label.textColor = .secondaryLabel
        label.numberOfLines = 1
        label.lineBreakMode = .byTruncatingMiddle
        return label
    }()

    private let webView: WKWebView = {
        let contentController = WKUserContentController()
        let configuration = WKWebViewConfiguration()
        configuration.userContentController = contentController

        let view = WKWebView(
            frame: .zero,
            configuration: configuration
        )

        view.backgroundColor = .clear
        view.isOpaque = false
        view.scrollView.isScrollEnabled = false
        view.scrollView.bounces = false

        return view
    }()

    // MARK: - Properties

    private let captchaHelper = SliderCaptchaHelper()
    private let captchaImageName = "captcha_background"

    private var challenge: SliderCaptchaChallenge?
    private var isVerified = false
    private var hasLoadedHTML = false

    private let messageHandler = WeakScriptMessageHandler()
    private var webViewHeightConstraint: NSLayoutConstraint!
    
    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        setupView()
        setupWebView()
        setupLayout()
        loadCaptcha()
    }

    deinit {
        webView.configuration.userContentController
            .removeScriptMessageHandler(forName: "captcha")
    }

    // MARK: - Setup

    private func setupView() {
        title = "Custom Slider CAPTCHA"
        view.backgroundColor = .systemGroupedBackground
    }

    private func setupWebView() {
        messageHandler.delegate = self

        webView.configuration.userContentController
            .add(messageHandler, name: "captcha")
    }

    private func setupLayout() {
        let contentStackView = UIStackView(
            arrangedSubviews: [
                captchaContainer,
                challengeIDLabel,
                statusLabel
            ]
        )

        contentStackView.axis = .vertical
        contentStackView.spacing = 14
        contentStackView.alignment = .fill
        contentStackView.translatesAutoresizingMaskIntoConstraints = false

        captchaContainer.addSubview(webView)
        view.addSubview(contentStackView)

        webView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([

            contentStackView.topAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.topAnchor,
                constant: 24
            ),

            contentStackView.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: 20
            ),

            contentStackView.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -20
            ),

            webView.topAnchor.constraint(
                equalTo: captchaContainer.topAnchor,
                constant: 16
            ),

            webView.leadingAnchor.constraint(
                equalTo: captchaContainer.leadingAnchor,
                constant: 16
            ),

            webView.trailingAnchor.constraint(
                equalTo: captchaContainer.trailingAnchor,
                constant: -16
            ),

            webView.bottomAnchor.constraint(
                equalTo: captchaContainer.bottomAnchor,
                constant: -16
            ),

            webView.heightAnchor.constraint(
                equalToConstant: 400
            )
        ])
    }

    // MARK: - CAPTCHA Setup

    private func loadCaptcha() {
        guard let image = UIImage(named: captchaImageName) else {
            statusLabel.text = "CAPTCHA background image not found."
            statusLabel.textColor = .systemRed

            print("[CAPTCHA] Image not found: \(captchaImageName)")
            return
        }

        challenge = captchaHelper.generateChallenge()
        isVerified = false

        guard
            let challenge,
            let html = captchaHelper.makeHTML(
                challenge: challenge,
                image: image
            )
        else {
            statusLabel.text = "Failed to generate CAPTCHA challenge."
            statusLabel.textColor = .systemRed
            return
        }

        challengeIDLabel.text = "ID: \(challenge.id)"

        statusLabel.text = "Waiting for CAPTCHA verification"
        statusLabel.textColor = .secondaryLabel

        hasLoadedHTML = true

        webView.loadHTMLString(
            html,
            baseURL: nil
        )
    }

    // MARK: - CAPTCHA Refresh

    private func refreshCaptcha() {
        isVerified = false
        loadCaptcha()
    }

    // MARK: - JavaScript Communication

    private func processJavaScriptMessage(_ message: WKScriptMessage) {
        guard
            let body = message.body as? [String: Any],
            let type = body["type"] as? String
        else {
            return
        }

        switch type {
        case "verify":
            guard
                let challengeID = body["challengeID"] as? String,
                let position = body["position"] as? NSNumber
            else {
                return
            }

            verifyCaptcha(
                challengeID: challengeID,
                position: CGFloat(truncating: position)
            )

        case "refresh":
            refreshCaptcha()

        default:
            break
        }
    }
    
    // MARK: - CAPTCHA Verification

    private func verifyCaptcha(
        challengeID: String,
        position: CGFloat
    ) {
        guard !isVerified else { return }
        guard let challenge else { return }

        guard challengeID == challenge.id else {
            showJavaScriptResult(success: false)
            return
        }

        let verified = captchaHelper.verify(
            position: position,
            challenge: challenge
        )

        if verified {
            handleCaptchaSuccess()
        } else {
            handleCaptchaFailure()
        }
    }

    // MARK: - CAPTCHA Result

    private func handleCaptchaSuccess() {
        guard !isVerified else { return }

        isVerified = true

        statusLabel.text = "CAPTCHA verification completed successfully."
        statusLabel.textColor = .systemGreen

        showJavaScriptResult(success: true)

        showResultDialog()
    }

    private func handleCaptchaFailure() {
        statusLabel.text = "CAPTCHA verification failed. Please try again."
        statusLabel.textColor = .systemRed

        showJavaScriptResult(success: false)
    }

    private func showJavaScriptResult(success: Bool) {
        let script = "window.setCaptchaResult(\(success ? "true" : "false"));"

        webView.evaluateJavaScript(script) { _, error in
            if let error {
                print("[CAPTCHA] JavaScript result error: \(error)")
            }
        }
    }

    // MARK: - Result Dialog

    private func showResultDialog() {
        guard let challenge else { return }

        let alert = UIAlertController(
            title: "Verification Successful",
            message: """
            Custom Slider CAPTCHA completed successfully.

            Verification Status: VERIFIED

            Challenge ID:
            \(challenge.id)

            Note:
            This is a local CAPTCHA verification result.
            No server-issued verification token is available.
            """,
            preferredStyle: .alert
        )

        alert.addAction(
            UIAlertAction(
                title: "Close",
                style: .default
            )
        )

        present(alert, animated: true)
    }
}

// MARK: - WKScriptMessageHandler

private protocol CaptchaScriptMessageDelegate: AnyObject {
    func didReceiveCaptchaMessage(_ message: WKScriptMessage)
}

private final class WeakScriptMessageHandler: NSObject, WKScriptMessageHandler {

    weak var delegate: CaptchaScriptMessageDelegate?

    func userContentController(
        _ userContentController: WKUserContentController,
        didReceive message: WKScriptMessage
    ) {
        delegate?.didReceiveCaptchaMessage(message)
    }
}

// MARK: - CaptchaScriptMessageDelegate

extension SliderCaptchaCustomViewController: CaptchaScriptMessageDelegate {

    fileprivate func didReceiveCaptchaMessage(_ message: WKScriptMessage) {
        processJavaScriptMessage(message)
    }
}
