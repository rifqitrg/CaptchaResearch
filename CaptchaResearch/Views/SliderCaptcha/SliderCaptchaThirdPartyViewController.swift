//
//  SliderCaptchaThirdPartyViewController.swift
//  CaptchaResearch
//
//  Created by rifqi triginandri on 10/12/26.
//

import UIKit
import TTGPuzzleVerify

final class SliderCaptchaThirdPartyViewController: UIViewController {

    // MARK: - UI Components

    private let captchaContainer: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBackground
        view.layer.cornerRadius = 8
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.separator.withAlphaComponent(0.2).cgColor
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.08
        view.layer.shadowRadius = 8
        view.layer.shadowOffset = CGSize(width: 0, height: 3)
        view.clipsToBounds = false
        return view
    }()

    // MARK: - Header

    private let captchaTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Verify to Continue"
        label.font = .systemFont(ofSize: 16, weight: .semibold)
        label.textColor = .label
        return label
    }()

    private let refreshButton: UIButton = {
        let button = UIButton(type: .system)
        let image = UIImage(systemName: "arrow.clockwise")

        button.setImage(image, for: .normal)
        button.tintColor = .secondaryLabel

        button.setPreferredSymbolConfiguration(
            UIImage.SymbolConfiguration(
                pointSize: 19,
                weight: .regular
            ),
            forImageIn: .normal
        )

        return button
    }()
    
    private let headerView = UIView()

    // MARK: - CAPTCHA

    private let captchaView = TTGPuzzleVerifyView()

    private let captchaImageName = "captcha_background"

    // MARK: - Slider

    // Container slider.
    private let instructionView = UIView()

    // Track slider.
    private let sliderTrackView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray4
        view.layer.cornerRadius = 3
        return view
    }()

    // Button slider.
    private let instructionIconView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(
            red: 0.94,
            green: 0.32,
            blue: 0.23,
            alpha: 1
        )
        view.layer.cornerRadius = 5
        view.isUserInteractionEnabled = true
        return view
    }()

    private let instructionIcon: UIImageView = {
        let imageView = UIImageView(
            image: UIImage(systemName: "arrow.right")
        )
        imageView.tintColor = .white
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    // Label instruksi.
    private let instructionLabel: UILabel = {
        let label = UILabel()
        label.text = "Slide to complete the puzzle"
        label.font = .systemFont(ofSize: 12)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        return label
    }()
    
    // MARK: - Challenge ID

    private let challengeIDLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 10)
        label.textColor = .secondaryLabel
        label.numberOfLines = 1
        label.lineBreakMode = .byTruncatingMiddle
        return label
    }()

    // MARK: - Status

    private let statusLabel: UILabel = {
        let label = UILabel()
        label.text = "Waiting for CAPTCHA verification"
        label.font = .systemFont(ofSize: 13)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    // MARK: - Properties

    private var challengeID = UUID().uuidString
    private var isVerified = false

    private let puzzleTargetPosition = CGPoint(x: 210, y: 20)

    private var hasConfiguredCaptcha = false
    
    private var sliderThumbLeadingConstraint: NSLayoutConstraint!

    private lazy var sliderPanGesture = UIPanGestureRecognizer(
        target: self,
        action: #selector(handleSliderPan(_:))
    )
    
    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        setupView()
        setupLayout()
        updateChallengeID()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        guard !hasConfiguredCaptcha else { return }

        guard captchaView.bounds.width > 0,
              captchaView.bounds.height > 0 else {
            return
        }

        setupCaptcha()
    }
    
    // MARK: - Setup

    private func setupView() {
        title = "Third-Party Slider CAPTCHA"
        view.backgroundColor = .systemGroupedBackground
    }

    // MARK: - CAPTCHA Setup
    
    private func setupCaptcha() {
        guard captchaView.bounds.width > 0,
              captchaView.bounds.height > 0 else {
            return
        }

        guard let image = UIImage(named: captchaImageName) else {
            statusLabel.text = "CAPTCHA background image not found."
            statusLabel.textColor = .systemRed
            print("[CAPTCHA] Image not found: \(captchaImageName)")
            return
        }

        print("[CAPTCHA] Image loaded: \(image.size)")
        print("[CAPTCHA] View bounds: \(captchaView.bounds)")

        captchaView.image = image

        let configuration = TTGPuzzleVerifyConfiguration()
        configuration.puzzlePattern = .classicPattern
        configuration.puzzleSize = CGSize(width: 42, height: 42)
        configuration.allowedAxes = .horizontal
        configuration.verificationTolerance = 7
        configuration.autoSnapWhenWithinTolerance = true

        captchaView.applyConfiguration(configuration)

        let targetX = captchaView.bounds.width - 42 - 30

        captchaView.puzzleBlankPosition = CGPoint(
            x: targetX,
            y: 20
        )

        captchaView.verificationChangeBlock = { [weak self] _, verified in
            guard let self else { return }

            DispatchQueue.main.async {
                if verified {
                    self.handleCaptchaSuccess()
                }
            }
        }

        refreshButton.addTarget(
            self,
            action: #selector(refreshCaptcha),
            for: .touchUpInside
        )

        captchaView.resetVerification()

        hasConfiguredCaptcha = true
    }
    // MARK: - Layout

    private func setupLayout() {
        // MARK: Header

        headerView.addSubview(captchaTitleLabel)
        headerView.addSubview(refreshButton)

        captchaTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        refreshButton.translatesAutoresizingMaskIntoConstraints = false

        // MARK: Slider

        instructionView.addSubview(sliderTrackView)
        instructionView.addSubview(instructionIconView)
        instructionView.addSubview(instructionLabel)

        instructionIconView.addSubview(instructionIcon)

        sliderTrackView.translatesAutoresizingMaskIntoConstraints = false
        instructionIconView.translatesAutoresizingMaskIntoConstraints = false
        instructionIcon.translatesAutoresizingMaskIntoConstraints = false
        instructionLabel.translatesAutoresizingMaskIntoConstraints = false

        instructionIconView.addGestureRecognizer(sliderPanGesture)

        // MARK: CAPTCHA Stack

        let captchaStackView = UIStackView(
            arrangedSubviews: [
                headerView,
                captchaView,
                instructionView,
                challengeIDLabel
            ]
        )

        captchaStackView.axis = .vertical
        captchaStackView.spacing = 12
        captchaStackView.alignment = .fill
        captchaStackView.translatesAutoresizingMaskIntoConstraints = false

        captchaContainer.addSubview(captchaStackView)

        // MARK: Main Stack

        let mainStackView = UIStackView(
            arrangedSubviews: [
                captchaContainer,
                statusLabel
            ]
        )

        mainStackView.axis = .vertical
        mainStackView.spacing = 16
        mainStackView.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(mainStackView)

        sliderThumbLeadingConstraint = instructionIconView.leadingAnchor.constraint(
            equalTo: sliderTrackView.leadingAnchor,
            constant: 0
        )

        NSLayoutConstraint.activate([
            // Main layout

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

            // Header

            headerView.heightAnchor.constraint(
                equalToConstant: 32
            ),

            captchaTitleLabel.leadingAnchor.constraint(
                equalTo: headerView.leadingAnchor,
                constant: 4
            ),

            captchaTitleLabel.centerYAnchor.constraint(
                equalTo: headerView.centerYAnchor
            ),

            refreshButton.trailingAnchor.constraint(
                equalTo: headerView.trailingAnchor,
                constant: -2
            ),

            refreshButton.centerYAnchor.constraint(
                equalTo: headerView.centerYAnchor
            ),

            refreshButton.widthAnchor.constraint(
                equalToConstant: 36
            ),

            refreshButton.heightAnchor.constraint(
                equalToConstant: 36
            ),

            // CAPTCHA content

            captchaStackView.topAnchor.constraint(
                equalTo: captchaContainer.topAnchor,
                constant: 16
            ),

            captchaStackView.leadingAnchor.constraint(
                equalTo: captchaContainer.leadingAnchor,
                constant: 16
            ),

            captchaStackView.trailingAnchor.constraint(
                equalTo: captchaContainer.trailingAnchor,
                constant: -16
            ),

            captchaStackView.bottomAnchor.constraint(
                equalTo: captchaContainer.bottomAnchor,
                constant: -16
            ),

            captchaView.heightAnchor.constraint(
                equalToConstant: 170
            ),

            // Slider track

            sliderTrackView.topAnchor.constraint(
                equalTo: instructionView.topAnchor,
                constant: 18
            ),

            sliderTrackView.leadingAnchor.constraint(
                equalTo: instructionView.leadingAnchor
            ),

            sliderTrackView.trailingAnchor.constraint(
                equalTo: instructionView.trailingAnchor
            ),

            sliderTrackView.heightAnchor.constraint(
                equalToConstant: 6
            ),

            // Orange slider thumb

            sliderThumbLeadingConstraint,

            instructionIconView.centerYAnchor.constraint(
                equalTo: sliderTrackView.centerYAnchor
            ),

            instructionIconView.widthAnchor.constraint(
                equalToConstant: 42
            ),

            instructionIconView.heightAnchor.constraint(
                equalToConstant: 42
            ),

            // Slider arrow

            instructionIcon.leadingAnchor.constraint(
                equalTo: instructionIconView.leadingAnchor,
                constant: 10
            ),

            instructionIcon.trailingAnchor.constraint(
                equalTo: instructionIconView.trailingAnchor,
                constant: -10
            ),

            instructionIcon.topAnchor.constraint(
                equalTo: instructionIconView.topAnchor,
                constant: 10
            ),

            instructionIcon.bottomAnchor.constraint(
                equalTo: instructionIconView.bottomAnchor,
                constant: -10
            ),

            // Instruction label

            instructionLabel.topAnchor.constraint(
                equalTo: sliderTrackView.bottomAnchor,
                constant: 10
            ),

            instructionLabel.leadingAnchor.constraint(
                equalTo: instructionView.leadingAnchor
            ),

            instructionLabel.trailingAnchor.constraint(
                equalTo: instructionView.trailingAnchor
            ),

            instructionView.heightAnchor.constraint(
                equalToConstant: 68
            )
        ])
    }

    // MARK: - Slider Actions

    @objc private func handleSliderPan(_ gesture: UIPanGestureRecognizer) {
        guard !isVerified else { return }

        guard sliderTrackView.bounds.width > instructionIconView.bounds.width else {
            return
        }

        switch gesture.state {
        case .began, .changed:

            let translation = gesture.translation(in: instructionView).x

            let maxOffset = sliderTrackView.bounds.width
                - instructionIconView.bounds.width

            let newOffset = sliderThumbLeadingConstraint.constant + translation

            let clampedOffset = min(
                max(0, newOffset),
                maxOffset
            )

            sliderThumbLeadingConstraint.constant = clampedOffset

            gesture.setTranslation(.zero, in: instructionView)

            instructionView.layoutIfNeeded()

            let percentage = clampedOffset / maxOffset

            captchaView.puzzleXPercentage = percentage

        case .ended, .cancelled, .failed:

            if !captchaView.isVerified {
                captchaView.markVerificationFailed()
            }

        default:
            break
        }
    }

    private func synchronizeSliderWithPuzzle() {
        guard sliderTrackView.bounds.width > instructionIconView.bounds.width else {
            return
        }

        let maxOffset = sliderTrackView.bounds.width
            - instructionIconView.bounds.width

        let percentage = min(
            max(captchaView.puzzleXPercentage, 0),
            1
        )

        sliderThumbLeadingConstraint.constant = percentage * maxOffset

        instructionView.layoutIfNeeded()
    }
    // MARK: - CAPTCHA Actions

    @objc private func refreshCaptcha() {

        guard !isVerified else {
            isVerified = false
            statusLabel.text = "Waiting for CAPTCHA verification"
            statusLabel.textColor = .secondaryLabel
            return refreshPuzzle()
        }

        refreshPuzzle()
    }

    private func refreshPuzzle() {
        challengeID = UUID().uuidString
        updateChallengeID()

        isVerified = false

        let targetX = captchaView.bounds.width - 42 - 30

        captchaView.puzzleBlankPosition = CGPoint(x: targetX, y: 20)

        // Reset puzzle.
        captchaView.unlock()
        captchaView.resetVerification()

        instructionIconView.isUserInteractionEnabled = true
        instructionIconView.alpha = 1
        sliderPanGesture.isEnabled = true

        statusLabel.text = "Waiting for CAPTCHA verification"
        statusLabel.textColor = .secondaryLabel

        instructionLabel.text = "Slide to complete the puzzle"
        synchronizeSliderWithPuzzle()
    }

    private func updateChallengeID() {
        challengeIDLabel.text = "ID: \(challengeID)"
    }

    // MARK: - CAPTCHA Result
    private func handleCaptchaSuccess() {
        guard !isVerified else { return }

        guard captchaView.isVerified else { return }

        isVerified = true

        sliderPanGesture.isEnabled = false
        instructionIconView.alpha = 0.6

        statusLabel.text = "CAPTCHA verification completed successfully."
        statusLabel.textColor = .systemGreen

        instructionLabel.text = "Verification completed successfully"

        showResultDialog(
            title: "Verification Successful",
            message: """
            TTGPuzzleVerify completed successfully.

            Verification Status: VERIFIED
            Challenge ID:
            \(challengeID)

            Note:
            This is a local CAPTCHA verification result.
            No server-issued verification token is available.
            """
        )
    }
    // MARK: - Result Dialog

    private func showResultDialog(title: String, message: String) {

        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Close", style: .default))

        present(alert, animated: true)
    }
}
