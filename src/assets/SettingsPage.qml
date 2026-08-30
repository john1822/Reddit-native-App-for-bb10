import bb.cascades 1.2

Page {
    id: settingsPageRoot
    actionBarAutoHideBehavior: ActionBarAutoHideBehavior.HideOnScroll

    titleBar: TitleBar {
        title: "Settings"
        scrollBehavior: TitleBarScrollBehavior.NonSticky
    }

    onCreationCompleted: {
        updateFilterChips();
        _reddit.filterSettingsChanged.connect(updateFilterChips);
        _reddit.refreshStorageInfo();
    }

    function updateFilterChips() {
        if (typeof keywordChipsRow !== "undefined" && keywordChipsRow) {
            keywordChipsRow.removeAll();
            var kws = _reddit.blacklistedKeywords;
            if (kws) {
                for (var i = 0; i < kws.length; ++i) {
                    var k = kws[i];
                    var chip = keywordChipComponent.createObject();
                    if (chip) {
                        chip.itemName = k;
                        keywordChipsRow.add(chip);
                    }
                }
            }
        }

        if (typeof subBlacklistChipsRow !== "undefined" && subBlacklistChipsRow) {
            subBlacklistChipsRow.removeAll();
            var subs = _reddit.blacklistedSubreddits;
            if (subs) {
                for (var j = 0; j < subs.length; ++j) {
                    var s = subs[j];
                    var sChip = subBlacklistChipComponent.createObject();
                    if (sChip) {
                        sChip.itemName = s;
                        subBlacklistChipsRow.add(sChip);
                    }
                }
            }
        }
    }

    keyListeners: [
        KeyListener {
            onKeyPressed: {
                if (_reddit.isInputFocused) return;
                var k = event.key;
                if (k == 116 || k == 84) { // 't' or 'T' -> Top
                    settingsScrollView.scrollToPosition(ScrollPosition.Beginning, ScrollAnimation.Smooth);
                } else if (k == 98 || k == 66 || k == 32) { // 'b', 'B', Space -> Page Down
                    settingsScrollView.scrollToPosition(ScrollPosition.Next, ScrollAnimation.Smooth);
                } else if (k == 106 || k == 74) { // 'j' or 'J' -> Scroll Down
                    settingsScrollView.scrollToPosition(ScrollPosition.Next, ScrollAnimation.Smooth);
                } else if (k == 107 || k == 75) { // 'k' or 'K' -> Scroll Up
                    settingsScrollView.scrollToPosition(ScrollPosition.Previous, ScrollAnimation.Smooth);
                }
            }
        }
    ]

    actions: [
        ActionItem {
            title: "Reset Defaults"
            imageSource: "asset:///icons/ic_reload.png"
            ActionBar.placement: ActionBarPlacement.OnBar
            onTriggered: {
                _reddit.resetTheme();
                _reddit.refreshStorageInfo();
            }
        }
    ]

    ScrollView {
        id: settingsScrollView
        scrollRole: ScrollRole.Main
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill

        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            background: Color.create(_reddit.backgroundColor)
            topPadding: 16.0
            bottomPadding: 24.0
            leftPadding: 16.0
            rightPadding: 16.0

            // ==========================================
            // 1. THEME & ACCENT CUSTOMIZATION
            // ==========================================
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                background: Color.create(_reddit.surfaceColor)
                topPadding: 14.0
                bottomPadding: 14.0
                leftPadding: 14.0
                rightPadding: 14.0
                bottomMargin: 14.0

                Label {
                    text: "🎨 Appearance & Themes"
                    textStyle.fontWeight: FontWeight.Bold
                    textStyle.fontSize: FontSize.Medium
                    textStyle.color: Color.create(_reddit.accentColor)
                    bottomMargin: 8.0
                }

                // Theme Mode Switcher
                Container {
                    horizontalAlignment: HorizontalAlignment.Fill
                    background: Color.create(_reddit.cardBackgroundColor)
                    topPadding: 8.0
                    bottomPadding: 8.0
                    leftPadding: 8.0
                    rightPadding: 8.0
                    bottomMargin: 10.0

                    Label {
                        text: "Background Mode: " + (_reddit.themeMode === "slate" ? "Deep Slate Gray" : "AMOLED Pure Black")
                        textStyle.fontWeight: FontWeight.Bold
                        textStyle.fontSize: FontSize.Small
                        textStyle.color: Color.White
                        bottomMargin: 6.0
                    }

                    Container {
                        layout: StackLayout {
                            orientation: LayoutOrientation.LeftToRight
                        }
                        horizontalAlignment: HorizontalAlignment.Fill

                        // AMOLED Option
                        Container {
                            layoutProperties: StackLayoutProperties { spaceQuota: 1.0 }
                            background: (_reddit.themeMode !== "slate") ? Color.create(_reddit.accentColor) : Color.create("#080808")
                            topPadding: 6.0
                            bottomPadding: 6.0
                            horizontalAlignment: HorizontalAlignment.Center
                            rightMargin: 4.0

                            Label {
                                text: "🌑 AMOLED Black"
                                textStyle.fontSize: FontSize.XSmall
                                textStyle.fontWeight: FontWeight.Bold
                                textStyle.color: (_reddit.themeMode !== "slate") ? Color.White : Color.create("#888888")
                                horizontalAlignment: HorizontalAlignment.Center
                            }
                            gestureHandlers: [
                                TapHandler {
                                    onTapped: {
                                        _reddit.setThemeMode("amoled");
                                    }
                                }
                            ]
                        }

                        // Slate Gray Option
                        Container {
                            layoutProperties: StackLayoutProperties { spaceQuota: 1.0 }
                            background: (_reddit.themeMode === "slate") ? Color.create(_reddit.accentColor) : Color.create("#080808")
                            topPadding: 6.0
                            bottomPadding: 6.0
                            horizontalAlignment: HorizontalAlignment.Center
                            leftMargin: 4.0

                            Label {
                                text: "🌫️ Slate Gray"
                                textStyle.fontSize: FontSize.XSmall
                                textStyle.fontWeight: FontWeight.Bold
                                textStyle.color: (_reddit.themeMode === "slate") ? Color.White : Color.create("#888888")
                                horizontalAlignment: HorizontalAlignment.Center
                            }
                            gestureHandlers: [
                                TapHandler {
                                    onTapped: {
                                        _reddit.setThemeMode("slate");
                                    }
                                }
                            ]
                        }
                    }
                }

                // Accent Color Palette Selector
                Container {
                    horizontalAlignment: HorizontalAlignment.Fill
                    background: Color.create(_reddit.cardBackgroundColor)
                    topPadding: 8.0
                    bottomPadding: 8.0
                    leftPadding: 8.0
                    rightPadding: 8.0
                    bottomMargin: 10.0

                    Label {
                        text: "Accent Palette:"
                        textStyle.fontWeight: FontWeight.Bold
                        textStyle.fontSize: FontSize.Small
                        textStyle.color: Color.White
                        bottomMargin: 6.0
                    }

                    ScrollView {
                        scrollViewProperties { scrollMode: ScrollMode.Horizontal }
                        horizontalAlignment: HorizontalAlignment.Fill

                        Container {
                            layout: StackLayout { orientation: LayoutOrientation.LeftToRight }

                            // Reddit Orange
                            Container {
                                background: (_reddit.accentColor === "#FF4500") ? Color.create("#FF4500") : Color.create("#301005")
                                leftPadding: 8.0
                                rightPadding: 8.0
                                topPadding: 4.0
                                bottomPadding: 4.0
                                rightMargin: 6.0
                                Label {
                                    text: (_reddit.accentColor === "#FF4500" ? "✓ " : "") + "🔥 Orange"
                                    textStyle.fontSize: FontSize.XSmall
                                    textStyle.fontWeight: FontWeight.Bold
                                    textStyle.color: (_reddit.accentColor === "#FF4500") ? Color.White : Color.create("#FF4500")
                                }
                                gestureHandlers: [ TapHandler { onTapped: { _reddit.setAccentColor("#FF4500"); } } ]
                            }

                            // Electric Blue
                            Container {
                                background: (_reddit.accentColor === "#00A8FF") ? Color.create("#00A8FF") : Color.create("#052030")
                                leftPadding: 8.0
                                rightPadding: 8.0
                                topPadding: 4.0
                                bottomPadding: 4.0
                                rightMargin: 6.0
                                Label {
                                    text: (_reddit.accentColor === "#00A8FF" ? "✓ " : "") + "⚡ Blue"
                                    textStyle.fontSize: FontSize.XSmall
                                    textStyle.fontWeight: FontWeight.Bold
                                    textStyle.color: (_reddit.accentColor === "#00A8FF") ? Color.White : Color.create("#00A8FF")
                                }
                                gestureHandlers: [ TapHandler { onTapped: { _reddit.setAccentColor("#00A8FF"); } } ]
                            }

                            // Emerald Green
                            Container {
                                background: (_reddit.accentColor === "#2ECC71") ? Color.create("#2ECC71") : Color.create("#053015")
                                leftPadding: 8.0
                                rightPadding: 8.0
                                topPadding: 4.0
                                bottomPadding: 4.0
                                rightMargin: 6.0
                                Label {
                                    text: (_reddit.accentColor === "#2ECC71" ? "✓ " : "") + "🌿 Green"
                                    textStyle.fontSize: FontSize.XSmall
                                    textStyle.fontWeight: FontWeight.Bold
                                    textStyle.color: (_reddit.accentColor === "#2ECC71") ? Color.White : Color.create("#2ECC71")
                                }
                                gestureHandlers: [ TapHandler { onTapped: { _reddit.setAccentColor("#2ECC71"); } } ]
                            }

                            // Cyber Purple
                            Container {
                                background: (_reddit.accentColor === "#9B59B6") ? Color.create("#9B59B6") : Color.create("#200830")
                                leftPadding: 8.0
                                rightPadding: 8.0
                                topPadding: 4.0
                                bottomPadding: 4.0
                                rightMargin: 6.0
                                Label {
                                    text: (_reddit.accentColor === "#9B59B6" ? "✓ " : "") + "🔮 Purple"
                                    textStyle.fontSize: FontSize.XSmall
                                    textStyle.fontWeight: FontWeight.Bold
                                    textStyle.color: (_reddit.accentColor === "#9B59B6") ? Color.White : Color.create("#9B59B6")
                                }
                                gestureHandlers: [ TapHandler { onTapped: { _reddit.setAccentColor("#9B59B6"); } } ]
                            }

                            // Crimson Red
                            Container {
                                background: (_reddit.accentColor === "#E74C3C") ? Color.create("#E74C3C") : Color.create("#300808")
                                leftPadding: 8.0
                                rightPadding: 8.0
                                topPadding: 4.0
                                bottomPadding: 4.0
                                rightMargin: 6.0
                                Label {
                                    text: (_reddit.accentColor === "#E74C3C" ? "✓ " : "") + "🍓 Crimson"
                                    textStyle.fontSize: FontSize.XSmall
                                    textStyle.fontWeight: FontWeight.Bold
                                    textStyle.color: (_reddit.accentColor === "#E74C3C") ? Color.White : Color.create("#E74C3C")
                                }
                                gestureHandlers: [ TapHandler { onTapped: { _reddit.setAccentColor("#E74C3C"); } } ]
                            }

                            // Amber Gold
                            Container {
                                background: (_reddit.accentColor === "#F39C12") ? Color.create("#F39C12") : Color.create("#302005")
                                leftPadding: 8.0
                                rightPadding: 8.0
                                topPadding: 4.0
                                bottomPadding: 4.0
                                rightMargin: 6.0
                                Label {
                                    text: (_reddit.accentColor === "#F39C12" ? "✓ " : "") + "⭐ Gold"
                                    textStyle.fontSize: FontSize.XSmall
                                    textStyle.fontWeight: FontWeight.Bold
                                    textStyle.color: (_reddit.accentColor === "#F39C12") ? Color.White : Color.create("#F39C12")
                                }
                                gestureHandlers: [ TapHandler { onTapped: { _reddit.setAccentColor("#F39C12"); } } ]
                            }

                            // Mint Teal
                            Container {
                                background: (_reddit.accentColor === "#00D2D3") ? Color.create("#00D2D3") : Color.create("#052525")
                                leftPadding: 8.0
                                rightPadding: 8.0
                                topPadding: 4.0
                                bottomPadding: 4.0
                                Label {
                                    text: (_reddit.accentColor === "#00D2D3" ? "✓ " : "") + "💎 Teal"
                                    textStyle.fontSize: FontSize.XSmall
                                    textStyle.fontWeight: FontWeight.Bold
                                    textStyle.color: (_reddit.accentColor === "#00D2D3") ? Color.White : Color.create("#00D2D3")
                                }
                                gestureHandlers: [ TapHandler { onTapped: { _reddit.setAccentColor("#00D2D3"); } } ]
                            }
                        }
                    }
                }

                // Reset Theme Button
                Button {
                    text: "↺ Reset Default Theme"
                    horizontalAlignment: HorizontalAlignment.Fill
                    onClicked: {
                        _reddit.resetTheme();
                    }
                }
            }

            // ==========================================
            // 2. FEED & DISPLAY PREFERENCES
            // ==========================================
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                background: Color.create(_reddit.surfaceColor)
                topPadding: 14.0
                bottomPadding: 14.0
                leftPadding: 14.0
                rightPadding: 14.0
                bottomMargin: 14.0

                Label {
                    text: "🎴 Feed & Reading Preferences"
                    textStyle.fontWeight: FontWeight.Bold
                    textStyle.fontSize: FontSize.Medium
                    textStyle.color: Color.create(_reddit.accentColor)
                    bottomMargin: 8.0
                }

                // View Mode Switcher
                Container {
                    horizontalAlignment: HorizontalAlignment.Fill
                    background: Color.create(_reddit.cardBackgroundColor)
                    topPadding: 8.0
                    bottomPadding: 8.0
                    leftPadding: 10.0
                    rightPadding: 10.0
                    bottomMargin: 10.0

                    Label {
                        text: "Feed Layout: " + (_reddit.viewMode === "card" ? "🎴 Rich Card View" : "📋 Compact View")
                        textStyle.fontWeight: FontWeight.Bold
                        textStyle.fontSize: FontSize.Small
                        textStyle.color: Color.White
                        bottomMargin: 4.0
                    }

                    Label {
                        text: "Choose between full multimedia cards or condensed single-line title listings."
                        textStyle.fontSize: FontSize.XXSmall
                        textStyle.color: Color.create("#777777")
                        multiline: true
                        bottomMargin: 6.0
                    }

                    Button {
                        text: "Switch to " + (_reddit.viewMode === "card" ? "Compact View" : "Card View")
                        horizontalAlignment: HorizontalAlignment.Fill
                        onClicked: {
                            _reddit.toggleViewMode();
                        }
                    }
                }

                // Data Saver Mode Setting
                Container {
                    horizontalAlignment: HorizontalAlignment.Fill
                    background: Color.create(_reddit.cardBackgroundColor)
                    topPadding: 8.0
                    bottomPadding: 8.0
                    leftPadding: 10.0
                    rightPadding: 10.0

                    Label {
                        text: "Data Saver Mode: " + (_reddit.dataSaver ? "⚡ ENABLED" : "OFF")
                        textStyle.fontWeight: FontWeight.Bold
                        textStyle.fontSize: FontSize.Small
                        textStyle.color: _reddit.dataSaver ? Color.create("#00FF66") : Color.create("#AAAAAA")
                        bottomMargin: 4.0
                    }

                    Label {
                        text: "When enabled, feed thumbnail downloads are suppressed to save cellular data bandwidth."
                        textStyle.fontSize: FontSize.XXSmall
                        textStyle.color: Color.create("#777777")
                        multiline: true
                        bottomMargin: 6.0
                    }

                    Button {
                        text: _reddit.dataSaver ? "Disable Data Saver" : "Enable Data Saver"
                        horizontalAlignment: HorizontalAlignment.Fill
                        onClicked: {
                            _reddit.toggleDataSaver();
                        }
                    }
                }
            }

            // ==========================================
            // 3. CONTENT MODERATION & FILTERS
            // ==========================================
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                background: Color.create(_reddit.surfaceColor)
                topPadding: 14.0
                bottomPadding: 14.0
                leftPadding: 14.0
                rightPadding: 14.0
                bottomMargin: 14.0

                Label {
                    text: "🛡️ Content Moderation & Filters"
                    textStyle.fontWeight: FontWeight.Bold
                    textStyle.fontSize: FontSize.Medium
                    textStyle.color: Color.create(_reddit.accentColor)
                    bottomMargin: 8.0
                }

                // 1. NSFW Filter Toggle
                Container {
                    horizontalAlignment: HorizontalAlignment.Fill
                    background: Color.create(_reddit.cardBackgroundColor)
                    topPadding: 8.0
                    bottomPadding: 8.0
                    leftPadding: 10.0
                    rightPadding: 10.0
                    bottomMargin: 8.0

                    Label {
                        text: "🔞 Hide NSFW Content: " + (_reddit.filterNSFW ? "ON (Filtered)" : "OFF (Visible)")
                        textStyle.fontWeight: FontWeight.Bold
                        textStyle.fontSize: FontSize.Small
                        textStyle.color: _reddit.filterNSFW ? Color.create("#00FF66") : Color.create("#AAAAAA")
                        bottomMargin: 4.0
                    }

                    Label {
                        text: "When enabled, Not-Safe-For-Work posts are completely hidden from feeds and search results."
                        textStyle.fontSize: FontSize.XXSmall
                        textStyle.color: Color.create("#777777")
                        multiline: true
                        bottomMargin: 6.0
                    }

                    Button {
                        text: _reddit.filterNSFW ? "Allow NSFW Content" : "Hide NSFW Content"
                        horizontalAlignment: HorizontalAlignment.Fill
                        onClicked: {
                            _reddit.setFilterNSFW(!_reddit.filterNSFW);
                        }
                    }
                }

                // 2. Spoiler Blur Toggle
                Container {
                    horizontalAlignment: HorizontalAlignment.Fill
                    background: Color.create(_reddit.cardBackgroundColor)
                    topPadding: 8.0
                    bottomPadding: 8.0
                    leftPadding: 10.0
                    rightPadding: 10.0
                    bottomMargin: 8.0

                    Label {
                        text: "🙈 Blur Spoilers: " + (_reddit.filterSpoilers ? "ON (Blurred)" : "OFF (Revealed)")
                        textStyle.fontWeight: FontWeight.Bold
                        textStyle.fontSize: FontSize.Small
                        textStyle.color: _reddit.filterSpoilers ? Color.create("#00FF66") : Color.create("#AAAAAA")
                        bottomMargin: 4.0
                    }

                    Label {
                        text: "When enabled, spoiler-tagged post text and comments remain hidden until tapped."
                        textStyle.fontSize: FontSize.XXSmall
                        textStyle.color: Color.create("#777777")
                        multiline: true
                        bottomMargin: 6.0
                    }

                    Button {
                        text: _reddit.filterSpoilers ? "Reveal Spoilers by Default" : "Blur Spoilers by Default"
                        horizontalAlignment: HorizontalAlignment.Fill
                        onClicked: {
                            _reddit.setFilterSpoilers(!_reddit.filterSpoilers);
                        }
                    }
                }

                // 3. Keyword Blacklist
                Container {
                    horizontalAlignment: HorizontalAlignment.Fill
                    background: Color.create(_reddit.cardBackgroundColor)
                    topPadding: 8.0
                    bottomPadding: 8.0
                    leftPadding: 10.0
                    rightPadding: 10.0
                    bottomMargin: 8.0

                    Label {
                        text: "🚫 Blacklisted Keywords (" + _reddit.blacklistedKeywords.length + ")"
                        textStyle.fontWeight: FontWeight.Bold
                        textStyle.fontSize: FontSize.Small
                        textStyle.color: Color.White
                        bottomMargin: 4.0
                    }

                    Label {
                        text: "Posts containing these keywords in the title will be suppressed from your feed."
                        textStyle.fontSize: FontSize.XXSmall
                        textStyle.color: Color.create("#777777")
                        multiline: true
                        bottomMargin: 6.0
                    }

                    Container {
                        layout: StackLayout { orientation: LayoutOrientation.LeftToRight }
                        horizontalAlignment: HorizontalAlignment.Fill
                        bottomMargin: 6.0

                        TextField {
                            id: keywordInputField
                            hintText: "Enter keyword to block..."
                            layoutProperties: StackLayoutProperties { spaceQuota: 1.0 }
                            onFocusedChanged: {
                                _reddit.setInputFocused(focused);
                            }
                            input {
                                submitKey: SubmitKey.Done
                                onSubmitted: {
                                    if (keywordInputField.text.trim().length > 0) {
                                        _reddit.addBlacklistedKeyword(keywordInputField.text.trim());
                                        keywordInputField.text = "";
                                    }
                                }
                            }
                        }

                        Button {
                            text: "Block"
                            preferredWidth: 90.0
                            onClicked: {
                                if (keywordInputField.text.trim().length > 0) {
                                    _reddit.addBlacklistedKeyword(keywordInputField.text.trim());
                                    keywordInputField.text = "";
                                }
                            }
                        }
                    }

                    ScrollView {
                        visible: _reddit.blacklistedKeywords.length > 0
                        scrollViewProperties { scrollMode: ScrollMode.Horizontal }
                        horizontalAlignment: HorizontalAlignment.Fill

                        Container {
                            id: keywordChipsRow
                            layout: StackLayout { orientation: LayoutOrientation.LeftToRight }
                        }
                    }
                }

                // 4. Subreddit Blacklist
                Container {
                    horizontalAlignment: HorizontalAlignment.Fill
                    background: Color.create(_reddit.cardBackgroundColor)
                    topPadding: 8.0
                    bottomPadding: 8.0
                    leftPadding: 10.0
                    rightPadding: 10.0

                    Label {
                        text: "⛔ Blacklisted Subreddits (" + _reddit.blacklistedSubreddits.length + ")"
                        textStyle.fontWeight: FontWeight.Bold
                        textStyle.fontSize: FontSize.Small
                        textStyle.color: Color.White
                        bottomMargin: 4.0
                    }

                    Label {
                        text: "Posts from these communities will be filtered out of discovery feeds and search results."
                        textStyle.fontSize: FontSize.XXSmall
                        textStyle.color: Color.create("#777777")
                        multiline: true
                        bottomMargin: 6.0
                    }

                    Container {
                        layout: StackLayout { orientation: LayoutOrientation.LeftToRight }
                        horizontalAlignment: HorizontalAlignment.Fill
                        bottomMargin: 6.0

                        TextField {
                            id: subBlacklistInputField
                            hintText: "e.g. memes..."
                            layoutProperties: StackLayoutProperties { spaceQuota: 1.0 }
                            onFocusedChanged: {
                                _reddit.setInputFocused(focused);
                            }
                            input {
                                submitKey: SubmitKey.Done
                                onSubmitted: {
                                    if (subBlacklistInputField.text.trim().length > 0) {
                                        _reddit.addBlacklistedSubreddit(subBlacklistInputField.text.trim());
                                        subBlacklistInputField.text = "";
                                    }
                                }
                            }
                        }

                        Button {
                            text: "Block"
                            preferredWidth: 90.0
                            onClicked: {
                                if (subBlacklistInputField.text.trim().length > 0) {
                                    _reddit.addBlacklistedSubreddit(subBlacklistInputField.text.trim());
                                    subBlacklistInputField.text = "";
                                }
                            }
                        }
                    }

                    ScrollView {
                        visible: _reddit.blacklistedSubreddits.length > 0
                        scrollViewProperties { scrollMode: ScrollMode.Horizontal }
                        horizontalAlignment: HorizontalAlignment.Fill

                        Container {
                            id: subBlacklistChipsRow
                            layout: StackLayout { orientation: LayoutOrientation.LeftToRight }
                        }
                    }
                }
            }

            // ==========================================
            // 4. STORAGE & CACHE MANAGER
            // ==========================================
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                background: Color.create(_reddit.surfaceColor)
                topPadding: 14.0
                bottomPadding: 14.0
                leftPadding: 14.0
                rightPadding: 14.0
                bottomMargin: 14.0

                Label {
                    text: "💾 Storage & Cache Manager"
                    textStyle.fontWeight: FontWeight.Bold
                    textStyle.fontSize: FontSize.Medium
                    textStyle.color: Color.create(_reddit.accentColor)
                    bottomMargin: 8.0
                }

                // Storage Metrics Grid
                Container {
                    horizontalAlignment: HorizontalAlignment.Fill
                    background: Color.create(_reddit.cardBackgroundColor)
                    topPadding: 10.0
                    bottomPadding: 10.0
                    leftPadding: 10.0
                    rightPadding: 10.0
                    bottomMargin: 10.0

                    Label {
                        text: "🖼️ Image Disk Cache: " + (_reddit.imageCacheSize ? _reddit.imageCacheSize : "0 B")
                        textStyle.fontSize: FontSize.Small
                        textStyle.color: Color.White
                        bottomMargin: 4.0
                    }

                    Label {
                        text: "📌 Offline Saved Posts: " + (_reddit.savedDataSize ? _reddit.savedDataSize : "0 B")
                        textStyle.fontSize: FontSize.Small
                        textStyle.color: Color.White
                        bottomMargin: 4.0
                    }

                    Label {
                        text: "🕒 Browsing History: " + (_reddit.historyDataSize ? _reddit.historyDataSize : "0 B")
                        textStyle.fontSize: FontSize.Small
                        textStyle.color: Color.White
                        bottomMargin: 4.0
                    }

                    Divider {
                        topMargin: 4.0
                        bottomMargin: 6.0
                    }

                    Label {
                        text: "📊 Total App Footprint: " + (_reddit.totalStorageSize ? _reddit.totalStorageSize : "0 B")
                        textStyle.fontWeight: FontWeight.Bold
                        textStyle.fontSize: FontSize.Small
                        textStyle.color: Color.create("#00FF66")
                    }
                }

                // Cleaner Action Buttons
                Container {
                    layout: StackLayout { orientation: LayoutOrientation.TopToBottom }
                    horizontalAlignment: HorizontalAlignment.Fill

                    Button {
                        text: "🧹 Clear Image Cache"
                        horizontalAlignment: HorizontalAlignment.Fill
                        bottomMargin: 6.0
                        onClicked: {
                            _reddit.clearImageCache();
                        }
                    }

                    Button {
                        text: "⚡ Clear All Cache & History"
                        horizontalAlignment: HorizontalAlignment.Fill
                        onClicked: {
                            _reddit.clearAllCache();
                        }
                    }
                }
            }

            // ==========================================
            // 5. KEYBOARD SHORTCUTS REFERENCE GUIDE
            // ==========================================
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                background: Color.create(_reddit.surfaceColor)
                topPadding: 14.0
                bottomPadding: 14.0
                leftPadding: 14.0
                rightPadding: 14.0

                Label {
                    text: "⌨️ Physical Keyboard Shortcuts (Q10/Classic)"
                    textStyle.fontWeight: FontWeight.Bold
                    textStyle.fontSize: FontSize.Medium
                    textStyle.color: Color.create(_reddit.accentColor)
                    bottomMargin: 8.0
                }

                Label {
                    text: "• J / K : Scroll feed or comments down / up\n• Space / B : Page down / bottom\n• T : Jump to top\n• N / P : Jump next / previous root comment\n• S : Save / Bookmark active post\n• R : Refresh feed or comments\n• C : Toggle view mode (Card / Compact)\n• 1-5 : Switch tabs (Feeds, Subreddits, Search, Saved, About)\n• Video: Space/K (Play/Pause), M (Mute), J/L (Seek)"
                    textStyle.fontSize: FontSize.XSmall
                    textStyle.color: Color.create("#AAAAAA")
                    multiline: true
                }
            }
        }
    }

    attachedObjects: [
        ComponentDefinition {
            id: keywordChipComponent
            Container {
                id: kwChipRoot
                property string itemName: ""
                background: Color.create(_reddit.cardBackgroundColor)
                leftPadding: 8.0
                rightPadding: 8.0
                topPadding: 4.0
                bottomPadding: 4.0
                rightMargin: 6.0
                verticalAlignment: VerticalAlignment.Center
                layout: StackLayout { orientation: LayoutOrientation.LeftToRight }

                Label {
                    text: kwChipRoot.itemName
                    textStyle.fontSize: FontSize.XSmall
                    textStyle.color: Color.create("#FF6666")
                    verticalAlignment: VerticalAlignment.Center
                    rightMargin: 6.0
                }
                Label {
                    text: "✕"
                    textStyle.fontSize: FontSize.XXSmall
                    textStyle.fontWeight: FontWeight.Bold
                    textStyle.color: Color.create("#888888")
                    verticalAlignment: VerticalAlignment.Center
                }
                gestureHandlers: [
                    TapHandler {
                        onTapped: {
                            _reddit.removeBlacklistedKeyword(kwChipRoot.itemName);
                        }
                    }
                ]
            }
        },
        ComponentDefinition {
            id: subBlacklistChipComponent
            Container {
                id: subChipRoot
                property string itemName: ""
                background: Color.create(_reddit.cardBackgroundColor)
                leftPadding: 8.0
                rightPadding: 8.0
                topPadding: 4.0
                bottomPadding: 4.0
                rightMargin: 6.0
                verticalAlignment: VerticalAlignment.Center
                layout: StackLayout { orientation: LayoutOrientation.LeftToRight }

                Label {
                    text: "r/" + subChipRoot.itemName
                    textStyle.fontSize: FontSize.XSmall
                    textStyle.color: Color.create("#FF6666")
                    verticalAlignment: VerticalAlignment.Center
                    rightMargin: 6.0
                }
                Label {
                    text: "✕"
                    textStyle.fontSize: FontSize.XXSmall
                    textStyle.fontWeight: FontWeight.Bold
                    textStyle.color: Color.create("#888888")
                    verticalAlignment: VerticalAlignment.Center
                }
                gestureHandlers: [
                    TapHandler {
                        onTapped: {
                            _reddit.removeBlacklistedSubreddit(subChipRoot.itemName);
                        }
                    }
                ]
            }
        }
    ]
}
