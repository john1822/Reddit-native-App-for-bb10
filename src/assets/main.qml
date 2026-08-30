import bb.cascades 1.2
import WebImageView 1.0

TabbedPane {
    id: rootTabbedPane
    showTabsOnActionBar: true

    onActiveTabChanged: {
        if (activeTab === subredditsTab && _reddit.subredditModel.size() === 0) {
            _reddit.loadSubreddit(_reddit.currentSubreddit);
        } else if (typeof notificationsTab !== "undefined" && activeTab === notificationsTab) {
            _reddit.loadNotifications(_reddit.currentNotificationFilter);
        } else if (typeof chatTab !== "undefined" && activeTab === chatTab) {
            _reddit.startChatPoll();
        } else {
            _reddit.stopChatPoll();
        }
    }

    onCreationCompleted: {
        Application.setCover(activeCover);
        activeTab = feedsTab;
        _reddit.loadHomeFeed();
    }

    // BlackBerry Q10 / Classic / Passport Physical QWERTY Keyboard Shortcuts
    keyListeners: [
        KeyListener {
            onKeyPressed: {
                // If user is currently typing in any text field, ignore shortcut keys so normal typing works!
                if (_reddit.isInputFocused) return;
                if (typeof subInputField !== "undefined" && subInputField && subInputField.focused) return;
                if (typeof searchField !== "undefined" && searchField && searchField.focused) return;
                if (typeof keywordInputField !== "undefined" && keywordInputField && keywordInputField.focused) return;
                if (typeof subBlacklistInputField !== "undefined" && subBlacklistInputField && subBlacklistInputField.focused) return;

                var k = event.key;
                if (k == 114 || k == 82) { // 'r' or 'R' -> Refresh active tab
                    if (rootTabbedPane.activeTab === feedsTab) {
                        _reddit.setFeedSort(_reddit.currentFeedSort);
                    } else if (rootTabbedPane.activeTab === subredditsTab) {
                        _reddit.loadSubreddit(_reddit.currentSubreddit);
                    } else if (rootTabbedPane.activeTab === searchTab) {
                        _reddit.search(_reddit.searchQuery);
                    } else if (rootTabbedPane.activeTab === savedTab) {
                        _reddit.loadSavedPosts();
                    }
                } else if (k == 115 || k == 83) { // 's' or 'S' -> Save Active Post
                    if (_reddit.activePost && _reddit.activePost.id) {
                        _reddit.toggleSavePost(_reddit.activePost);
                    }
                } else if (k == 100 || k == 68) { // 'd' or 'D' -> Toggle Data Saver
                    _reddit.toggleDataSaver();
                } else if (k == 106 || k == 74) { // 'j' or 'J' -> Scroll Down
                    if (rootTabbedPane.activeTab === feedsTab) feedListView.scrollToPosition(ScrollPosition.Next, ScrollAnimation.Smooth);
                    else if (rootTabbedPane.activeTab === subredditsTab) subListView.scrollToPosition(ScrollPosition.Next, ScrollAnimation.Smooth);
                    else if (rootTabbedPane.activeTab === searchTab) searchListView.scrollToPosition(ScrollPosition.Next, ScrollAnimation.Smooth);
                    else if (rootTabbedPane.activeTab === savedTab) savedListView.scrollToPosition(ScrollPosition.Next, ScrollAnimation.Smooth);
                } else if (k == 107 || k == 75) { // 'k' or 'K' -> Scroll Up
                    if (rootTabbedPane.activeTab === feedsTab) feedListView.scrollToPosition(ScrollPosition.Previous, ScrollAnimation.Smooth);
                    else if (rootTabbedPane.activeTab === subredditsTab) subListView.scrollToPosition(ScrollPosition.Previous, ScrollAnimation.Smooth);
                    else if (rootTabbedPane.activeTab === searchTab) searchListView.scrollToPosition(ScrollPosition.Previous, ScrollAnimation.Smooth);
                    else if (rootTabbedPane.activeTab === savedTab) savedListView.scrollToPosition(ScrollPosition.Previous, ScrollAnimation.Smooth);
                } else if (k == 116 || k == 84) { // 't' or 'T' -> Top of List
                    if (rootTabbedPane.activeTab === feedsTab) feedListView.scrollToPosition(ScrollPosition.Beginning, ScrollAnimation.Smooth);
                    else if (rootTabbedPane.activeTab === subredditsTab) subListView.scrollToPosition(ScrollPosition.Beginning, ScrollAnimation.Smooth);
                    else if (rootTabbedPane.activeTab === searchTab) searchListView.scrollToPosition(ScrollPosition.Beginning, ScrollAnimation.Smooth);
                    else if (rootTabbedPane.activeTab === savedTab) savedListView.scrollToPosition(ScrollPosition.Beginning, ScrollAnimation.Smooth);
                } else if (k == 98 || k == 66 || k == 32) { // 'b', 'B', or Space -> Page Down
                    if (rootTabbedPane.activeTab === feedsTab) feedListView.scrollToPosition(ScrollPosition.Next, ScrollAnimation.Smooth);
                    else if (rootTabbedPane.activeTab === subredditsTab) subListView.scrollToPosition(ScrollPosition.Next, ScrollAnimation.Smooth);
                    else if (rootTabbedPane.activeTab === searchTab) searchListView.scrollToPosition(ScrollPosition.Next, ScrollAnimation.Smooth);
                    else if (rootTabbedPane.activeTab === savedTab) savedListView.scrollToPosition(ScrollPosition.Next, ScrollAnimation.Smooth);
                } else if (k == 109 || k == 77 || k == 108 || k == 76) { // 'm', 'M', 'l', 'L' -> Load More
                    if (rootTabbedPane.activeTab === feedsTab) _reddit.loadMoreFeed();
                    else if (rootTabbedPane.activeTab === subredditsTab) _reddit.loadMoreSubreddit();
                    else if (rootTabbedPane.activeTab === searchTab) _reddit.loadMoreSearch();
                } else if (k == 49 || k == 104 || k == 72) { // '1' or 'h' or 'H' -> Feeds (Home) Tab (1st)
                    rootTabbedPane.activeTab = feedsTab;
                } else if (k == 50 || k == 101 || k == 69) { // '2' or 'e' or 'E' -> Subreddits (Explore) Tab (2nd)
                    rootTabbedPane.activeTab = subredditsTab;
                } else if (k == 51 || k == 110 || k == 78) { // '3' or 'n' or 'N' -> Notifications Tab (3rd)
                    rootTabbedPane.activeTab = notificationsTab;
                } else if (k == 52 || k == 99 || k == 67) { // '4' or 'c' or 'C' -> Chat Tab (4th)
                    rootTabbedPane.activeTab = chatTab;
                } else if (k == 53 || k == 102 || k == 70 || k == 47) { // '5' or 'f' or 'F' or '/' -> Search Tab (5th)
                    rootTabbedPane.activeTab = searchTab;
                } else if (k == 54 || k == 118 || k == 86) { // '6' or 'v' or 'V' -> Saved Tab (6th)
                    rootTabbedPane.activeTab = savedTab;
                } else if (k == 55 || k == 111 || k == 79) { // '7' or 'o' or 'O' -> Settings Tab (7th)
                    rootTabbedPane.activeTab = settingsTab;
                } else if (k == 56 || k == 97 || k == 65) { // '8' or 'a' or 'A' -> About Tab (8th)
                    rootTabbedPane.activeTab = aboutTab;
                }
            }
        }
    ]

    // ==========================================
    // TAB 2: FEEDS (HOME & POPULAR WITH SORTING)
    // ==========================================
    Tab {
        id: feedsTab
        title: "Feeds"
        imageSource: "asset:///icons/ic_feed.png"

        NavigationPane {
            id: feedNavPane

            onPopTransitionEnded: {
                page.destroy();
            }

            Page {
                id: feedsPage
                actionBarAutoHideBehavior: ActionBarAutoHideBehavior.HideOnScroll

                titleBar: TitleBar {
                    id: feedsTitleBar
                    title: "Reddit - " + (_reddit.currentFeedSort ? _reddit.currentFeedSort : "Hot")
                    scrollBehavior: TitleBarScrollBehavior.NonSticky
                }

                actions: [
                    ActionItem {
                        title: "Refresh"
                        imageSource: "asset:///icons/ic_reload.png"
                        ActionBar.placement: ActionBarPlacement.OnBar
                        onTriggered: {
                            _reddit.setFeedSort(_reddit.currentFeedSort);
                        }
                    },
                    ActionItem {
                        title: _reddit.viewMode === "card" ? "Compact View" : "Card View"
                        imageSource: "asset:///icons/ic_feed.png"
                        ActionBar.placement: ActionBarPlacement.InOverflow
                        onTriggered: {
                            _reddit.toggleViewMode();
                        }
                    },
                    ActionItem {
                        title: "Popular"
                        imageSource: "asset:///icons/ic_popular.png"
                        ActionBar.placement: ActionBarPlacement.InOverflow
                        onTriggered: {
                            _reddit.loadPopularFeed();
                        }
                    },
                    ActionItem {
                        title: "Top (All Time)"
                        imageSource: "asset:///icons/ic_feed.png"
                        ActionBar.placement: ActionBarPlacement.InOverflow
                        onTriggered: {
                            _reddit.setFeedSort("top", "all");
                        }
                    },
                    ActionItem {
                        title: _reddit.isLoadingMore ? "Loading..." : "Load More ↓"
                        imageSource: "asset:///icons/ic_feed.png"
                        ActionBar.placement: ActionBarPlacement.InOverflow
                        enabled: !_reddit.isLoadingMore
                        onTriggered: {
                            _reddit.loadMoreFeed();
                        }
                    }
                ]

                Container {
                    layout: DockLayout {}
                    horizontalAlignment: HorizontalAlignment.Fill
                    verticalAlignment: VerticalAlignment.Fill
                    background: Color.create(_reddit.backgroundColor)

                    ListView {
                        id: feedListView
                        scrollRole: ScrollRole.Main
                        property string themeAccent: _reddit.accentColor
                        property string themeBackground: _reddit.backgroundColor
                        property string themeSurface: _reddit.surfaceColor
                        property string themeCardBackground: _reddit.cardBackgroundColor
                        property string currentViewMode: _reddit.viewMode
                        property bool isDataSaver: _reddit.dataSaver
                        property bool isLoading: _reddit.isLoading
                        property bool isLoadingMore: _reddit.isLoadingMore
                        property bool hasMore: _reddit.hasMoreFeed
                        function loadMore() {
                            _reddit.loadMoreFeed();
                        }
                        function openSubreddit(subName) {
                            if (!subName || subName.length === 0) return;
                            var clean = subName.trim();
                            if (clean.indexOf("r/") === 0) clean = clean.substring(2);
                            _reddit.loadSubreddit(clean);
                            rootTabbedPane.activeTab = subredditsTab;
                        }
                        function openUserProfile(username) {
                            if (!username || username.length === 0) return;
                            var clean = username.trim();
                            if (clean.indexOf("u/") === 0) clean = clean.substring(2);
                            _reddit.loadUserProfile(clean);
                            var userPage = userProfileComponent.createObject();
                            if (userPage) {
                                feedNavPane.push(userPage);
                            }
                        }
                        dataModel: _reddit.feedModel
                        horizontalAlignment: HorizontalAlignment.Fill
                        verticalAlignment: VerticalAlignment.Fill

                        onTriggered: {
                            var item = dataModel.data(indexPath);
                            _reddit.setActivePostFromMap(item);
                            var page = postDetailComponent.createObject();
                            feedNavPane.push(page);
                        }

                        leadingVisual: Container {
                            horizontalAlignment: HorizontalAlignment.Fill
                            background: Color.create(_reddit.backgroundColor)

                            // Loading Bar / Status Indicator
                            Container {
                                visible: _reddit.isLoading && !_reddit.isLoadingMore
                                horizontalAlignment: HorizontalAlignment.Fill
                                topPadding: 8.0
                                bottomPadding: 8.0
                                leftPadding: 16.0
                                rightPadding: 16.0
                                background: Color.create(_reddit.surfaceColor)

                                layout: StackLayout {
                                    orientation: LayoutOrientation.LeftToRight
                                }

                                ActivityIndicator {
                                    running: _reddit.isLoading
                                    verticalAlignment: VerticalAlignment.Center
                                    preferredWidth: 28.0
                                    preferredHeight: 28.0
                                }

                                Label {
                                    text: _reddit.statusMessage ? _reddit.statusMessage : "Loading..."
                                    textStyle.fontSize: FontSize.Small
                                    textStyle.color: Color.create("#CCCCCC")
                                    verticalAlignment: VerticalAlignment.Center
                                    leftMargin: 12.0
                                }
                            }

                            // Feed Sort Bar (Hot, New, Top, Rising)
                            ScrollView {
                                scrollViewProperties {
                                    scrollMode: ScrollMode.Horizontal
                                }
                                horizontalAlignment: HorizontalAlignment.Fill

                                Container {
                                    layout: StackLayout {
                                        orientation: LayoutOrientation.LeftToRight
                                    }
                                    topPadding: 6.0
                                    bottomPadding: 6.0
                                    leftPadding: 8.0
                                    rightPadding: 8.0
                                    background: Color.create(_reddit.surfaceColor)

                                    // Hot
                                    Container {
                                        background: (_reddit.currentFeedSort === "hot") ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 10.0
                                        rightPadding: 10.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 4.0
                                        verticalAlignment: VerticalAlignment.Center
                                        Label {
                                            text: "🔥 Hot"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.fontWeight: FontWeight.Bold
                                            textStyle.color: (_reddit.currentFeedSort === "hot") ? Color.White : Color.create("#D7DADC")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { _reddit.setFeedSort("hot"); } } ]
                                    }

                                    // New
                                    Container {
                                        background: (_reddit.currentFeedSort === "new") ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 10.0
                                        rightPadding: 10.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 4.0
                                        verticalAlignment: VerticalAlignment.Center
                                        Label {
                                            text: "✨ New"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.fontWeight: FontWeight.Bold
                                            textStyle.color: (_reddit.currentFeedSort === "new") ? Color.White : Color.create("#D7DADC")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { _reddit.setFeedSort("new"); } } ]
                                    }

                                    // Top
                                    Container {
                                        background: (_reddit.currentFeedSort === "top") ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 10.0
                                        rightPadding: 10.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 4.0
                                        verticalAlignment: VerticalAlignment.Center
                                        Label {
                                            text: "🏆 Top"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.fontWeight: FontWeight.Bold
                                            textStyle.color: (_reddit.currentFeedSort === "top") ? Color.White : Color.create("#D7DADC")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { _reddit.setFeedSort("top", "day"); } } ]
                                    }

                                    // Rising
                                    Container {
                                        background: (_reddit.currentFeedSort === "rising") ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 10.0
                                        rightPadding: 10.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 4.0
                                        verticalAlignment: VerticalAlignment.Center
                                        Label {
                                            text: "📈 Rising"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.fontWeight: FontWeight.Bold
                                            textStyle.color: (_reddit.currentFeedSort === "rising") ? Color.White : Color.create("#D7DADC")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { _reddit.setFeedSort("rising"); } } ]
                                    }

                                    // Popular
                                    Container {
                                        background: Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 10.0
                                        rightPadding: 10.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        verticalAlignment: VerticalAlignment.Center
                                        Label {
                                            text: "⭐ Popular"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: Color.create("#D7DADC")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { _reddit.loadPopularFeed(); } } ]
                                    }
                                }
                            }
                        }

                        listItemComponents: [
                            ListItemComponent {
                                type: ""
                                Container {
                                    id: itemRoot
                                    horizontalAlignment: HorizontalAlignment.Fill
                                    background: Color.create(itemRoot.ListItem.view.themeBackground)
                                    topPadding: 10.0
                                    bottomPadding: 10.0
                                    leftPadding: 14.0
                                    rightPadding: 14.0

                                    // Automatic Infinite Scrolling Trigger
                                    property bool _autoLoad: (function() {
                                        if (ListItemData && typeof ListItemData.id !== "undefined") {
                                            if (itemRoot.ListItem && itemRoot.ListItem.indexPath && itemRoot.ListItem.view) {
                                                var view = itemRoot.ListItem.view;
                                                var idx = itemRoot.ListItem.indexPath[0];
                                                var model = view.dataModel;
                                                if (model && typeof model.size === "function") {
                                                    var total = model.size();
                                                    if (total > 0 && idx >= (total - 6)) {
                                                        if (!view.isLoading && !view.isLoadingMore && view.hasMore) {
                                                            view.loadMore();
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                        return false;
                                    })()

                                    // Subreddit & Author & Timestamp Line
                                    Container {
                                        layout: StackLayout {
                                            orientation: LayoutOrientation.LeftToRight
                                        }
                                        horizontalAlignment: HorizontalAlignment.Fill
                                        bottomPadding: 4.0

                                        Label {
                                            text: ListItemData.subreddit ? ListItemData.subreddit : ""
                                            textStyle.fontWeight: FontWeight.Bold
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: Color.create(itemRoot.ListItem.view.themeAccent)
                                            gestureHandlers: [
                                                TapHandler {
                                                    onTapped: {
                                                        itemRoot.ListItem.view.openSubreddit(ListItemData.subreddit);
                                                    }
                                                }
                                            ]
                                        }
                                        Label {
                                            text: " • u/" + (ListItemData.author ? ListItemData.author : "")
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: Color.create("#888888")
                                            gestureHandlers: [
                                                TapHandler {
                                                    onTapped: {
                                                        itemRoot.ListItem.view.openUserProfile(ListItemData.author);
                                                    }
                                                }
                                            ]
                                        }
                                        Label {
                                            text: " • " + (ListItemData.createdAgo ? ListItemData.createdAgo : "")
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: Color.create("#666666")
                                        }
                                    }

                                    // Badges Row (Gallery, Video, Stickied, NSFW, Flair, Domain)
                                    Container {
                                        layout: StackLayout {
                                            orientation: LayoutOrientation.LeftToRight
                                        }
                                        horizontalAlignment: HorizontalAlignment.Fill
                                        bottomPadding: 4.0

                                        // Gallery Badge
                                        Container {
                                            visible: (ListItemData.isGallery === true)
                                            background: Color.create("#7B1FA2")
                                            leftPadding: 6.0
                                            rightPadding: 6.0
                                            topPadding: 2.0
                                            bottomPadding: 2.0
                                            rightMargin: 6.0
                                            Label {
                                                text: "🖼️ " + (ListItemData.galleryCount ? ListItemData.galleryCount : "") + " PHOTOS"
                                                textStyle.fontSize: FontSize.XSmall
                                                textStyle.fontWeight: FontWeight.Bold
                                                textStyle.color: Color.White
                                            }
                                        }

                                        // Video Badge
                                        Container {
                                            visible: (ListItemData.isVideoPost === true)
                                            background: Color.create(itemRoot.ListItem.view.themeAccent)
                                            leftPadding: 6.0
                                            rightPadding: 6.0
                                            topPadding: 2.0
                                            bottomPadding: 2.0
                                            rightMargin: 6.0
                                            Label {
                                                text: "VIDEO"
                                                textStyle.fontSize: FontSize.XSmall
                                                textStyle.fontWeight: FontWeight.Bold
                                                textStyle.color: Color.White
                                            }
                                        }

                                        Container {
                                            visible: (ListItemData.isStickied === true)
                                            background: Color.create("#008844")
                                            leftPadding: 6.0
                                            rightPadding: 6.0
                                            topPadding: 2.0
                                            bottomPadding: 2.0
                                            rightMargin: 6.0
                                            Label {
                                                text: "📌 PINNED"
                                                textStyle.fontSize: FontSize.XSmall
                                                textStyle.fontWeight: FontWeight.Bold
                                                textStyle.color: Color.White
                                            }
                                        }

                                        Container {
                                            visible: (ListItemData.isNSFW === true)
                                            background: Color.create("#CC2222")
                                            leftPadding: 6.0
                                            rightPadding: 6.0
                                            topPadding: 2.0
                                            bottomPadding: 2.0
                                            rightMargin: 6.0
                                            Label {
                                                text: "🔞 NSFW"
                                                textStyle.fontSize: FontSize.XSmall
                                                textStyle.fontWeight: FontWeight.Bold
                                                textStyle.color: Color.White
                                            }
                                        }

                                        Container {
                                            visible: (ListItemData.hasFlair === true)
                                            background: Color.create("#222224")
                                            leftPadding: 6.0
                                            rightPadding: 6.0
                                            topPadding: 2.0
                                            bottomPadding: 2.0
                                            rightMargin: 6.0
                                            Label {
                                                text: ListItemData.flair ? ListItemData.flair : ""
                                                textStyle.fontSize: FontSize.XSmall
                                                textStyle.fontWeight: FontWeight.Bold
                                                textStyle.color: Color.create("#00CCFF")
                                            }
                                        }

                                        Container {
                                            visible: (ListItemData.hasDomain === true)
                                            background: Color.create("#18181A")
                                            leftPadding: 6.0
                                            rightPadding: 6.0
                                            topPadding: 2.0
                                            bottomPadding: 2.0
                                            Label {
                                                text: "🌐 " + (ListItemData.domain ? ListItemData.domain : "")
                                                textStyle.fontSize: FontSize.XSmall
                                                textStyle.color: Color.create("#818384")
                                            }
                                        }
                                    }

                                    // Compact View Container
                                    Container {
                                        visible: (itemRoot.ListItem.view.currentViewMode === "compact")
                                        layout: StackLayout {
                                            orientation: LayoutOrientation.LeftToRight
                                        }
                                        horizontalAlignment: HorizontalAlignment.Fill

                                        Label {
                                            text: ListItemData.title ? ListItemData.title : ""
                                            textStyle.fontSize: FontSize.Medium
                                            textStyle.fontWeight: FontWeight.Bold
                                            textStyle.color: Color.White
                                            multiline: true
                                            layoutProperties: StackLayoutProperties {
                                                spaceQuota: 1.0
                                            }
                                            bottomMargin: 6.0
                                        }

                                        Container {
                                            visible: (ListItemData.hasThumbnail === true && !itemRoot.ListItem.view.isDataSaver)
                                            layout: DockLayout {}
                                            preferredWidth: 96.0
                                            preferredHeight: 96.0
                                            minWidth: 96.0
                                            minHeight: 96.0
                                            leftMargin: 10.0
                                            verticalAlignment: VerticalAlignment.Center

                                            WebImageView {
                                                url: (ListItemData.thumbnail && ListItemData.thumbnail.length > 0 && ListItemData.thumbnail !== "default") ? ListItemData.thumbnail : (ListItemData.previewImage ? ListItemData.previewImage : "")
                                                preferredWidth: 96.0
                                                preferredHeight: 96.0
                                                minWidth: 96.0
                                                minHeight: 96.0
                                                scalingMethod: ScalingMethod.AspectFill
                                            }

                                            // Compact Video Play Icon
                                            ImageView {
                                                visible: (ListItemData.isVideoPost === true)
                                                imageSource: "asset:///icons/ic_play.png"
                                                preferredWidth: 38.0
                                                preferredHeight: 38.0
                                                horizontalAlignment: HorizontalAlignment.Center
                                                verticalAlignment: VerticalAlignment.Center
                                            }
                                        }
                                    }

                                    // Card View Container
                                    Container {
                                        visible: (itemRoot.ListItem.view.currentViewMode !== "compact")
                                        layout: StackLayout {
                                            orientation: LayoutOrientation.TopToBottom
                                        }
                                        horizontalAlignment: HorizontalAlignment.Fill

                                        Label {
                                            text: ListItemData.title ? ListItemData.title : ""
                                            textStyle.fontSize: FontSize.Medium
                                            textStyle.fontWeight: FontWeight.Bold
                                            textStyle.color: Color.White
                                            multiline: true
                                            horizontalAlignment: HorizontalAlignment.Fill
                                            bottomMargin: 6.0
                                        }

                                        Container {
                                            visible: ((ListItemData.hasPreviewImage === true || ListItemData.hasThumbnail === true) && !itemRoot.ListItem.view.isDataSaver)
                                            layout: DockLayout {}
                                            horizontalAlignment: HorizontalAlignment.Center
                                            topMargin: 4.0
                                            bottomMargin: 8.0

                                            WebImageView {
                                                url: ListItemData.previewImage ? ListItemData.previewImage : (ListItemData.thumbnail ? ListItemData.thumbnail : "")
                                                preferredHeight: 320.0
                                                scalingMethod: ScalingMethod.AspectFit
                                                horizontalAlignment: HorizontalAlignment.Center
                                            }

                                            // Card Video Play Overlay Badge
                                            ImageView {
                                                visible: (ListItemData.isVideoPost === true)
                                                imageSource: "asset:///icons/ic_play.png"
                                                preferredWidth: 64.0
                                                preferredHeight: 64.0
                                                horizontalAlignment: HorizontalAlignment.Center
                                                verticalAlignment: VerticalAlignment.Center
                                            }
                                        }
                                    }

                                    // Score and Comments Stats
                                    Container {
                                        layout: StackLayout {
                                            orientation: LayoutOrientation.LeftToRight
                                        }
                                        horizontalAlignment: HorizontalAlignment.Fill
                                        topMargin: 2.0
                                        bottomMargin: 4.0

                                        Container {
                                            background: Color.create(itemRoot.ListItem.view.themeCardBackground)
                                            leftPadding: 8.0
                                            rightPadding: 8.0
                                            topPadding: 3.0
                                            bottomPadding: 3.0
                                            rightMargin: 8.0

                                            Label {
                                                text: "▲ " + (ListItemData.scoreString ? ListItemData.scoreString : "0")
                                                textStyle.fontSize: FontSize.XSmall
                                                textStyle.fontWeight: FontWeight.Bold
                                                textStyle.color: Color.create(itemRoot.ListItem.view.themeAccent)
                                            }
                                        }

                                        Container {
                                            background: Color.create(itemRoot.ListItem.view.themeCardBackground)
                                            leftPadding: 8.0
                                            rightPadding: 8.0
                                            topPadding: 3.0
                                            bottomPadding: 3.0

                                            Label {
                                                text: "💬 " + (ListItemData.commentCountString ? ListItemData.commentCountString : "0")
                                                textStyle.fontSize: FontSize.XSmall
                                                textStyle.color: Color.create("#888888")
                                            }
                                        }
                                    }

                                    Divider {
                                        topMargin: 8.0
                                        bottomMargin: 2.0
                                    }

                                    // Bottom Loading Indicator when auto-loading next batch
                                    Container {
                                        visible: (itemRoot.ListItem && itemRoot.ListItem.indexPath && itemRoot.ListItem.view && itemRoot.ListItem.view.isLoadingMore && itemRoot.ListItem.view.dataModel && typeof itemRoot.ListItem.view.dataModel.size === "function" && itemRoot.ListItem.indexPath[0] === (itemRoot.ListItem.view.dataModel.size() - 1))
                                        horizontalAlignment: HorizontalAlignment.Center
                                        topPadding: 16.0
                                        bottomPadding: 16.0

                                        layout: StackLayout {
                                            orientation: LayoutOrientation.LeftToRight
                                        }

                                        ActivityIndicator {
                                            running: (itemRoot.ListItem && itemRoot.ListItem.view && itemRoot.ListItem.view.isLoadingMore)
                                            preferredWidth: 32.0
                                            preferredHeight: 32.0
                                            verticalAlignment: VerticalAlignment.Center
                                        }

                                        Label {
                                            text: "Loading more posts..."
                                            textStyle.fontSize: FontSize.Small
                                            textStyle.color: Color.create("#888888")
                                            verticalAlignment: VerticalAlignment.Center
                                            leftMargin: 12.0
                                        }
                                    }
                                }
                            }
                        ]
                    }
                }
            }
        }
    }

    // ==========================================
    // TAB 2: SUBREDDITS EXPLORER & COMMUNITY INFO
    // ==========================================
    Tab {
        id: subredditsTab
        title: "Subreddits"
        imageSource: "asset:///icons/ic_subreddits.png"

        NavigationPane {
            id: subNavPane

            onPopTransitionEnded: {
                page.destroy();
            }

            Page {
                id: subredditsPage
                actionBarAutoHideBehavior: ActionBarAutoHideBehavior.HideOnScroll

                onCreationCompleted: {
                    updateRecentSubChips();
                    _reddit.recentSubredditsChanged.connect(updateRecentSubChips);
                }

                function updateRecentSubChips() {
                    if (typeof dynamicChipsRow !== "undefined" && dynamicChipsRow) {
                        dynamicChipsRow.removeAll();
                        var recents = _reddit.recentSubreddits;
                        if (!recents) return;
                        for (var i = 0; i < recents.length && i < 10; ++i) {
                            var s = recents[i];
                            var chip = recentSubChipComponent.createObject();
                            if (chip) {
                                chip.subName = s;
                                dynamicChipsRow.add(chip);
                            }
                        }
                    }
                }

                titleBar: TitleBar {
                    id: subTitleBar
                    title: "r/" + (_reddit.currentSubreddit ? _reddit.currentSubreddit : "gadgets")
                    scrollBehavior: TitleBarScrollBehavior.NonSticky
                }

                actions: [
                    ActionItem {
                        title: _reddit.isLoadingMore ? "Loading..." : "Load More ↓"
                        imageSource: "asset:///icons/ic_feed.png"
                        ActionBar.placement: ActionBarPlacement.OnBar
                        enabled: !_reddit.isLoadingMore
                        onTriggered: {
                            _reddit.loadMoreSubreddit();
                        }
                    },
                    ActionItem {
                        title: "Community Info"
                        imageSource: "asset:///icons/ic_info.png"
                        ActionBar.placement: ActionBarPlacement.OnBar
                        onTriggered: {
                            var infoPage = communityInfoComponent.createObject();
                            subNavPane.push(infoPage);
                        }
                    },
                    ActionItem {
                        title: "Refresh"
                        imageSource: "asset:///icons/ic_reload.png"
                        ActionBar.placement: ActionBarPlacement.OnBar
                        onTriggered: {
                            _reddit.setSubredditSort(_reddit.currentSubSort);
                        }
                    },
                    ActionItem {
                        title: _reddit.viewMode === "card" ? "Compact View" : "Card View"
                        imageSource: "asset:///icons/ic_feed.png"
                        ActionBar.placement: ActionBarPlacement.InOverflow
                        onTriggered: {
                            _reddit.toggleViewMode();
                        }
                    }
                ]

                Container {
                    layout: DockLayout {}
                    horizontalAlignment: HorizontalAlignment.Fill
                    verticalAlignment: VerticalAlignment.Fill
                    background: Color.create(_reddit.backgroundColor)

                    // Subreddit Posts List
                    ListView {
                        id: subListView
                        scrollRole: ScrollRole.Main
                        property string themeAccent: _reddit.accentColor
                        property string themeBackground: _reddit.backgroundColor
                        property string themeSurface: _reddit.surfaceColor
                        property string themeCardBackground: _reddit.cardBackgroundColor
                        property string currentViewMode: _reddit.viewMode
                        property bool isDataSaver: _reddit.dataSaver
                        property bool isLoading: _reddit.isLoading
                        property bool isLoadingMore: _reddit.isLoadingMore
                        property bool hasMore: _reddit.hasMoreSubreddit
                        function loadMore() {
                            _reddit.loadMoreSubreddit();
                        }
                        function openSubreddit(subName) {
                            if (!subName || subName.length === 0) return;
                            var clean = subName.trim();
                            if (clean.indexOf("r/") === 0) clean = clean.substring(2);
                            _reddit.loadSubreddit(clean);
                        }
                        function openUserProfile(username) {
                            if (!username || username.length === 0) return;
                            var clean = username.trim();
                            if (clean.indexOf("u/") === 0) clean = clean.substring(2);
                            _reddit.loadUserProfile(clean);
                            var userPage = userProfileComponent.createObject();
                            if (userPage) {
                                subNavPane.push(userPage);
                            }
                        }
                        dataModel: _reddit.subredditModel
                        horizontalAlignment: HorizontalAlignment.Fill
                        verticalAlignment: VerticalAlignment.Fill

                        onTriggered: {
                            var item = dataModel.data(indexPath);
                            _reddit.setActivePostFromMap(item);
                            var page = postDetailComponent.createObject();
                            subNavPane.push(page);
                        }

                        // Top Header (Scrolls naturally offscreen when scrolling down)
                        leadingVisual: Container {
                            horizontalAlignment: HorizontalAlignment.Fill
                            background: Color.create(_reddit.backgroundColor)

                            // 1. Sleek Subreddit Community Banner
                            Container {
                                horizontalAlignment: HorizontalAlignment.Fill
                                background: Color.create(_reddit.surfaceColor)
                                topPadding: 6.0
                                bottomPadding: 6.0
                                leftPadding: 12.0
                                rightPadding: 12.0

                                layout: StackLayout {
                                    orientation: LayoutOrientation.LeftToRight
                                }

                                // Reddit Emblem
                                Container {
                                    preferredWidth: 32.0
                                    preferredHeight: 32.0
                                    background: Color.create(_reddit.accentColor)
                                    verticalAlignment: VerticalAlignment.Center
                                    rightMargin: 10.0
                                    layout: DockLayout {}

                                    Label {
                                        text: "r/"
                                        textStyle.fontSize: FontSize.Small
                                        textStyle.fontWeight: FontWeight.Bold
                                        textStyle.color: Color.White
                                        horizontalAlignment: HorizontalAlignment.Center
                                        verticalAlignment: VerticalAlignment.Center
                                    }
                                }

                                // Subreddit Title and Formatted Member Stats
                                Container {
                                    layout: StackLayout {
                                        orientation: LayoutOrientation.TopToBottom
                                    }
                                    verticalAlignment: VerticalAlignment.Center
                                    layoutProperties: StackLayoutProperties {
                                        spaceQuota: 1.0
                                    }

                                    Label {
                                        text: "r/" + (_reddit.currentSubreddit ? _reddit.currentSubreddit : "gadgets")
                                        textStyle.fontSize: FontSize.Medium
                                        textStyle.fontWeight: FontWeight.Bold
                                        textStyle.color: Color.White
                                    }

                                    Label {
                                        text: {
                                            var num = _reddit.currentSubredditAbout.subscribers;
                                            var subStr = "";
                                            if (num) {
                                                var n = parseInt(num);
                                                if (n >= 1000000) subStr = (n / 1000000).toFixed(1) + "M members";
                                                else if (n >= 1000) subStr = (n / 1000).toFixed(1) + "k members";
                                                else subStr = n + " members";
                                            } else {
                                                subStr = "Community";
                                            }
                                            if (_reddit.currentSubredditAbout.accounts_active) {
                                                var act = parseInt(_reddit.currentSubredditAbout.accounts_active);
                                                var actStr = (act >= 1000) ? ((act/1000).toFixed(1) + "k") : act;
                                                subStr += " • 🟢 " + actStr + " online";
                                            }
                                            return subStr;
                                        }
                                        textStyle.fontSize: FontSize.XXSmall
                                        textStyle.color: Color.create("#818384")
                                    }
                                }

                                // Compact Community Info Chip
                                Container {
                                    background: Color.create(_reddit.cardBackgroundColor)
                                    verticalAlignment: VerticalAlignment.Center
                                    leftPadding: 10.0
                                    rightPadding: 10.0
                                    topPadding: 5.0
                                    bottomPadding: 5.0

                                    Label {
                                        text: "ℹ️ Info"
                                        textStyle.fontSize: FontSize.XSmall
                                        textStyle.color: Color.create("#D7DADC")
                                    }

                                    gestureHandlers: [
                                        TapHandler {
                                            onTapped: {
                                                var infoPage = communityInfoComponent.createObject();
                                                subNavPane.push(infoPage);
                                            }
                                        }
                                    ]
                                }
                            }

                            // 2. Modern Slim Search / Jump Pill
                            Container {
                                horizontalAlignment: HorizontalAlignment.Fill
                                background: Color.create(_reddit.surfaceColor)
                                topPadding: 4.0
                                bottomPadding: 4.0
                                leftPadding: 10.0
                                rightPadding: 10.0

                                Container {
                                    layout: StackLayout {
                                        orientation: LayoutOrientation.LeftToRight
                                    }
                                    horizontalAlignment: HorizontalAlignment.Fill
                                    background: Color.create(_reddit.cardBackgroundColor)
                                    topPadding: 2.0
                                    bottomPadding: 2.0
                                    leftPadding: 8.0
                                    rightPadding: 4.0

                                    Label {
                                        text: "🔍"
                                        textStyle.fontSize: FontSize.XSmall
                                        textStyle.color: Color.create("#818384")
                                        verticalAlignment: VerticalAlignment.Center
                                        rightMargin: 4.0
                                    }

                                    TextField {
                                        id: subInputField
                                        hintText: "Type subreddit name (e.g. news)..."
                                        text: _reddit.currentSubreddit ? _reddit.currentSubreddit : "gadgets"
                                        layoutProperties: StackLayoutProperties {
                                            spaceQuota: 1.0
                                        }
                                        onFocusedChanged: {
                                            _reddit.setInputFocused(focused);
                                        }
                                        input {
                                            submitKey: SubmitKey.Go
                                            onSubmitted: {
                                                if (subInputField.text.trim().length > 0) {
                                                    _reddit.loadSubreddit(subInputField.text.trim());
                                                }
                                            }
                                        }
                                        verticalAlignment: VerticalAlignment.Center
                                    }

                                    Container {
                                        background: Color.create(_reddit.accentColor)
                                        verticalAlignment: VerticalAlignment.Center
                                        leftPadding: 10.0
                                        rightPadding: 10.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0

                                        Label {
                                            text: "Go"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.fontWeight: FontWeight.Bold
                                            textStyle.color: Color.White
                                        }

                                        gestureHandlers: [
                                            TapHandler {
                                                onTapped: {
                                                    if (subInputField.text.trim().length > 0) {
                                                        _reddit.loadSubreddit(subInputField.text.trim());
                                                    }
                                                }
                                            }
                                        ]
                                    }
                                }
                            }

                            // 3. Compact Horizontal Strip: Sort Chips + Quick Subreddit Micro-Pills
                            ScrollView {
                                scrollViewProperties {
                                    scrollMode: ScrollMode.Horizontal
                                }
                                horizontalAlignment: HorizontalAlignment.Fill

                                Container {
                                    layout: StackLayout {
                                        orientation: LayoutOrientation.LeftToRight
                                    }
                                    topPadding: 4.0
                                    bottomPadding: 4.0
                                    leftPadding: 8.0
                                    rightPadding: 8.0
                                    background: Color.create(_reddit.surfaceColor)

                                    // Hot Sort Chip
                                    Container {
                                        background: (_reddit.currentSubSort === "hot") ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 4.0
                                        verticalAlignment: VerticalAlignment.Center

                                        Label {
                                            text: "🔥 Hot"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.fontWeight: FontWeight.Bold
                                            textStyle.color: (_reddit.currentSubSort === "hot") ? Color.White : Color.create("#D7DADC")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { _reddit.setSubredditSort("hot"); } } ]
                                    }

                                    // New Sort Chip
                                    Container {
                                        background: (_reddit.currentSubSort === "new") ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 4.0
                                        verticalAlignment: VerticalAlignment.Center

                                        Label {
                                            text: "✨ New"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.fontWeight: FontWeight.Bold
                                            textStyle.color: (_reddit.currentSubSort === "new") ? Color.White : Color.create("#D7DADC")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { _reddit.setSubredditSort("new"); } } ]
                                    }

                                    // Top Sort Chip
                                    Container {
                                        background: (_reddit.currentSubSort === "top") ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 4.0
                                        verticalAlignment: VerticalAlignment.Center

                                        Label {
                                            text: "🏆 Top"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.fontWeight: FontWeight.Bold
                                            textStyle.color: (_reddit.currentSubSort === "top") ? Color.White : Color.create("#D7DADC")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { _reddit.setSubredditSort("top", "day"); } } ]
                                    }

                                    // Rising Sort Chip
                                    Container {
                                        background: (_reddit.currentSubSort === "rising") ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 8.0
                                        verticalAlignment: VerticalAlignment.Center

                                        Label {
                                            text: "📈 Rising"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.fontWeight: FontWeight.Bold
                                            textStyle.color: (_reddit.currentSubSort === "rising") ? Color.White : Color.create("#D7DADC")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { _reddit.setSubredditSort("rising"); } } ]
                                    }

                                    // Subtle Divider
                                    Container {
                                        preferredWidth: 1.0
                                        preferredHeight: 18.0
                                        background: Color.create("#333336")
                                        verticalAlignment: VerticalAlignment.Center
                                        rightMargin: 8.0
                                    }

                                    // Popular Quick Subreddit Micro-Pills
                                    Container {
                                        background: (_reddit.currentSubreddit === "all") ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 4.0
                                        verticalAlignment: VerticalAlignment.Center
                                        Label {
                                            text: "r/all"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: (_reddit.currentSubreddit === "all") ? Color.White : Color.create("#A0A0A0")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { subInputField.text = "all"; _reddit.loadSubreddit("all"); } } ]
                                    }
                                    Container {
                                        background: (_reddit.currentSubreddit === "popular") ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 4.0
                                        verticalAlignment: VerticalAlignment.Center
                                        Label {
                                            text: "r/popular"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: (_reddit.currentSubreddit === "popular") ? Color.White : Color.create("#A0A0A0")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { subInputField.text = "popular"; _reddit.loadSubreddit("popular"); } } ]
                                    }
                                    Container {
                                        background: (_reddit.currentSubreddit === "technology") ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 4.0
                                        verticalAlignment: VerticalAlignment.Center
                                        Label {
                                            text: "r/technology"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: (_reddit.currentSubreddit === "technology") ? Color.White : Color.create("#A0A0A0")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { subInputField.text = "technology"; _reddit.loadSubreddit("technology"); } } ]
                                    }
                                    Container {
                                        background: (_reddit.currentSubreddit === "science") ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 4.0
                                        verticalAlignment: VerticalAlignment.Center
                                        Label {
                                            text: "r/science"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: (_reddit.currentSubreddit === "science") ? Color.White : Color.create("#A0A0A0")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { subInputField.text = "science"; _reddit.loadSubreddit("science"); } } ]
                                    }
                                    Container {
                                        background: (_reddit.currentSubreddit === "news") ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 4.0
                                        verticalAlignment: VerticalAlignment.Center
                                        Label {
                                            text: "r/news"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: (_reddit.currentSubreddit === "news") ? Color.White : Color.create("#A0A0A0")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { subInputField.text = "news"; _reddit.loadSubreddit("news"); } } ]
                                    }
                                    Container {
                                        background: (_reddit.currentSubreddit === "worldnews") ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 4.0
                                        verticalAlignment: VerticalAlignment.Center
                                        Label {
                                            text: "r/worldnews"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: (_reddit.currentSubreddit === "worldnews") ? Color.White : Color.create("#A0A0A0")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { subInputField.text = "worldnews"; _reddit.loadSubreddit("worldnews"); } } ]
                                    }
                                    Container {
                                        background: (_reddit.currentSubreddit === "programming") ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 4.0
                                        verticalAlignment: VerticalAlignment.Center
                                        Label {
                                            text: "r/programming"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: (_reddit.currentSubreddit === "programming") ? Color.White : Color.create("#A0A0A0")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { subInputField.text = "programming"; _reddit.loadSubreddit("programming"); } } ]
                                    }
                                    Container {
                                        background: (_reddit.currentSubreddit === "blackberry") ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 4.0
                                        verticalAlignment: VerticalAlignment.Center
                                        Label {
                                            text: "r/blackberry"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: (_reddit.currentSubreddit === "blackberry") ? Color.White : Color.create("#A0A0A0")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { subInputField.text = "blackberry"; _reddit.loadSubreddit("blackberry"); } } ]
                                    }
                                    Container {
                                        background: (_reddit.currentSubreddit === "gadgets") ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 4.0
                                        verticalAlignment: VerticalAlignment.Center
                                        Label {
                                            text: "r/gadgets"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: (_reddit.currentSubreddit === "gadgets") ? Color.White : Color.create("#A0A0A0")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { subInputField.text = "gadgets"; _reddit.loadSubreddit("gadgets"); } } ]
                                    }
                                    Container {
                                        background: (_reddit.currentSubreddit === "gaming") ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 4.0
                                        verticalAlignment: VerticalAlignment.Center
                                        Label {
                                            text: "r/gaming"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: (_reddit.currentSubreddit === "gaming") ? Color.White : Color.create("#A0A0A0")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { subInputField.text = "gaming"; _reddit.loadSubreddit("gaming"); } } ]
                                    }
                                    Container {
                                        background: (_reddit.currentSubreddit === "books") ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 4.0
                                        verticalAlignment: VerticalAlignment.Center
                                        Label {
                                            text: "r/books"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: (_reddit.currentSubreddit === "books") ? Color.White : Color.create("#A0A0A0")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { subInputField.text = "books"; _reddit.loadSubreddit("books"); } } ]
                                    }
                                    Container {
                                        background: (_reddit.currentSubreddit === "movies") ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        verticalAlignment: VerticalAlignment.Center
                                        Label {
                                            text: "r/movies"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: (_reddit.currentSubreddit === "movies") ? Color.White : Color.create("#A0A0A0")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { subInputField.text = "movies"; _reddit.loadSubreddit("movies"); } } ]
                                    }
                                }
                            }

                            // 4. Recently Visited Subreddits Strip (Dynamic)
                            ScrollView {
                                visible: (_reddit.recentSubreddits.length > 0)
                                scrollViewProperties {
                                    scrollMode: ScrollMode.Horizontal
                                }
                                horizontalAlignment: HorizontalAlignment.Fill
                                topMargin: 2.0

                                Container {
                                    id: recentSubChipsContainer
                                    layout: StackLayout {
                                        orientation: LayoutOrientation.LeftToRight
                                    }
                                    topPadding: 3.0
                                    bottomPadding: 3.0
                                    leftPadding: 8.0
                                    rightPadding: 8.0
                                    background: Color.create(_reddit.surfaceColor)

                                    Label {
                                        text: "🕒 Recent:"
                                        textStyle.fontSize: FontSize.XXSmall
                                        textStyle.fontWeight: FontWeight.Bold
                                        textStyle.color: Color.create("#777777")
                                        verticalAlignment: VerticalAlignment.Center
                                        rightMargin: 4.0
                                    }

                                    // Clear Button
                                    Container {
                                        background: Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 6.0
                                        rightPadding: 6.0
                                        topPadding: 2.0
                                        bottomPadding: 2.0
                                        rightMargin: 6.0
                                        verticalAlignment: VerticalAlignment.Center
                                        Label {
                                            text: "✕ Clear"
                                            textStyle.fontSize: FontSize.XXSmall
                                            textStyle.color: Color.create("#888888")
                                        }
                                        gestureHandlers: [
                                            TapHandler {
                                                onTapped: {
                                                    _reddit.clearRecentSubreddits();
                                                }
                                            }
                                        ]
                                    }

                                    // Dynamic Recent Subreddit Chips
                                    Container {
                                        id: dynamicChipsRow
                                        layout: StackLayout {
                                            orientation: LayoutOrientation.LeftToRight
                                        }
                                        verticalAlignment: VerticalAlignment.Center
                                    }
                                }
                            }

                            // Subreddit Loading Bar Indicator
                            Container {
                                visible: _reddit.isLoading && !_reddit.isLoadingMore
                                horizontalAlignment: HorizontalAlignment.Fill
                                topPadding: 8.0
                                bottomPadding: 8.0
                                leftPadding: 16.0
                                rightPadding: 16.0
                                background: Color.create(_reddit.surfaceColor)

                                layout: StackLayout {
                                    orientation: LayoutOrientation.LeftToRight
                                }

                                ActivityIndicator {
                                    running: _reddit.isLoading
                                    verticalAlignment: VerticalAlignment.Center
                                    preferredWidth: 28.0
                                    preferredHeight: 28.0
                                }

                                Label {
                                    text: _reddit.statusMessage ? _reddit.statusMessage : ("Loading r/" + (_reddit.currentSubreddit ? _reddit.currentSubreddit : "") + "...")
                                    textStyle.fontSize: FontSize.Small
                                    textStyle.color: Color.create("#CCCCCC")
                                    verticalAlignment: VerticalAlignment.Center
                                    leftMargin: 12.0
                                }
                            }

                            // Empty State Container
                            Container {
                                visible: (_reddit.subredditModel.size() === 0 && !_reddit.isLoading)
                                horizontalAlignment: HorizontalAlignment.Center
                                verticalAlignment: VerticalAlignment.Center
                                topPadding: 40.0
                                bottomPadding: 40.0
                                leftPadding: 20.0
                                rightPadding: 20.0

                                Label {
                                    text: "No Posts Found"
                                    textStyle.fontSize: FontSize.Large
                                    textStyle.fontWeight: FontWeight.Bold
                                    textStyle.color: Color.create("#818384")
                                    horizontalAlignment: HorizontalAlignment.Center
                                    bottomMargin: 8.0
                                }

                                Label {
                                    text: "No posts found in r/" + (_reddit.currentSubreddit ? _reddit.currentSubreddit : "subreddit") + ". Try another community or sorting option."
                                    textStyle.fontSize: FontSize.Small
                                    textStyle.color: Color.create("#555555")
                                    multiline: true
                                    horizontalAlignment: HorizontalAlignment.Center
                                }
                            }
                        }

                        listItemComponents: [
                            ListItemComponent {
                                type: ""
                                Container {
                                    id: itemRoot
                                    horizontalAlignment: HorizontalAlignment.Fill
                                    background: Color.create(itemRoot.ListItem.view.themeBackground)
                                    topPadding: 10.0
                                    bottomPadding: 10.0
                                    leftPadding: 14.0
                                    rightPadding: 14.0

                                    // Automatic Infinite Scrolling Trigger
                                    property bool _autoLoad: (function() {
                                        if (ListItemData && typeof ListItemData.id !== "undefined") {
                                            if (itemRoot.ListItem && itemRoot.ListItem.indexPath && itemRoot.ListItem.view) {
                                                var view = itemRoot.ListItem.view;
                                                var idx = itemRoot.ListItem.indexPath[0];
                                                var model = view.dataModel;
                                                if (model && typeof model.size === "function") {
                                                    var total = model.size();
                                                    if (total > 0 && idx >= (total - 6)) {
                                                        if (!view.isLoading && !view.isLoadingMore && view.hasMore) {
                                                            view.loadMore();
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                        return false;
                                    })()

                                    // Subreddit & Author Metadata Line
                                    Container {
                                        layout: StackLayout {
                                            orientation: LayoutOrientation.LeftToRight
                                        }
                                        horizontalAlignment: HorizontalAlignment.Fill
                                        bottomPadding: 4.0

                                        Label {
                                            text: "u/" + (ListItemData.author ? ListItemData.author : "")
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.fontWeight: FontWeight.Bold
                                            textStyle.color: Color.create(itemRoot.ListItem.view.themeAccent)
                                            gestureHandlers: [
                                                TapHandler {
                                                    onTapped: {
                                                        itemRoot.ListItem.view.openUserProfile(ListItemData.author);
                                                    }
                                                }
                                            ]
                                        }
                                        Label {
                                            text: " • " + (ListItemData.createdAgo ? ListItemData.createdAgo : "")
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: Color.create("#717172")
                                        }
                                    }

                                    // Badges Row (Gallery, Video, Stickied, NSFW, Flair, Domain)
                                    Container {
                                        layout: StackLayout {
                                            orientation: LayoutOrientation.LeftToRight
                                        }
                                        horizontalAlignment: HorizontalAlignment.Fill
                                        bottomPadding: 4.0

                                        // Gallery Badge
                                        Container {
                                            visible: (ListItemData.isGallery === true)
                                            background: Color.create("#7B1FA2")
                                            leftPadding: 6.0
                                            rightPadding: 6.0
                                            topPadding: 2.0
                                            bottomPadding: 2.0
                                            rightMargin: 6.0
                                            Label {
                                                text: "🖼️ " + (ListItemData.galleryCount ? ListItemData.galleryCount : "") + " PHOTOS"
                                                textStyle.fontSize: FontSize.XSmall
                                                textStyle.fontWeight: FontWeight.Bold
                                                textStyle.color: Color.White
                                            }
                                        }

                                        // Video Badge
                                        Container {
                                            visible: (ListItemData.isVideoPost === true)
                                            background: Color.create(itemRoot.ListItem.view.themeAccent)
                                            leftPadding: 6.0
                                            rightPadding: 6.0
                                            topPadding: 2.0
                                            bottomPadding: 2.0
                                            rightMargin: 6.0
                                            Label {
                                                text: "VIDEO"
                                                textStyle.fontSize: FontSize.XSmall
                                                textStyle.fontWeight: FontWeight.Bold
                                                textStyle.color: Color.White
                                            }
                                        }

                                        Container {
                                            visible: (ListItemData.isStickied === true)
                                            background: Color.create("#008844")
                                            leftPadding: 6.0
                                            rightPadding: 6.0
                                            topPadding: 2.0
                                            bottomPadding: 2.0
                                            rightMargin: 6.0
                                            Label {
                                                text: "📌 PINNED"
                                                textStyle.fontSize: FontSize.XSmall
                                                textStyle.fontWeight: FontWeight.Bold
                                                textStyle.color: Color.White
                                            }
                                        }

                                        Container {
                                            visible: (ListItemData.isNSFW === true)
                                            background: Color.create("#CC2222")
                                            leftPadding: 6.0
                                            rightPadding: 6.0
                                            topPadding: 2.0
                                            bottomPadding: 2.0
                                            rightMargin: 6.0
                                            Label {
                                                text: "🔞 NSFW"
                                                textStyle.fontSize: FontSize.XSmall
                                                textStyle.fontWeight: FontWeight.Bold
                                                textStyle.color: Color.White
                                            }
                                        }

                                        Container {
                                            visible: (ListItemData.hasFlair === true)
                                            background: Color.create("#222224")
                                            leftPadding: 6.0
                                            rightPadding: 6.0
                                            topPadding: 2.0
                                            bottomPadding: 2.0
                                            rightMargin: 6.0
                                            Label {
                                                text: ListItemData.flair ? ListItemData.flair : ""
                                                textStyle.fontSize: FontSize.XSmall
                                                textStyle.fontWeight: FontWeight.Bold
                                                textStyle.color: Color.create("#00CCFF")
                                            }
                                        }

                                        Container {
                                            visible: (ListItemData.hasDomain === true)
                                            background: Color.create("#18181A")
                                            leftPadding: 6.0
                                            rightPadding: 6.0
                                            topPadding: 2.0
                                            bottomPadding: 2.0
                                            Label {
                                                text: "🌐 " + (ListItemData.domain ? ListItemData.domain : "")
                                                textStyle.fontSize: FontSize.XSmall
                                                textStyle.color: Color.create("#818384")
                                            }
                                        }
                                    }

                                    // Compact View Container
                                    Container {
                                        visible: (itemRoot.ListItem.view.currentViewMode === "compact")
                                        layout: StackLayout {
                                            orientation: LayoutOrientation.LeftToRight
                                        }
                                        horizontalAlignment: HorizontalAlignment.Fill

                                        Label {
                                            text: ListItemData.title ? ListItemData.title : ""
                                            textStyle.fontSize: FontSize.Medium
                                            textStyle.fontWeight: FontWeight.Bold
                                            textStyle.color: Color.White
                                            multiline: true
                                            layoutProperties: StackLayoutProperties {
                                                spaceQuota: 1.0
                                            }
                                            bottomMargin: 6.0
                                        }

                                        Container {
                                            visible: (ListItemData.hasThumbnail === true && !itemRoot.ListItem.view.isDataSaver)
                                            layout: DockLayout {}
                                            preferredWidth: 96.0
                                            preferredHeight: 96.0
                                            minWidth: 96.0
                                            minHeight: 96.0
                                            leftMargin: 10.0
                                            verticalAlignment: VerticalAlignment.Center

                                            WebImageView {
                                                url: (ListItemData.thumbnail && ListItemData.thumbnail.length > 0 && ListItemData.thumbnail !== "default") ? ListItemData.thumbnail : (ListItemData.previewImage ? ListItemData.previewImage : "")
                                                preferredWidth: 96.0
                                                preferredHeight: 96.0
                                                minWidth: 96.0
                                                minHeight: 96.0
                                                scalingMethod: ScalingMethod.AspectFill
                                            }

                                            // Compact Video Play Icon
                                            ImageView {
                                                visible: (ListItemData.isVideoPost === true)
                                                imageSource: "asset:///icons/ic_play.png"
                                                preferredWidth: 38.0
                                                preferredHeight: 38.0
                                                horizontalAlignment: HorizontalAlignment.Center
                                                verticalAlignment: VerticalAlignment.Center
                                            }
                                        }
                                    }

                                    // Card View Container
                                    Container {
                                        visible: (itemRoot.ListItem.view.currentViewMode !== "compact")
                                        layout: StackLayout {
                                            orientation: LayoutOrientation.TopToBottom
                                        }
                                        horizontalAlignment: HorizontalAlignment.Fill

                                        Label {
                                            text: ListItemData.title ? ListItemData.title : ""
                                            textStyle.fontSize: FontSize.Medium
                                            textStyle.fontWeight: FontWeight.Bold
                                            textStyle.color: Color.White
                                            multiline: true
                                            horizontalAlignment: HorizontalAlignment.Fill
                                            bottomMargin: 6.0
                                        }

                                        Container {
                                            visible: ((ListItemData.hasPreviewImage === true || ListItemData.hasThumbnail === true) && !itemRoot.ListItem.view.isDataSaver)
                                            layout: DockLayout {}
                                            horizontalAlignment: HorizontalAlignment.Center
                                            topMargin: 4.0
                                            bottomMargin: 8.0

                                            WebImageView {
                                                url: ListItemData.previewImage ? ListItemData.previewImage : (ListItemData.thumbnail ? ListItemData.thumbnail : "")
                                                preferredHeight: 320.0
                                                scalingMethod: ScalingMethod.AspectFit
                                                horizontalAlignment: HorizontalAlignment.Center
                                            }

                                            // Card Video Play Overlay Badge
                                            ImageView {
                                                visible: (ListItemData.isVideoPost === true)
                                                imageSource: "asset:///icons/ic_play.png"
                                                preferredWidth: 64.0
                                                preferredHeight: 64.0
                                                horizontalAlignment: HorizontalAlignment.Center
                                                verticalAlignment: VerticalAlignment.Center
                                            }
                                        }
                                    }

                                    // Modern Action / Stats Pill Row
                                    Container {
                                        layout: StackLayout {
                                            orientation: LayoutOrientation.LeftToRight
                                        }
                                        horizontalAlignment: HorizontalAlignment.Fill
                                        topMargin: 2.0
                                        bottomMargin: 4.0

                                        Container {
                                            background: Color.create(itemRoot.ListItem.view.themeCardBackground)
                                            leftPadding: 8.0
                                            rightPadding: 8.0
                                            topPadding: 3.0
                                            bottomPadding: 3.0
                                            rightMargin: 8.0

                                            Label {
                                                text: "▲ " + (ListItemData.scoreString ? ListItemData.scoreString : "0")
                                                textStyle.fontSize: FontSize.XSmall
                                                textStyle.fontWeight: FontWeight.Bold
                                                textStyle.color: Color.create(itemRoot.ListItem.view.themeAccent)
                                            }
                                        }

                                        Container {
                                            background: Color.create(itemRoot.ListItem.view.themeCardBackground)
                                            leftPadding: 8.0
                                            rightPadding: 8.0
                                            topPadding: 3.0
                                            bottomPadding: 3.0

                                            Label {
                                                text: "💬 " + (ListItemData.commentCountString ? ListItemData.commentCountString : "0")
                                                textStyle.fontSize: FontSize.XSmall
                                                textStyle.color: Color.create("#888888")
                                            }
                                        }
                                    }

                                    Divider {
                                        topMargin: 8.0
                                        bottomMargin: 2.0
                                    }

                                    // Bottom Loading Indicator when auto-loading next batch
                                    Container {
                                        visible: (itemRoot.ListItem && itemRoot.ListItem.indexPath && itemRoot.ListItem.view && itemRoot.ListItem.view.isLoadingMore && itemRoot.ListItem.view.dataModel && typeof itemRoot.ListItem.view.dataModel.size === "function" && itemRoot.ListItem.indexPath[0] === (itemRoot.ListItem.view.dataModel.size() - 1))
                                        horizontalAlignment: HorizontalAlignment.Center
                                        topPadding: 16.0
                                        bottomPadding: 16.0

                                        layout: StackLayout {
                                            orientation: LayoutOrientation.LeftToRight
                                        }

                                        ActivityIndicator {
                                            running: (itemRoot.ListItem && itemRoot.ListItem.view && itemRoot.ListItem.view.isLoadingMore)
                                            preferredWidth: 32.0
                                            preferredHeight: 32.0
                                            verticalAlignment: VerticalAlignment.Center
                                        }

                                        Label {
                                            text: "Loading more posts..."
                                            textStyle.fontSize: FontSize.Small
                                            textStyle.color: Color.create("#888888")
                                            verticalAlignment: VerticalAlignment.Center
                                            leftMargin: 12.0
                                        }
                                    }
                                }
                            }
                        ]
                    }
                }

                attachedObjects: [
                    ComponentDefinition {
                        id: subPostDetailComponent
                        source: "PostDetailPage.qml"
                    },
                    ComponentDefinition {
                        id: communityInfoComponent
                        source: "CommunityInfoPage.qml"
                    },
                    ComponentDefinition {
                        id: recentSubChipComponent
                        Container {
                            id: chipRoot
                            property string subName: ""
                            background: (_reddit.currentSubreddit === chipRoot.subName) ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                            leftPadding: 8.0
                            rightPadding: 8.0
                            topPadding: 3.0
                            bottomPadding: 3.0
                            rightMargin: 4.0
                            verticalAlignment: VerticalAlignment.Center
                            Label {
                                text: "r/" + chipRoot.subName
                                textStyle.fontSize: FontSize.XSmall
                                textStyle.color: (_reddit.currentSubreddit === chipRoot.subName) ? Color.White : Color.create("#00CCFF")
                            }
                            gestureHandlers: [
                                TapHandler {
                                    onTapped: {
                                        subInputField.text = chipRoot.subName;
                                        _reddit.loadSubreddit(chipRoot.subName);
                                    }
                                }
                            ]
                        }
                    }
                ]
            }
        }
    }

    // ==========================================
    // TAB 3: NOTIFICATIONS (INBOX & REPLIES)
    // ==========================================
    Tab {
        id: notificationsTab
        title: _reddit.unreadNotificationsCount > 0 ? ("Inbox (" + _reddit.unreadNotificationsCount + ")") : "Notifications"
        imageSource: "asset:///icons/ic_notifications.png"

        NavigationPane {
            id: notifNavPane

            onPopTransitionEnded: {
                page.destroy();
            }

            NotificationsPage {
                id: notifMainPage
            }
        }
    }

    // ==========================================
    // TAB 4: CHAT (DIRECT MESSAGES & LIVE CHAT)
    // ==========================================
    Tab {
        id: chatTab
        title: "Chat"
        imageSource: "asset:///icons/ic_chat.png"

        NavigationPane {
            id: chatNavPane

            onPopTransitionEnded: {
                page.destroy();
            }

            ChatPage {
                id: chatMainPage
            }
        }
    }

    // ==========================================
    // TAB 5: SEARCH
    // ==========================================
    Tab {
        id: searchTab
        title: "Search"
        imageSource: "asset:///icons/ic_search.png"

        NavigationPane {
            id: searchNavPane

            onPopTransitionEnded: {
                page.destroy();
            }

            Page {
                id: searchPage
                actionBarAutoHideBehavior: ActionBarAutoHideBehavior.HideOnScroll

                titleBar: TitleBar {
                    title: "Search Reddit"
                    scrollBehavior: TitleBarScrollBehavior.NonSticky
                }

                actions: [
                    ActionItem {
                        title: _reddit.isLoadingMore ? "Loading..." : "Load More ↓"
                        imageSource: "asset:///icons/ic_feed.png"
                        ActionBar.placement: ActionBarPlacement.OnBar
                        enabled: !_reddit.isLoadingMore
                        onTriggered: {
                            _reddit.loadMoreSearch();
                        }
                    },
                    ActionItem {
                        title: _reddit.viewMode === "card" ? "Compact View" : "Card View"
                        imageSource: "asset:///icons/ic_feed.png"
                        ActionBar.placement: ActionBarPlacement.InOverflow
                        onTriggered: {
                            _reddit.toggleViewMode();
                        }
                    }
                ]

                Container {
                    layout: DockLayout {}
                    horizontalAlignment: HorizontalAlignment.Fill
                    verticalAlignment: VerticalAlignment.Fill
                    background: Color.create(_reddit.backgroundColor)

                    ListView {
                        id: searchListView
                        scrollRole: ScrollRole.Main
                        property string themeAccent: _reddit.accentColor
                        property string themeBackground: _reddit.backgroundColor
                        property string themeSurface: _reddit.surfaceColor
                        property string themeCardBackground: _reddit.cardBackgroundColor
                        property string currentViewMode: _reddit.viewMode
                        property bool isDataSaver: _reddit.dataSaver
                        property bool isLoading: _reddit.isLoading
                        property bool isLoadingMore: _reddit.isLoadingMore
                        property bool hasMore: _reddit.hasMoreSearch
                        function loadMore() {
                            _reddit.loadMoreSearch();
                        }
                        function openSubreddit(subName) {
                            if (!subName || subName.length === 0) return;
                            var clean = subName.trim();
                            if (clean.indexOf("r/") === 0) clean = clean.substring(2);
                            _reddit.loadSubreddit(clean);
                            rootTabbedPane.activeTab = subredditsTab;
                        }
                        function openUserProfile(username) {
                            if (!username || username.length === 0) return;
                            var clean = username.trim();
                            if (clean.indexOf("u/") === 0) clean = clean.substring(2);
                            _reddit.loadUserProfile(clean);
                            var userPage = userProfileComponent.createObject();
                            if (userPage) {
                                searchNavPane.push(userPage);
                            }
                        }
                        dataModel: _reddit.searchModel
                        horizontalAlignment: HorizontalAlignment.Fill
                        verticalAlignment: VerticalAlignment.Fill

                        onTriggered: {
                            var item = dataModel.data(indexPath);
                            _reddit.setActivePostFromMap(item);
                            var page = postDetailComponent.createObject();
                            searchNavPane.push(page);
                        }

                        leadingVisual: Container {
                            horizontalAlignment: HorizontalAlignment.Fill
                            background: Color.create(_reddit.surfaceColor)
                            topPadding: 8.0
                            bottomPadding: 8.0
                            leftPadding: 10.0
                            rightPadding: 10.0

                            // Search Input Box
                            Container {
                                layout: StackLayout {
                                    orientation: LayoutOrientation.LeftToRight
                                }
                                horizontalAlignment: HorizontalAlignment.Fill
                                background: Color.create(_reddit.cardBackgroundColor)
                                topPadding: 2.0
                                bottomPadding: 2.0
                                leftPadding: 8.0
                                rightPadding: 4.0

                                Label {
                                    text: "🔍"
                                    textStyle.fontSize: FontSize.XSmall
                                    textStyle.color: Color.create("#818384")
                                    verticalAlignment: VerticalAlignment.Center
                                    rightMargin: 4.0
                                }

                                TextField {
                                    id: searchField
                                    hintText: (_reddit.searchSubreddit ? ("Search in r/" + _reddit.searchSubreddit + "...") : "Search Reddit...")
                                    layoutProperties: StackLayoutProperties {
                                        spaceQuota: 1.0
                                    }
                                    onFocusedChanged: {
                                        _reddit.setInputFocused(focused);
                                    }
                                    input {
                                        submitKey: SubmitKey.Submit
                                        onSubmitted: {
                                            if (searchField.text.trim().length > 0) {
                                                _reddit.search(searchField.text.trim());
                                            }
                                        }
                                    }
                                    verticalAlignment: VerticalAlignment.Center
                                }

                                Container {
                                    background: Color.create(_reddit.accentColor)
                                    verticalAlignment: VerticalAlignment.Center
                                    leftPadding: 10.0
                                    rightPadding: 10.0
                                    topPadding: 4.0
                                    bottomPadding: 4.0

                                    Label {
                                        text: "Search"
                                        textStyle.fontSize: FontSize.XSmall
                                        textStyle.fontWeight: FontWeight.Bold
                                        textStyle.color: Color.White
                                    }

                                    gestureHandlers: [
                                        TapHandler {
                                            onTapped: {
                                                if (searchField.text.trim().length > 0) {
                                                    _reddit.search(searchField.text.trim());
                                                }
                                            }
                                        }
                                    ]
                                }
                            }

                            // Scope Selector (All Reddit vs In-Subreddit)
                            Container {
                                layout: StackLayout {
                                    orientation: LayoutOrientation.LeftToRight
                                }
                                horizontalAlignment: HorizontalAlignment.Fill
                                topMargin: 6.0

                                Container {
                                    background: (_reddit.searchSubreddit === "") ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                    leftPadding: 8.0
                                    rightPadding: 8.0
                                    topPadding: 3.0
                                    bottomPadding: 3.0
                                    rightMargin: 6.0
                                    Label {
                                        text: "🌐 All Reddit"
                                        textStyle.fontSize: FontSize.XSmall
                                        textStyle.fontWeight: FontWeight.Bold
                                        textStyle.color: Color.White
                                    }
                                    gestureHandlers: [
                                        TapHandler {
                                            onTapped: {
                                                _reddit.setSearchSubreddit("");
                                            }
                                        }
                                    ]
                                }

                                Container {
                                    visible: (_reddit.currentSubreddit && _reddit.currentSubreddit.length > 0)
                                    background: (_reddit.searchSubreddit === _reddit.currentSubreddit) ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                    leftPadding: 8.0
                                    rightPadding: 8.0
                                    topPadding: 3.0
                                    bottomPadding: 3.0
                                    Label {
                                        text: "🎯 r/" + _reddit.currentSubreddit
                                        textStyle.fontSize: FontSize.XSmall
                                        textStyle.fontWeight: FontWeight.Bold
                                        textStyle.color: (_reddit.searchSubreddit === _reddit.currentSubreddit) ? Color.White : Color.create("#00CCFF")
                                    }
                                    gestureHandlers: [
                                        TapHandler {
                                            onTapped: {
                                                _reddit.setSearchSubreddit(_reddit.currentSubreddit);
                                            }
                                        }
                                    ]
                                }
                            }

                            // Horizontal Sort Filter Chips
                            ScrollView {
                                scrollViewProperties {
                                    scrollMode: ScrollMode.Horizontal
                                }
                                horizontalAlignment: HorizontalAlignment.Fill
                                topMargin: 4.0

                                Container {
                                    layout: StackLayout {
                                        orientation: LayoutOrientation.LeftToRight
                                    }

                                    // Relevance
                                    Container {
                                        background: (_reddit.searchSort === "relevance") ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 3.0
                                        bottomPadding: 3.0
                                        rightMargin: 6.0
                                        Label {
                                            text: "🎯 Relevance"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.fontWeight: FontWeight.Bold
                                            textStyle.color: (_reddit.searchSort === "relevance") ? Color.White : Color.create("#818384")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { _reddit.setSearchSort("relevance"); } } ]
                                    }

                                    // Hot
                                    Container {
                                        background: (_reddit.searchSort === "hot") ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 3.0
                                        bottomPadding: 3.0
                                        rightMargin: 6.0
                                        Label {
                                            text: "🔥 Hot"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.fontWeight: FontWeight.Bold
                                            textStyle.color: (_reddit.searchSort === "hot") ? Color.White : Color.create("#818384")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { _reddit.setSearchSort("hot"); } } ]
                                    }

                                    // Top
                                    Container {
                                        background: (_reddit.searchSort === "top") ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 3.0
                                        bottomPadding: 3.0
                                        rightMargin: 6.0
                                        Label {
                                            text: "🏆 Top"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.fontWeight: FontWeight.Bold
                                            textStyle.color: (_reddit.searchSort === "top") ? Color.White : Color.create("#818384")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { _reddit.setSearchSort("top"); } } ]
                                    }

                                    // New
                                    Container {
                                        background: (_reddit.searchSort === "new") ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 3.0
                                        bottomPadding: 3.0
                                        rightMargin: 6.0
                                        Label {
                                            text: "✨ New"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.fontWeight: FontWeight.Bold
                                            textStyle.color: (_reddit.searchSort === "new") ? Color.White : Color.create("#818384")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { _reddit.setSearchSort("new"); } } ]
                                    }

                                    // Comments
                                    Container {
                                        background: (_reddit.searchSort === "comments") ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 3.0
                                        bottomPadding: 3.0
                                        Label {
                                            text: "💬 Most Comments"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.fontWeight: FontWeight.Bold
                                            textStyle.color: (_reddit.searchSort === "comments") ? Color.White : Color.create("#818384")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { _reddit.setSearchSort("comments"); } } ]
                                    }
                                }
                            }

                            // Time Filter Chips (All Time, Past Year, Past Month, Past Week, Past 24h, Past Hour)
                            ScrollView {
                                scrollViewProperties {
                                    scrollMode: ScrollMode.Horizontal
                                }
                                horizontalAlignment: HorizontalAlignment.Fill
                                topMargin: 4.0

                                Container {
                                    layout: StackLayout {
                                        orientation: LayoutOrientation.LeftToRight
                                    }

                                    // All Time
                                    Container {
                                        background: (_reddit.searchTimeFilter === "all") ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 3.0
                                        bottomPadding: 3.0
                                        rightMargin: 6.0
                                        Label {
                                            text: "All Time"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: (_reddit.searchTimeFilter === "all") ? Color.White : Color.create("#818384")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { _reddit.setSearchTimeFilter("all"); } } ]
                                    }

                                    // Past Year
                                    Container {
                                        background: (_reddit.searchTimeFilter === "year") ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 3.0
                                        bottomPadding: 3.0
                                        rightMargin: 6.0
                                        Label {
                                            text: "Past Year"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: (_reddit.searchTimeFilter === "year") ? Color.White : Color.create("#818384")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { _reddit.setSearchTimeFilter("year"); } } ]
                                    }

                                    // Past Month
                                    Container {
                                        background: (_reddit.searchTimeFilter === "month") ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 3.0
                                        bottomPadding: 3.0
                                        rightMargin: 6.0
                                        Label {
                                            text: "Past Month"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: (_reddit.searchTimeFilter === "month") ? Color.White : Color.create("#818384")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { _reddit.setSearchTimeFilter("month"); } } ]
                                    }

                                    // Past Week
                                    Container {
                                        background: (_reddit.searchTimeFilter === "week") ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 3.0
                                        bottomPadding: 3.0
                                        rightMargin: 6.0
                                        Label {
                                            text: "Past Week"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: (_reddit.searchTimeFilter === "week") ? Color.White : Color.create("#818384")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { _reddit.setSearchTimeFilter("week"); } } ]
                                    }

                                    // Past 24 Hours
                                    Container {
                                        background: (_reddit.searchTimeFilter === "day") ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 3.0
                                        bottomPadding: 3.0
                                        rightMargin: 6.0
                                        Label {
                                            text: "Past 24h"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: (_reddit.searchTimeFilter === "day") ? Color.White : Color.create("#818384")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { _reddit.setSearchTimeFilter("day"); } } ]
                                    }

                                    // Past Hour
                                    Container {
                                        background: (_reddit.searchTimeFilter === "hour") ? Color.create(_reddit.accentColor) : Color.create(_reddit.cardBackgroundColor)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 3.0
                                        bottomPadding: 3.0
                                        Label {
                                            text: "Past Hour"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: (_reddit.searchTimeFilter === "hour") ? Color.White : Color.create("#818384")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { _reddit.setSearchTimeFilter("hour"); } } ]
                                    }
                                }
                            }
                        }

                        listItemComponents: [
                            ListItemComponent {
                                type: ""
                                Container {
                                    id: itemRoot
                                    horizontalAlignment: HorizontalAlignment.Fill
                                    background: Color.create(itemRoot.ListItem.view.themeBackground)
                                    topPadding: 10.0
                                    bottomPadding: 10.0
                                    leftPadding: 14.0
                                    rightPadding: 14.0

                                    // Automatic Infinite Scrolling Trigger
                                    property bool _autoLoad: (function() {
                                        if (ListItemData && typeof ListItemData.id !== "undefined") {
                                            if (itemRoot.ListItem && itemRoot.ListItem.indexPath && itemRoot.ListItem.view) {
                                                var view = itemRoot.ListItem.view;
                                                var idx = itemRoot.ListItem.indexPath[0];
                                                var model = view.dataModel;
                                                if (model && typeof model.size === "function") {
                                                    var total = model.size();
                                                    if (total > 0 && idx >= (total - 6)) {
                                                        if (!view.isLoading && !view.isLoadingMore && view.hasMore) {
                                                            view.loadMore();
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                        return false;
                                    })()

                                    Container {
                                        layout: StackLayout {
                                            orientation: LayoutOrientation.LeftToRight
                                        }
                                        horizontalAlignment: HorizontalAlignment.Fill
                                        bottomPadding: 4.0

                                        Label {
                                            text: ListItemData.subreddit ? ListItemData.subreddit : ""
                                            textStyle.fontWeight: FontWeight.Bold
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: Color.create(itemRoot.ListItem.view.themeAccent)
                                            gestureHandlers: [
                                                TapHandler {
                                                    onTapped: {
                                                        itemRoot.ListItem.view.openSubreddit(ListItemData.subreddit);
                                                    }
                                                }
                                            ]
                                        }
                                        Label {
                                            text: " • u/" + (ListItemData.author ? ListItemData.author : "")
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: Color.create("#888888")
                                            gestureHandlers: [
                                                TapHandler {
                                                    onTapped: {
                                                        itemRoot.ListItem.view.openUserProfile(ListItemData.author);
                                                    }
                                                }
                                            ]
                                        }
                                    }

                                    // Badges Row (Gallery, Video)
                                    Container {
                                        layout: StackLayout {
                                            orientation: LayoutOrientation.LeftToRight
                                        }
                                        horizontalAlignment: HorizontalAlignment.Fill
                                        bottomPadding: 4.0

                                        // Gallery Badge
                                        Container {
                                            visible: (ListItemData.isGallery === true)
                                            background: Color.create("#7B1FA2")
                                            leftPadding: 6.0
                                            rightPadding: 6.0
                                            topPadding: 2.0
                                            bottomPadding: 2.0
                                            rightMargin: 6.0
                                            Label {
                                                text: "🖼️ " + (ListItemData.galleryCount ? ListItemData.galleryCount : "") + " PHOTOS"
                                                textStyle.fontSize: FontSize.XSmall
                                                textStyle.fontWeight: FontWeight.Bold
                                                textStyle.color: Color.White
                                            }
                                        }

                                        // Video Badge
                                        Container {
                                            visible: (ListItemData.isVideoPost === true)
                                            background: Color.create(itemRoot.ListItem.view.themeAccent)
                                            leftPadding: 6.0
                                            rightPadding: 6.0
                                            topPadding: 2.0
                                            bottomPadding: 2.0
                                            rightMargin: 6.0
                                            Label {
                                                text: "VIDEO"
                                                textStyle.fontSize: FontSize.XSmall
                                                textStyle.fontWeight: FontWeight.Bold
                                                textStyle.color: Color.White
                                            }
                                        }
                                    }

                                    Divider {
                                        topMargin: 8.0
                                        bottomMargin: 2.0
                                    }

                                    // Bottom Loading Indicator when auto-loading next batch
                                    Container {
                                        visible: (itemRoot.ListItem && itemRoot.ListItem.indexPath && itemRoot.ListItem.view && itemRoot.ListItem.view.isLoadingMore && itemRoot.ListItem.view.dataModel && typeof itemRoot.ListItem.view.dataModel.size === "function" && itemRoot.ListItem.indexPath[0] === (itemRoot.ListItem.view.dataModel.size() - 1))
                                        horizontalAlignment: HorizontalAlignment.Center
                                        topPadding: 16.0
                                        bottomPadding: 16.0

                                        layout: StackLayout {
                                            orientation: LayoutOrientation.LeftToRight
                                        }

                                        ActivityIndicator {
                                            running: (itemRoot.ListItem && itemRoot.ListItem.view && itemRoot.ListItem.view.isLoadingMore)
                                            preferredWidth: 32.0
                                            preferredHeight: 32.0
                                            verticalAlignment: VerticalAlignment.Center
                                        }

                                        Label {
                                            text: "Loading more posts..."
                                            textStyle.fontSize: FontSize.Small
                                            textStyle.color: Color.create("#888888")
                                            verticalAlignment: VerticalAlignment.Center
                                            leftMargin: 12.0
                                        }
                                    }
                                }
                            }
                        ]
                    }
                }

                attachedObjects: [
                    ComponentDefinition {
                        id: searchPostDetailComponent
                        source: "PostDetailPage.qml"
                    }
                ]
            }
        }
    }

    // ==========================================
    // TAB 4: SAVED POSTS & BROWSING HISTORY
    // ==========================================
    Tab {
        id: savedTab
        title: "Saved"
        imageSource: "asset:///icons/ic_saved.png"

        NavigationPane {
            id: savedNavPane

            onPopTransitionEnded: {
                page.destroy();
            }

            Page {
                id: savedPage
                property string activeMode: "saved" // "saved" or "history"
                actionBarAutoHideBehavior: ActionBarAutoHideBehavior.HideOnScroll

                titleBar: TitleBar {
                    title: (savedPage.activeMode === "saved" ? "Offline Saved Posts" : "Browsing History")
                    scrollBehavior: TitleBarScrollBehavior.NonSticky
                }

                actions: [
                    ActionItem {
                        title: (savedPage.activeMode === "saved" ? "Reload Saved" : "Clear History")
                        imageSource: (savedPage.activeMode === "saved" ? "asset:///icons/ic_reload.png" : "asset:///icons/ic_delete.png")
                        ActionBar.placement: ActionBarPlacement.OnBar
                        onTriggered: {
                            if (savedPage.activeMode === "saved") {
                                _reddit.loadSavedPosts();
                            } else {
                                _reddit.clearRecentPosts();
                            }
                        }
                    },
                    ActionItem {
                        title: _reddit.viewMode === "card" ? "Compact View" : "Card View"
                        imageSource: "asset:///icons/ic_feed.png"
                        ActionBar.placement: ActionBarPlacement.InOverflow
                        onTriggered: {
                            _reddit.toggleViewMode();
                        }
                    }
                ]

                Container {
                    layout: DockLayout {}
                    horizontalAlignment: HorizontalAlignment.Fill
                    verticalAlignment: VerticalAlignment.Fill
                    background: Color.create(_reddit.backgroundColor)

                    // Saved & History Posts List
                    ListView {
                        id: savedListView
                        scrollRole: ScrollRole.Main
                        property string themeAccent: _reddit.accentColor
                        property string themeBackground: _reddit.backgroundColor
                        property string themeSurface: _reddit.surfaceColor
                        property string themeCardBackground: _reddit.cardBackgroundColor
                        property string currentViewMode: _reddit.viewMode
                        property bool isDataSaver: _reddit.dataSaver
                        function openSubreddit(subName) {
                            if (!subName || subName.length === 0) return;
                            var clean = subName.trim();
                            if (clean.indexOf("r/") === 0) clean = clean.substring(2);
                            _reddit.loadSubreddit(clean);
                            rootTabbedPane.activeTab = subredditsTab;
                        }
                        function openUserProfile(username) {
                            if (!username || username.length === 0) return;
                            var clean = username.trim();
                            if (clean.indexOf("u/") === 0) clean = clean.substring(2);
                            _reddit.loadUserProfile(clean);
                            var userPage = userProfileComponent.createObject();
                            if (userPage) {
                                savedNavPane.push(userPage);
                            }
                        }
                        dataModel: (savedPage.activeMode === "saved" ? _reddit.savedPostsModel : _reddit.recentPostsModel)
                        horizontalAlignment: HorizontalAlignment.Fill
                        verticalAlignment: VerticalAlignment.Fill

                        onTriggered: {
                            var item = dataModel.data(indexPath);
                            _reddit.setActivePostFromMap(item);
                            var page = postDetailComponent.createObject();
                            savedNavPane.push(page);
                        }

                        leadingVisual: Container {
                            horizontalAlignment: HorizontalAlignment.Fill
                            background: Color.create(_reddit.surfaceColor)
                            topPadding: 8.0
                            bottomPadding: 8.0
                            leftPadding: 10.0
                            rightPadding: 10.0

                            // Segment Switcher: [★ Saved Posts] | [🕒 Browsing History]
                            Container {
                                layout: StackLayout {
                                    orientation: LayoutOrientation.LeftToRight
                                }
                                horizontalAlignment: HorizontalAlignment.Fill
                                background: Color.create(_reddit.cardBackgroundColor)
                                topPadding: 4.0
                                bottomPadding: 4.0
                                leftPadding: 4.0
                                rightPadding: 4.0

                                // Saved Posts Segment
                                Container {
                                    layoutProperties: StackLayoutProperties { spaceQuota: 1.0 }
                                    background: (savedPage.activeMode === "saved") ? Color.create(_reddit.accentColor) : Color.Transparent
                                    topPadding: 6.0
                                    bottomPadding: 6.0
                                    horizontalAlignment: HorizontalAlignment.Center
                                    Label {
                                        text: "★ Saved Posts"
                                        textStyle.fontSize: FontSize.XSmall
                                        textStyle.fontWeight: FontWeight.Bold
                                        textStyle.color: (savedPage.activeMode === "saved") ? Color.White : Color.create("#888888")
                                        horizontalAlignment: HorizontalAlignment.Center
                                    }
                                    gestureHandlers: [
                                        TapHandler {
                                            onTapped: {
                                                savedPage.activeMode = "saved";
                                            }
                                        }
                                    ]
                                }

                                // Browsing History Segment
                                Container {
                                    layoutProperties: StackLayoutProperties { spaceQuota: 1.0 }
                                    background: (savedPage.activeMode === "history") ? Color.create(_reddit.accentColor) : Color.Transparent
                                    topPadding: 6.0
                                    bottomPadding: 6.0
                                    horizontalAlignment: HorizontalAlignment.Center
                                    Label {
                                        text: "🕒 Browsing History"
                                        textStyle.fontSize: FontSize.XSmall
                                        textStyle.fontWeight: FontWeight.Bold
                                        textStyle.color: (savedPage.activeMode === "history") ? Color.White : Color.create("#888888")
                                        horizontalAlignment: HorizontalAlignment.Center
                                    }
                                    gestureHandlers: [
                                        TapHandler {
                                            onTapped: {
                                                savedPage.activeMode = "history";
                                            }
                                        }
                                    ]
                                }
                            }

                            // Empty State
                            Container {
                                visible: (savedPage.activeMode === "saved" ? _reddit.savedPostsModel.size() === 0 : _reddit.recentPostsModel.size() === 0)
                                horizontalAlignment: HorizontalAlignment.Center
                                topPadding: 30.0
                                bottomPadding: 30.0
                                leftPadding: 20.0
                                rightPadding: 20.0

                                Label {
                                    text: (savedPage.activeMode === "saved" ? "No Saved Posts" : "No Browsing History")
                                    textStyle.fontSize: FontSize.Large
                                    textStyle.fontWeight: FontWeight.Bold
                                    textStyle.color: Color.create("#AAAAAA")
                                    horizontalAlignment: HorizontalAlignment.Center
                                    bottomMargin: 8.0
                                }

                                Label {
                                    text: (savedPage.activeMode === "saved" ? "Tap the Save button on any post to bookmark it for offline reading." : "Posts you open and view will automatically appear here for quick recall.")
                                    textStyle.fontSize: FontSize.Small
                                    textStyle.color: Color.create("#666666")
                                    multiline: true
                                    horizontalAlignment: HorizontalAlignment.Center
                                }
                            }
                        }

                        listItemComponents: [
                            ListItemComponent {
                                type: ""
                                Container {
                                    id: itemRoot
                                    horizontalAlignment: HorizontalAlignment.Fill
                                    background: Color.create(itemRoot.ListItem.view.themeBackground)
                                    topPadding: 10.0
                                    bottomPadding: 10.0
                                    leftPadding: 14.0
                                    rightPadding: 14.0

                                    Container {
                                        layout: StackLayout {
                                            orientation: LayoutOrientation.LeftToRight
                                        }
                                        horizontalAlignment: HorizontalAlignment.Fill
                                        bottomPadding: 4.0

                                        Label {
                                            text: ListItemData.subreddit ? ListItemData.subreddit : ""
                                            textStyle.fontWeight: FontWeight.Bold
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: Color.create(itemRoot.ListItem.view.themeAccent)
                                            gestureHandlers: [
                                                TapHandler {
                                                    onTapped: {
                                                        itemRoot.ListItem.view.openSubreddit(ListItemData.subreddit);
                                                    }
                                                }
                                            ]
                                        }
                                        Label {
                                            text: " • u/" + (ListItemData.author ? ListItemData.author : "")
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: Color.create("#888888")
                                            gestureHandlers: [
                                                TapHandler {
                                                    onTapped: {
                                                        itemRoot.ListItem.view.openUserProfile(ListItemData.author);
                                                    }
                                                }
                                            ]
                                        }
                                    }

                                    // Compact View Container
                                    Container {
                                        visible: (itemRoot.ListItem.view.currentViewMode === "compact")
                                        layout: StackLayout {
                                            orientation: LayoutOrientation.LeftToRight
                                        }
                                        horizontalAlignment: HorizontalAlignment.Fill

                                        Label {
                                            text: ListItemData.title ? ListItemData.title : ""
                                            textStyle.fontSize: FontSize.Medium
                                            textStyle.fontWeight: FontWeight.Bold
                                            textStyle.color: Color.White
                                            multiline: true
                                            layoutProperties: StackLayoutProperties {
                                                spaceQuota: 1.0
                                            }
                                            bottomMargin: 6.0
                                        }

                                        Container {
                                            visible: (ListItemData.hasThumbnail === true && !itemRoot.ListItem.view.isDataSaver)
                                            layout: DockLayout {}
                                            preferredWidth: 96.0
                                            preferredHeight: 96.0
                                            minWidth: 96.0
                                            minHeight: 96.0
                                            leftMargin: 10.0
                                            verticalAlignment: VerticalAlignment.Center

                                            WebImageView {
                                                url: (ListItemData.thumbnail && ListItemData.thumbnail.length > 0 && ListItemData.thumbnail !== "default") ? ListItemData.thumbnail : (ListItemData.previewImage ? ListItemData.previewImage : "")
                                                preferredWidth: 96.0
                                                preferredHeight: 96.0
                                                minWidth: 96.0
                                                minHeight: 96.0
                                                scalingMethod: ScalingMethod.AspectFill
                                            }

                                            // Compact Video Play Icon
                                            ImageView {
                                                visible: (ListItemData.isVideoPost === true)
                                                imageSource: "asset:///icons/ic_play.png"
                                                preferredWidth: 38.0
                                                preferredHeight: 38.0
                                                horizontalAlignment: HorizontalAlignment.Center
                                                verticalAlignment: VerticalAlignment.Center
                                            }
                                        }
                                    }

                                    // Card View Container
                                    Container {
                                        visible: (itemRoot.ListItem.view.currentViewMode !== "compact")
                                        layout: StackLayout {
                                            orientation: LayoutOrientation.TopToBottom
                                        }
                                        horizontalAlignment: HorizontalAlignment.Fill

                                        Label {
                                            text: ListItemData.title ? ListItemData.title : ""
                                            textStyle.fontSize: FontSize.Medium
                                            textStyle.fontWeight: FontWeight.Bold
                                            textStyle.color: Color.White
                                            multiline: true
                                            horizontalAlignment: HorizontalAlignment.Fill
                                            bottomMargin: 6.0
                                        }

                                        Container {
                                            visible: ((ListItemData.hasPreviewImage === true || ListItemData.hasThumbnail === true) && !itemRoot.ListItem.view.isDataSaver)
                                            layout: DockLayout {}
                                            horizontalAlignment: HorizontalAlignment.Center
                                            topMargin: 4.0
                                            bottomMargin: 8.0

                                            WebImageView {
                                                url: ListItemData.previewImage ? ListItemData.previewImage : (ListItemData.thumbnail ? ListItemData.thumbnail : "")
                                                preferredHeight: 320.0
                                                scalingMethod: ScalingMethod.AspectFit
                                                horizontalAlignment: HorizontalAlignment.Center
                                            }

                                            // Card Video Play Overlay Badge
                                            ImageView {
                                                visible: (ListItemData.isVideoPost === true)
                                                imageSource: "asset:///icons/ic_play.png"
                                                preferredWidth: 64.0
                                                preferredHeight: 64.0
                                                horizontalAlignment: HorizontalAlignment.Center
                                                verticalAlignment: VerticalAlignment.Center
                                            }
                                        }
                                    }

                                    Container {
                                        layout: StackLayout {
                                            orientation: LayoutOrientation.LeftToRight
                                        }
                                        horizontalAlignment: HorizontalAlignment.Fill
                                        topMargin: 2.0
                                        bottomMargin: 4.0

                                        Container {
                                            background: Color.create(itemRoot.ListItem.view.themeCardBackground)
                                            leftPadding: 8.0
                                            rightPadding: 8.0
                                            topPadding: 3.0
                                            bottomPadding: 3.0
                                            rightMargin: 8.0

                                            Label {
                                                text: "★ Saved"
                                                textStyle.fontSize: FontSize.XSmall
                                                textStyle.fontWeight: FontWeight.Bold
                                                textStyle.color: Color.create("#FFCC00")
                                            }
                                        }

                                        Container {
                                            background: Color.create(itemRoot.ListItem.view.themeCardBackground)
                                            leftPadding: 8.0
                                            rightPadding: 8.0
                                            topPadding: 3.0
                                            bottomPadding: 3.0

                                            Label {
                                                text: "▲ " + (ListItemData.scoreString ? ListItemData.scoreString : "0")
                                                textStyle.fontSize: FontSize.XSmall
                                                textStyle.color: Color.create("#888888")
                                            }
                                        }
                                    }

                                    Divider {
                                        topMargin: 8.0
                                        bottomMargin: 2.0
                                    }
                                }
                            }
                        ]
                    }
                }

                attachedObjects: [
                    ComponentDefinition {
                        id: savedPostDetailComponent
                        source: "PostDetailPage.qml"
                    }
                ]
            }
        }
    }

    // ==========================================
    // TAB 5: SETTINGS (BETWEEN SAVED AND ABOUT)
    // ==========================================
    Tab {
        id: settingsTab
        title: "Settings"
        imageSource: "asset:///icons/ic_settings.png"

        NavigationPane {
            id: settingsNavPane

            onPopTransitionEnded: {
                page.destroy();
            }

            SettingsPage {
                id: settingsPage
            }
        }
    }

    // ==========================================
    // TAB 6: ABOUT APP & SYSTEM INFORMATION
    // ==========================================
    Tab {
        id: aboutTab
        title: "About"
        imageSource: "asset:///icons/ic_info.png"

        NavigationPane {
            id: aboutNavPane

            onPopTransitionEnded: {
                page.destroy();
            }

            Page {
                id: aboutPage
                actionBarAutoHideBehavior: ActionBarAutoHideBehavior.HideOnScroll

                titleBar: TitleBar {
                    title: "About Reddit"
                    scrollBehavior: TitleBarScrollBehavior.NonSticky
                }

                ScrollView {
                    scrollRole: ScrollRole.Main
                    horizontalAlignment: HorizontalAlignment.Fill
                    verticalAlignment: VerticalAlignment.Fill

                    Container {
                        horizontalAlignment: HorizontalAlignment.Fill
                        verticalAlignment: VerticalAlignment.Fill
                        background: Color.create(_reddit.backgroundColor)
                        topPadding: 20.0
                        bottomPadding: 24.0
                        leftPadding: 18.0
                        rightPadding: 18.0

                        // App Title & Version Header
                        Label {
                            text: "Reddit for BlackBerry 10"
                            textStyle.fontSize: FontSize.Large
                            textStyle.fontWeight: FontWeight.Bold
                            textStyle.color: Color.White
                            horizontalAlignment: HorizontalAlignment.Center
                            bottomMargin: 4.0
                        }

                        Label {
                            text: "Modern Edition • v1.4.0"
                            textStyle.fontSize: FontSize.Small
                            textStyle.color: Color.create("#888888")
                            horizontalAlignment: HorizontalAlignment.Center
                            bottomMargin: 14.0
                        }

                        Divider {
                            bottomMargin: 14.0
                        }

                        // ==========================================
                        // APP INFORMATION & SYSTEM ARCHITECTURE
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
                                text: "📱 Application Information"
                                textStyle.fontWeight: FontWeight.Bold
                                textStyle.fontSize: FontSize.Medium
                                textStyle.color: Color.create(_reddit.accentColor)
                                bottomMargin: 8.0
                            }

                            Label {
                                text: "Architecture: Native C++11 & Qt 4.8 / Cascades\nPlatform: BlackBerry 10 (QNX Neutrino RTOS)\nDisplay: 720x720 AMOLED High-Contrast Engine\nDevice Optimization: BlackBerry Q10 / Q5 / Classic / Passport\nNetwork: Async QNetworkAccessManager with OAuth 2.0 & SSL Fallback"
                                textStyle.fontSize: FontSize.XXSmall
                                textStyle.color: Color.create("#BBBBBB")
                                multiline: true
                                bottomMargin: 10.0
                            }

                            Divider {
                                bottomMargin: 8.0
                            }

                            Label {
                                text: "✨ Core Features:"
                                textStyle.fontWeight: FontWeight.Bold
                                textStyle.fontSize: FontSize.XSmall
                                textStyle.color: Color.White
                                bottomMargin: 4.0
                            }

                            Label {
                                text: "• High-speed Reddit feed browsing with Hot, New, Top, and Rising sorting\n• Subreddit Explorer with live community member & active counts\n• Full post view with rich media, video player, and color-coded comments\n• Dedicated Settings panel for themes, filters, and storage management\n• Physical hardware QWERTY keyboard shortcuts\n• Active Frame Cover with real-time stats\n• In-app image disk cache manager & storage cleaner\n• Offline bookmarks and browsing history"
                                textStyle.fontSize: FontSize.XXSmall
                                textStyle.color: Color.create("#888888")
                                multiline: true
                            }
                        }

                        // Credits & Copyright
                        Container {
                            horizontalAlignment: HorizontalAlignment.Fill
                            background: Color.create(_reddit.surfaceColor)
                            topPadding: 12.0
                            bottomPadding: 12.0
                            leftPadding: 14.0
                            rightPadding: 14.0

                            Label {
                                text: "Antigravity Modern BB10 Project"
                                textStyle.fontSize: FontSize.XSmall
                                textStyle.fontWeight: FontWeight.Bold
                                textStyle.color: Color.create(_reddit.accentColor)
                                horizontalAlignment: HorizontalAlignment.Center
                                bottomMargin: 2.0
                            }

                            Label {
                                text: "Reddit is a registered trademark of Reddit Inc. This open-source client is unaffiliated with Reddit Inc."
                                textStyle.fontSize: FontSize.XXSmall
                                textStyle.color: Color.create("#666666")
                                multiline: true
                                horizontalAlignment: HorizontalAlignment.Center
                            }
                        }
                    }
                }
            }
        }
    }

    attachedObjects: [
        ComponentDefinition {
            id: settingsPageDef
            source: "SettingsPage.qml"
        },
        ComponentDefinition {
            id: postDetailComponent
            source: "PostDetailPage.qml"
        },
        ComponentDefinition {
            id: userProfileComponent
            source: "UserProfilePage.qml"
        },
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
        },
        ComponentDefinition {
            id: oauthLoginPageDef
            source: "OAuthLoginPage.qml"
        },
        SceneCover {
            id: activeCover
            content: Container {
                background: Color.create(_reddit.backgroundColor)
                horizontalAlignment: HorizontalAlignment.Fill
                verticalAlignment: VerticalAlignment.Fill
                topPadding: 16.0
                bottomPadding: 16.0
                leftPadding: 14.0
                rightPadding: 14.0

                layout: StackLayout {
                    orientation: LayoutOrientation.TopToBottom
                }

                // Header Row
                Container {
                    layout: StackLayout {
                        orientation: LayoutOrientation.LeftToRight
                    }
                    horizontalAlignment: HorizontalAlignment.Fill
                    bottomPadding: 6.0

                    ImageView {
                        imageSource: "asset:///icons/ic_feed.png"
                        preferredWidth: 32.0
                        preferredHeight: 32.0
                        verticalAlignment: VerticalAlignment.Center
                        rightMargin: 8.0
                    }

                    Label {
                        text: _reddit.coverSubreddit ? _reddit.coverSubreddit : "Reddit"
                        textStyle.fontSize: FontSize.Medium
                        textStyle.fontWeight: FontWeight.Bold
                        textStyle.color: Color.create(_reddit.accentColor)
                        verticalAlignment: VerticalAlignment.Center
                    }
                }

                Divider {
                    bottomMargin: 8.0
                }

                // Headline
                Label {
                    text: _reddit.coverTitle ? _reddit.coverTitle : "Reddit for BlackBerry 10"
                    textStyle.fontSize: FontSize.Small
                    textStyle.fontWeight: FontWeight.Bold
                    textStyle.color: Color.White
                    multiline: true
                    horizontalAlignment: HorizontalAlignment.Fill
                    layoutProperties: StackLayoutProperties {
                        spaceQuota: 1.0
                    }
                }

                // Stats Bottom Bar
                Container {
                    layout: StackLayout {
                        orientation: LayoutOrientation.LeftToRight
                    }
                    horizontalAlignment: HorizontalAlignment.Fill

                    Label {
                        text: "▲ " + (_reddit.coverScore ? _reddit.coverScore : "0")
                        textStyle.fontSize: FontSize.XSmall
                        textStyle.fontWeight: FontWeight.Bold
                        textStyle.color: Color.create(_reddit.accentColor)
                        rightMargin: 12.0
                    }

                    Label {
                        text: "💬 " + (_reddit.coverComments ? _reddit.coverComments : "0")
                        textStyle.fontSize: FontSize.XSmall
                        textStyle.color: Color.create("#AAAAAA")
                    }
                }
            }
        }
    ]
}