//
//  SliderCaptchaHelper.swift
//  CaptchaResearch
//
//  Created by rifqi triginandri on 12/12/26.
//

import Foundation
import UIKit

struct SliderCaptchaChallenge {
    let id: String
    let targetPosition: CGFloat
    let tolerance: CGFloat
}

final class SliderCaptchaHelper {

    // MARK: - Puzzle Configuration

    private let puzzleSize: CGFloat = 56

    // MARK: - Challenge

    func generateChallenge() -> SliderCaptchaChallenge {
        SliderCaptchaChallenge(
            id: UUID().uuidString,
            targetPosition: CGFloat.random(in: 0.58...0.82),
            tolerance: 0.025
        )
    }

    // MARK: - Validation

    func verify(
        position: CGFloat,
        challenge: SliderCaptchaChallenge
    ) -> Bool {
        let normalizedPosition = min(max(position, 0), 1)

        return abs(
            normalizedPosition - challenge.targetPosition
        ) <= challenge.tolerance
    }

    // MARK: - HTML

    func makeHTML(
        challenge: SliderCaptchaChallenge,
        image: UIImage
    ) -> String? {

        guard let imageData = image.jpegData(compressionQuality: 0.85) else {
            return nil
        }

        let imageBase64 = imageData.base64EncodedString()
        let imageURL = "data:image/jpeg;base64,\(imageBase64)"

        let configuration: [String: Any] = [
            "challengeID": challenge.id,
            "targetPosition": challenge.targetPosition,
            "imageURL": imageURL,
            "puzzleSize": puzzleSize
        ]

        guard
            let configurationData = try? JSONSerialization.data(
                withJSONObject: configuration
            ),
            let configurationJSON = String(
                data: configurationData,
                encoding: .utf8
            )
        else {
            return nil
        }

        return """
        <!DOCTYPE html>
        <html lang="en">
        <head>
            <meta name="viewport"
                  content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">

            <style>
                * {
                    box-sizing: border-box;
                    -webkit-tap-highlight-color: transparent;
                }

                body {
                    margin: 0;
                    padding: 0;
                    background: transparent;
                    font-family: -apple-system, BlinkMacSystemFont, sans-serif;
                    color: #222222;
                    user-select: none;
                    -webkit-user-select: none;
                }

                .captcha-wrapper {
                    width: 100%;
                    background: #ffffff;
                    overflow: hidden;
                }

                .captcha-header {
                    display: flex;
                    align-items: center;
                    justify-content: space-between;
                    padding: 4px 0 12px;
                }

                .captcha-title {
                    font-size: 16px;
                    font-weight: 600;
                    color: #222222;
                }

                .refresh-button {
                    width: 36px;
                    height: 32px;
                    padding: 0;
                    border: none;
                    background: transparent;
                    color: #ee4d2d;
                    font-size: 25px;
                    cursor: pointer;
                }

                .captcha-description {
                    font-size: 12px;
                    color: #888888;
                    margin-bottom: 12px;
                }

                .puzzle-area {
                    width: 100%;
                    position: relative;
                    overflow: hidden;
                    border-radius: 4px;
                    background: #eeeeee;
                    aspect-ratio: 320 / 180;
                }

                .background-image {
                    display: block;
                    width: 100%;
                    height: 100%;
                    object-fit: fill;
                }

                .puzzle-hole,
                .puzzle-piece {
                    position: absolute;
                    width: 56px;
                    height: 56px;
                    top: 50%;
                    transform: translateY(-50%);
                }

                .puzzle-hole {
                    z-index: 1;
                    overflow: visible;
                }

                .puzzle-hole svg,
                .puzzle-piece svg {
                    display: block;
                    width: 100%;
                    height: 100%;
                    overflow: visible;
                }

                .puzzle-hole path {
                    fill: rgba(0, 0, 0, 0.48);
                    stroke: rgba(255, 255, 255, 0.95);
                    stroke-width: 2;
                }

                .puzzle-piece {
                    z-index: 2;
                    will-change: left;
                    filter: drop-shadow(0 2px 4px rgba(0, 0, 0, 0.35));
                }

                .puzzle-piece path {
                    fill: transparent;
                    stroke: #ffffff;
                    stroke-width: 2;
                    stroke-linejoin: round;
                }

                .slider-container {
                    margin-top: 16px;
                    padding: 4px 0 8px;
                    width: 100%;
                    overflow: visible;
                }
                .slider-track {
                    position: relative;
                    width: 100%;
                    height: 52px;
                    border-radius: 4px;
                    background: #f5f5f5;
                    border: 1px solid #e5e5e5;
                    overflow: hidden;
                }

                .slider-progress {
                    position: absolute;
                    left: 0;
                    top: 0;
                    height: 100%;
                    width: 0;
                    background: rgba(238, 77, 45, 0.12);
                    pointer-events: none;
                }

                .slider-thumb {
                    position: absolute;
                    left: 0;
                    top: 0;

                    width: 52px;
                    height: 50px;

                    appearance: none;
                    -webkit-appearance: none;
                    box-sizing: border-box;

                    border: none;
                    padding: 0;
                    margin: 0;

                    background: #ee4d2d;
                    border-radius: 4px;

                    display: flex;
                    align-items: center;
                    justify-content: center;

                    color: #ffffff;
                    font-size: 24px;
                    font-weight: 500;
                    line-height: 1;

                    z-index: 3;
                    touch-action: none;
                    cursor: grab;
                    flex-shrink: 0;
                }

                .slider-thumb:active {
                    cursor: grabbing;
                }

                .slider-instruction {
                    position: absolute;
                    inset: 0;
                    display: flex;
                    justify-content: center;
                    align-items: center;
                    font-size: 12px;
                    color: #999999;
                    pointer-events: none;
                }

                .captcha-message {
                    min-height: 18px;
                    margin-top: 8px;
                    font-size: 12px;
                    text-align: center;
                    color: #888888;
                }

                .captcha-message.success {
                    color: #16a34a;
                }

                .captcha-message.error {
                    color: #ee4d2d;
                }

                .puzzle-piece.shake {
                    animation: shake 0.3s ease;
                }

                @keyframes shake {
                    0%, 100% {
                        transform: translateY(-50%) translateX(0);
                    }

                    25% {
                        transform: translateY(-50%) translateX(-4px);
                    }

                    75% {
                        transform: translateY(-50%) translateX(4px);
                    }
                }
            </style>
        </head>

        <body>
            <div class="captcha-wrapper">

                <div class="captcha-header">
                    <div class="captcha-title">Security Verification</div>

                    <button
                        class="refresh-button"
                        id="refreshButton"
                        aria-label="Refresh CAPTCHA">
                        ↻
                    </button>
                </div>

                <div class="captcha-description">
                    Please slide the puzzle piece to complete the verification.
                </div>

                <div class="puzzle-area" id="puzzleArea">

                    <img
                        class="background-image"
                        id="backgroundImage"
                        alt="CAPTCHA image">

                    <div class="puzzle-hole" id="puzzleHole">
                        <svg viewBox="0 0 56 56">
                            <path id="holePath" d="
                                M 0 12
                                H 17
                                C 17 12 17 0 28 0
                                C 39 0 39 12 39 12
                                H 56
                                V 56
                                H 0
                                Z
                            "/>
                        </svg>
                    </div>

                    <div class="puzzle-piece" id="puzzlePiece">
                        <svg viewBox="0 0 56 56">
                            <defs>
                                <clipPath id="pieceClip">
                                    <path d="
                                        M 0 12
                                        H 17
                                        C 17 12 17 0 28 0
                                        C 39 0 39 12 39 12
                                        H 56
                                        V 56
                                        H 0
                                        Z
                                    "/>
                                </clipPath>
                            </defs>

                            <image
                                id="pieceImage"
                                x="0"
                                y="0"
                                width="320"
                                height="180"
                                preserveAspectRatio="none"
                                clip-path="url(#pieceClip)">
                            </image>

                            <path d="
                                M 0 12
                                H 17
                                C 17 12 17 0 28 0
                                C 39 0 39 12 39 12
                                H 56
                                V 56
                                H 0
                                Z
                            "/>
                        </svg>
                    </div>

                </div>

                <div class="slider-container">
                    <div class="slider-track" id="sliderTrack">

                        <div
                            class="slider-progress"
                            id="sliderProgress">
                        </div>

                        <div
                            class="slider-instruction"
                            id="sliderInstruction">
                            Slide to complete the puzzle
                        </div>

                        <button
                            class="slider-thumb"
                            id="sliderThumb">
                            →
                        </button>

                    </div>
                </div>

                <div class="captcha-message" id="captchaMessage">
                    Waiting for verification
                </div>

            </div>

            <script>
                const config = \(configurationJSON);

                const puzzleArea = document.getElementById("puzzleArea");
                const backgroundImage = document.getElementById("backgroundImage");
                const puzzleHole = document.getElementById("puzzleHole");
                const puzzlePiece = document.getElementById("puzzlePiece");
                const pieceImage = document.getElementById("pieceImage");

                const sliderTrack = document.getElementById("sliderTrack");
                const sliderThumb = document.getElementById("sliderThumb");
                const sliderProgress = document.getElementById("sliderProgress");
                const sliderInstruction = document.getElementById("sliderInstruction");

                const captchaMessage = document.getElementById("captchaMessage");
                const refreshButton = document.getElementById("refreshButton");

                const puzzleSize = config.puzzleSize;

                let isDragging = false;
                let isCompleted = false;

                let startX = 0;
                let currentPosition = 0;

                let maxSliderTravel = 0;
                let maxPuzzleTravel = 0;

                backgroundImage.src = config.imageURL;

                function getMaxSliderTravel() {
                    return Math.max(
                        0,
                        sliderTrack.clientWidth - sliderThumb.offsetWidth
                    );
                }

                function getMaxPuzzleTravel() {
                    return Math.max(
                        0,
                        puzzleArea.clientWidth - puzzleSize
                    );
                }

                function updateLayout() {
                    maxSliderTravel = getMaxSliderTravel();
                    maxPuzzleTravel = getMaxPuzzleTravel();

                    const holeX = config.targetPosition * maxPuzzleTravel;
                    const pieceX = currentPosition * maxPuzzleTravel;

                    const areaWidth = puzzleArea.clientWidth;
                    const areaHeight = puzzleArea.clientHeight;
                    const pieceY = (areaHeight - puzzleSize) / 2;

                    puzzleHole.style.left = holeX + "px";
                    puzzlePiece.style.left = pieceX + "px";

                    pieceImage.setAttribute("href", config.imageURL);
                    pieceImage.setAttribute("x", -holeX);
                    pieceImage.setAttribute("y", -pieceY);
                    pieceImage.setAttribute("width", areaWidth);
                    pieceImage.setAttribute("height", areaHeight);

                    updateSlider();
                }

                function updateSlider() {
                    const offset = currentPosition * maxSliderTravel;

                    sliderThumb.style.left = offset + "px";

                    sliderProgress.style.width =
                        (offset + sliderThumb.offsetWidth) + "px";
                }

                function setPosition(position) {
                    currentPosition = Math.max(
                        0,
                        Math.min(1, position)
                    );

                    const sliderOffset =
                        currentPosition * maxSliderTravel;

                    const puzzleOffset =
                        currentPosition * maxPuzzleTravel;

                    sliderThumb.style.left = sliderOffset + "px";

                    sliderProgress.style.width =
                        (sliderOffset + sliderThumb.offsetWidth) + "px";

                    puzzlePiece.style.left = puzzleOffset + "px";
                }

                function resetCaptcha() {
                    isDragging = false;
                    isCompleted = false;
                    currentPosition = 0;

                    captchaMessage.textContent =
                        "Waiting for verification";

                    captchaMessage.className = "captcha-message";

                    sliderInstruction.style.display = "flex";

                    sliderThumb.style.opacity = "1";
                    sliderThumb.style.pointerEvents = "auto";
                    sliderThumb.textContent = "→";

                    puzzlePiece.classList.remove("shake");

                    setPosition(0);
                }

                function sendMessage(payload) {
                    window.webkit.messageHandlers.captcha.postMessage(payload);
                }

                function handlePointerDown(event) {
                    if (isCompleted) return;

                    isDragging = true;
                    startX = event.clientX;

                    sliderThumb.setPointerCapture(event.pointerId);

                    sliderInstruction.style.display = "none";
                }

                function handlePointerMove(event) {
                    if (!isDragging || isCompleted) return;

                    const movement = event.clientX - startX;

                    const currentOffset =
                        currentPosition * maxSliderTravel;

                    const nextOffset = Math.max(
                        0,
                        Math.min(
                            maxSliderTravel,
                            currentOffset + movement
                        )
                    );

                    currentPosition = maxSliderTravel > 0
                        ? nextOffset / maxSliderTravel
                        : 0;

                    startX = event.clientX;

                    setPosition(currentPosition);
                }

                function handlePointerUp() {
                    if (!isDragging || isCompleted) return;

                    isDragging = false;

                    sendMessage({
                        type: "verify",
                        challengeID: config.challengeID,
                        position: currentPosition
                    });
                }

                function showResult(success) {
                    if (success) {
                        isCompleted = true;

                        captchaMessage.textContent =
                            "Verification completed successfully";

                        captchaMessage.className =
                            "captcha-message success";

                        sliderThumb.style.pointerEvents = "none";
                        sliderThumb.style.opacity = "0.65";
                        sliderThumb.textContent = "✓";

                        sliderInstruction.style.display = "none";

                    } else {
                        captchaMessage.textContent =
                            "Verification failed. Please try again.";

                        captchaMessage.className =
                            "captcha-message error";

                        puzzlePiece.classList.remove("shake");

                        void puzzlePiece.offsetWidth;

                        puzzlePiece.classList.add("shake");

                        setTimeout(function() {
                            resetCaptcha();
                        }, 450);
                    }
                }

                sliderThumb.addEventListener(
                    "pointerdown",
                    handlePointerDown
                );

                sliderThumb.addEventListener(
                    "pointermove",
                    handlePointerMove
                );

                sliderThumb.addEventListener(
                    "pointerup",
                    handlePointerUp
                );

                sliderThumb.addEventListener(
                    "pointercancel",
                    handlePointerUp
                );

                refreshButton.addEventListener("click", function() {
                    sendMessage({
                        type: "refresh"
                    });
                });

                window.addEventListener("resize", updateLayout);

                backgroundImage.onload = function() {
                    updateLayout();
                };

                window.setCaptchaResult = showResult;
                window.resetCaptcha = resetCaptcha;

                updateLayout();
            </script>

        </body>
        </html>
        """
    }
}
