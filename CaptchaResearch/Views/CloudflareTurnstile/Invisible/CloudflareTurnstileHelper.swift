//
//  CloudflareTurnstileHelper.swift
//  CaptchaResearch
//
//  Created by rifqi triginandri on 16/12/26.
//

import Foundation

// MARK: - Cloudflare Turnstile Helper

final class CloudflareTurnstileHelper {

    // MARK: - Configuration

    private let siteKey = ""

    let baseURL = URL(
        string: ""
    )!

    // MARK: - HTML

    func makeHTML() -> String {
        """
        <!DOCTYPE html>
        <html lang="en">
        <head>
            <meta charset="UTF-8">

            <meta
                name="viewport"
                content="width=device-width, initial-scale=1.0"
            >

            <title>Cloudflare Turnstile</title>

            <style>
                * {
                    box-sizing: border-box;
                }

                html, body {
                    margin: 0;
                    padding: 0;
                    width: 100%;
                    min-height: 100%;
                    background: transparent;
                    font-family: -apple-system, sans-serif;
                }

                #turnstile-container {
                    width: 100%;
                    min-height: 80px;
                }
            </style>

            <script>
                let turnstileWidgetID = null;
                let isInitialized = false;

                function sendMessage(payload) {
                    if (
                        window.webkit &&
                        window.webkit.messageHandlers &&
                        window.webkit.messageHandlers.turnstile
                    ) {
                        window.webkit.messageHandlers.turnstile.postMessage(
                            payload
                        );
                    }
                }

                function initializeTurnstile() {
                    if (isInitialized) return;

                    if (typeof turnstile === "undefined") {
                        sendMessage({
                            type: "loading"
                        });
                        return;
                    }

                    try {
                        turnstileWidgetID = turnstile.render(
                            "#turnstile-container",
                            {
                                sitekey: "\(siteKey)",

                                size: "invisible",

                                callback: function(token) {
                                    sendMessage({
                                        type: "success",
                                        token: token
                                    });
                                },

                                "error-callback": function(errorCode) {
                                    sendMessage({
                                        type: "error",
                                        error: String(errorCode)
                                    });
                                },

                                "expired-callback": function() {
                                    sendMessage({
                                        type: "expired"
                                    });
                                },

                                "timeout-callback": function() {
                                    sendMessage({
                                        type: "timeout"
                                    });
                                }
                            }
                        );

                        isInitialized = true;

                        sendMessage({
                            type: "initialized"
                        });

                    } catch (error) {
                        sendMessage({
                            type: "error",
                            error: error.message
                        });
                    }
                }

                function resetTurnstile() {
                    if (
                        turnstileWidgetID !== null &&
                        typeof turnstile !== "undefined"
                    ) {
                        turnstile.reset(turnstileWidgetID);

                        sendMessage({
                            type: "reset"
                        });
                    }
                }

                function onTurnstileScriptLoaded() {
                    initializeTurnstile();
                }

                function onTurnstileScriptError() {
                    sendMessage({
                        type: "error",
                        error: "Unable to load Cloudflare Turnstile script."
                    });
                }

                function executeTurnstile() {
                    if (
                        turnstileWidgetID !== null &&
                        typeof turnstile !== "undefined"
                    ) {
                        turnstile.execute(turnstileWidgetID);
                    }
                }
            </script>

            <script
                src="https://challenges.cloudflare.com/turnstile/v0/api.js?render=explicit"
                async
                defer
                onload="onTurnstileScriptLoaded()"
                onerror="onTurnstileScriptError()"
            ></script>
        </head>

        <body>
            <div id="turnstile-container"></div>
        </body>
        </html>
        """
    }
}
