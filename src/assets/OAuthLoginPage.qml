import bb.cascades 1.2

Page {
    id: oauthLoginPage

    titleBar: TitleBar {
        title: "Reddit Authorization"
        acceptAction: ActionItem {
            title: "Done"
            onTriggered: {
                if (typeof settingsNavPane !== "undefined" && settingsNavPane) {
                    settingsNavPane.pop();
                }
            }
        }
    }

    Container {
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
        background: Color.create(_reddit.backgroundColor)

        // Mode Segmented Control
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            topPadding: 8.0
            bottomPadding: 6.0
            leftPadding: 12.0
            rightPadding: 12.0
            background: Color.create(_reddit.surfaceColor)

            SegmentedControl {
                id: loginModeSelector
                Option {
                    id: optWebView
                    text: "🌐 In-App Login"
                    selected: true
                }
                Option {
                    id: optCode
                    text: "🔑 Auth Code"
                }
                Option {
                    id: optPassword
                    text: "⚡ Password / Token"
                }
            }
        }

        // ============================================================
        // 1. IN-APP WEBVIEW MODE (Live URL Interception)
        // ============================================================
        Container {
            visible: optWebView.selected
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            layoutProperties: StackLayoutProperties { spaceQuota: 1.0 }

            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                topPadding: 6.0
                bottomPadding: 6.0
                leftPadding: 10.0
                rightPadding: 10.0
                background: Color.create(_reddit.cardBackgroundColor)
                layout: StackLayout { orientation: LayoutOrientation.LeftToRight }

                Label {
                    text: "Sign in and tap 'Allow' to authorize automatically:"
                    textStyle.fontSize: FontSize.XSmall
                    textStyle.color: Color.create("#AAAAAA")
                    verticalAlignment: VerticalAlignment.Center
                    layoutProperties: StackLayoutProperties { spaceQuota: 1.0 }
                }

                Button {
                    text: "🔄 Reload"
                    preferredWidth: 90.0
                    onClicked: {
                        oauthWebView.url = _reddit.getOAuthAuthorizationUrl("");
                    }
                }
            }

            WebView {
                id: oauthWebView
                url: _reddit.getOAuthAuthorizationUrl("")
                horizontalAlignment: HorizontalAlignment.Fill
                verticalAlignment: VerticalAlignment.Fill
                layoutProperties: StackLayoutProperties { spaceQuota: 1.0 }

                onUrlChanged: {
                    var currentUrl = url ? url.toString() : "";
                    if (currentUrl.indexOf("code=") !== -1) {
                        var parts = currentUrl.split("code=");
                        if (parts.length > 1) {
                            var code = parts[1].split("&")[0].split("#")[0];
                            if (code.length > 0) {
                                _reddit.exchangeOAuthCode(code, "", "http://127.0.0.1:8080/callback");
                            }
                        }
                    }
                }
            }
        }

        // ============================================================
        // 2. MANUAL CODE & CLIENT ID MODE
        // ============================================================
        ScrollView {
            visible: optCode.selected
            scrollRole: ScrollRole.Main
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            layoutProperties: StackLayoutProperties { spaceQuota: 1.0 }

            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                topPadding: 14.0
                bottomPadding: 20.0
                leftPadding: 16.0
                rightPadding: 16.0

                Container {
                    horizontalAlignment: HorizontalAlignment.Fill
                    background: Color.create(_reddit.surfaceColor)
                    topPadding: 12.0
                    bottomPadding: 12.0
                    leftPadding: 12.0
                    rightPadding: 12.0
                    bottomMargin: 12.0

                    Label {
                        text: "Step 1: Open Authorization Page"
                        textStyle.fontWeight: FontWeight.Bold
                        textStyle.fontSize: FontSize.Small
                        textStyle.color: Color.White
                        bottomMargin: 4.0
                    }

                    Label {
                        text: "Opens Reddit permission request in your external browser:"
                        textStyle.fontSize: FontSize.XSmall
                        textStyle.color: Color.create("#888888")
                        bottomMargin: 8.0
                    }

                    Button {
                        text: "🌐 Launch Reddit in Browser"
                        horizontalAlignment: HorizontalAlignment.Fill
                        onClicked: {
                            var u = _reddit.getOAuthAuthorizationUrl(customClientIdField.text.trim());
                            _reddit.openBrowser(u);
                        }
                    }
                }

                Container {
                    horizontalAlignment: HorizontalAlignment.Fill
                    background: Color.create(_reddit.surfaceColor)
                    topPadding: 12.0
                    bottomPadding: 12.0
                    leftPadding: 12.0
                    rightPadding: 12.0
                    bottomMargin: 12.0

                    Label {
                        text: "Step 2: Paste Authorization Code or URL"
                        textStyle.fontWeight: FontWeight.Bold
                        textStyle.fontSize: FontSize.Small
                        textStyle.color: Color.White
                        bottomMargin: 6.0
                    }

                    TextField {
                        id: manualCodeField
                        hintText: "Paste code or redirect URL here"
                        horizontalAlignment: HorizontalAlignment.Fill
                        bottomMargin: 8.0
                        onFocusedChanged: {
                            _reddit.setInputFocused(focused);
                        }
                    }

                    Button {
                        text: "✅ Complete Login with Code"
                        horizontalAlignment: HorizontalAlignment.Fill
                        onClicked: {
                            var raw = manualCodeField.text.trim();
                            if (raw.length === 0) return;
                            var code = raw;
                            if (raw.indexOf("code=") !== -1) {
                                var parts = raw.split("code=");
                                if (parts.length > 1) code = parts[1].split("&")[0].split("#")[0];
                            }
                            _reddit.exchangeOAuthCode(code, customClientIdField.text.trim(), "http://127.0.0.1:8080/callback", customSecretField.text.trim());
                        }
                    }
                }

                // Advanced Custom App Keys
                Container {
                    horizontalAlignment: HorizontalAlignment.Fill
                    background: Color.create(_reddit.cardBackgroundColor)
                    topPadding: 10.0
                    bottomPadding: 10.0
                    leftPadding: 10.0
                    rightPadding: 10.0

                    Label {
                        text: "⚙️ Custom App ID & Secret (Optional)"
                        textStyle.fontWeight: FontWeight.Bold
                        textStyle.fontSize: FontSize.Small
                        textStyle.color: Color.create(_reddit.accentColor)
                        bottomMargin: 6.0
                    }

                    TextField {
                        id: customClientIdField
                        text: _reddit.customClientId
                        hintText: "Custom Client ID (Optional)"
                        horizontalAlignment: HorizontalAlignment.Fill
                        bottomMargin: 6.0
                        onFocusedChanged: {
                            _reddit.setInputFocused(focused);
                        }
                        onTextChanging: {
                            _reddit.customClientId = text.trim();
                        }
                    }

                    TextField {
                        id: customSecretField
                        hintText: "Custom Client Secret (Optional)"
                        horizontalAlignment: HorizontalAlignment.Fill
                        onFocusedChanged: {
                            _reddit.setInputFocused(focused);
                        }
                    }
                }
            }
        }

        // ============================================================
        // 3. DIRECT PASSWORD / TOKEN MODE
        // ============================================================
        ScrollView {
            visible: optPassword.selected
            scrollRole: ScrollRole.Main
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            layoutProperties: StackLayoutProperties { spaceQuota: 1.0 }

            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                topPadding: 14.0
                bottomPadding: 20.0
                leftPadding: 16.0
                rightPadding: 16.0

                Container {
                    horizontalAlignment: HorizontalAlignment.Fill
                    background: Color.create(_reddit.surfaceColor)
                    topPadding: 12.0
                    bottomPadding: 12.0
                    leftPadding: 12.0
                    rightPadding: 12.0
                    bottomMargin: 12.0

                    Label {
                        text: "👤 Direct Password Login (Script App)"
                        textStyle.fontWeight: FontWeight.Bold
                        textStyle.fontSize: FontSize.Small
                        textStyle.color: Color.White
                        bottomMargin: 4.0
                    }

                    TextField {
                        id: pwUsernameField
                        hintText: "Reddit Username"
                        horizontalAlignment: HorizontalAlignment.Fill
                        bottomMargin: 6.0
                        onFocusedChanged: {
                            _reddit.setInputFocused(focused);
                        }
                    }

                    TextField {
                        id: pwPasswordField
                        hintText: "Reddit Password"
                        inputMode: TextFieldInputMode.Password
                        horizontalAlignment: HorizontalAlignment.Fill
                        bottomMargin: 10.0
                        onFocusedChanged: {
                            _reddit.setInputFocused(focused);
                        }
                    }

                    Button {
                        text: "🔐 Log In with Credentials"
                        horizontalAlignment: HorizontalAlignment.Fill
                        onClicked: {
                            _reddit.loginWithPassword(pwUsernameField.text.trim(), pwPasswordField.text, customClientIdField.text.trim(), customSecretField.text.trim());
                        }
                    }
                }

                Container {
                    horizontalAlignment: HorizontalAlignment.Fill
                    background: Color.create(_reddit.surfaceColor)
                    topPadding: 12.0
                    bottomPadding: 12.0
                    leftPadding: 12.0
                    rightPadding: 12.0

                    Label {
                        text: "🔑 Direct Access / Refresh Token Paste"
                        textStyle.fontWeight: FontWeight.Bold
                        textStyle.fontSize: FontSize.Small
                        textStyle.color: Color.White
                        bottomMargin: 4.0
                    }

                    TextField {
                        id: directTokenField
                        hintText: "Reddit Bearer Access Token"
                        horizontalAlignment: HorizontalAlignment.Fill
                        bottomMargin: 6.0
                        onFocusedChanged: {
                            _reddit.setInputFocused(focused);
                        }
                    }

                    TextField {
                        id: directTokenUserField
                        hintText: "Username (e.g. johndoe)"
                        horizontalAlignment: HorizontalAlignment.Fill
                        bottomMargin: 10.0
                        onFocusedChanged: {
                            _reddit.setInputFocused(focused);
                        }
                    }

                    Button {
                        text: "⚡ Set Token Directly"
                        horizontalAlignment: HorizontalAlignment.Fill
                        onClicked: {
                            if (directTokenField.text.trim().length > 0) {
                                _reddit.loginWithDirectToken(directTokenField.text.trim(), "", directTokenUserField.text.trim());
                            }
                        }
                    }
                }
            }
        }

        // Live Status Footer
        Container {
            visible: _reddit.statusMessage.length > 0
            horizontalAlignment: HorizontalAlignment.Fill
            background: Color.create(_reddit.surfaceColor)
            topPadding: 8.0
            bottomPadding: 8.0
            leftPadding: 12.0
            rightPadding: 12.0

            Label {
                text: _reddit.statusMessage
                textStyle.fontSize: FontSize.XSmall
                textStyle.color: Color.create("#00FF66")
                horizontalAlignment: HorizontalAlignment.Center
            }
        }
    }

    onCreationCompleted: {
        _reddit.oauthLoginSucceeded.connect(handleLoginSuccess);
    }

    function handleLoginSuccess(username) {
        if (typeof settingsNavPane !== "undefined" && settingsNavPane) {
            settingsNavPane.pop();
        }
    }
}
