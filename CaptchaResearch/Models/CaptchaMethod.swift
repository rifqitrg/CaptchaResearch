//
//  CaptchaMethod.swift
//  CaptchaResearch
//
//  Created by rifqi triginandri on 10/12/26.
//



import Foundation

enum CaptchaMethod: String, CaseIterable {
    case sliderCaptchaThirdParty
    case sliderCaptchaCustom
    case sliderCaptchaRotateCustom
    case cloudflareTurnstileInvisible 
    case cloudflareTurnstileNonInteractive
    
    // MARK: - Title

    var title: String {
        switch self {
        case .sliderCaptchaThirdParty:
            return "Slider CAPTCHA - Third-Party Library"
        case .sliderCaptchaCustom:
            return "Slider CAPTCHA - Custom Implementation"
        case .sliderCaptchaRotateCustom:
            return "Slider CAPTCHA - Rotate Puzzle"
        case .cloudflareTurnstileInvisible:
            return "Cloudflare Turnstile - Invisible"
        case .cloudflareTurnstileNonInteractive:
            return "Cloudflare Turnstile - Non-Interactive"
        }
    }

    // MARK: - Subtitle

    var subtitle: String {
        switch self {
        case .sliderCaptchaThirdParty:
            return "Powered by TTGPuzzleVerify"
        case .sliderCaptchaCustom:
            return "Custom implementation using WKWebView"
        case .sliderCaptchaRotateCustom:
            return "Custom implementation with rotation and vertical movement"
        case .cloudflareTurnstileInvisible:
            return "Powered by Cloudflare Turnstile JavaScript API"
        case .cloudflareTurnstileNonInteractive:
            return "Automatic verification with visible loading spinner"
        }
    }

    // MARK: - Description

    var description: String {
        switch self {
        case .sliderCaptchaThirdParty:
            return """
            Slider CAPTCHA implementation using TTGPuzzleVerify native iOS library.

            Research native UIKit integration, puzzle interaction,
            verification callbacks, customization options,
            and local verification result handling.
            """

        case .sliderCaptchaCustom:
            return """
            Custom Slider CAPTCHA implementation using WKWebView.

            Research the development of a reusable CAPTCHA helper with custom HTML, CSS, and JavaScript, including communication between JavaScript and native Swift.
            """

        case .sliderCaptchaRotateCustom:
            return """
            Custom Rotating Slider CAPTCHA implementation using WKWebView.

            Research horizontal slider interaction, dynamic vertical puzzle movement,
            puzzle rotation, target alignment, and local verification handling.
            """

        case .cloudflareTurnstileInvisible:
            return """
            Cloudflare Turnstile Invisible implementation using WKWebView.

            Research Cloudflare Turnstile JavaScript API integration,
            invisible verification execution, JavaScript-to-Swift communication,
            token retrieval, and verification callback handling.
            """
            
        case .cloudflareTurnstileNonInteractive:
            return """
            Cloudflare Turnstile Non-Interactive implementation using WKWebView.

            Research automatic CAPTCHA verification with a visible loading spinner,
            JavaScript-to-Swift communication, token retrieval,
            and verification callback handling without user interaction.
            """
        }
    }

    // MARK: - Icon

    var iconName: String {
        switch self {
        case .sliderCaptchaThirdParty:
            return "shippingbox"
        case .sliderCaptchaCustom:
            return "slider.horizontal.3"
        case .sliderCaptchaRotateCustom:
            return "rotate.3d"
        case .cloudflareTurnstileInvisible:
            return "checkmark.shield"
        case .cloudflareTurnstileNonInteractive:
            return "checkmark.shield"
        }
    }
}
