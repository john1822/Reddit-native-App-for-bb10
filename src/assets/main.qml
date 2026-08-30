import bb.cascades 1.2
import WebImageView 1.0

TabbedPane {
    id: rootTabbedPane
    showTabsOnActionBar: true

    onActiveTabChanged: {
        if (activeTab === subredditsTab && _reddit.subredditModel.size() === 0) {
            _reddit.loadSubreddit(_reddit.currentSubreddit);
        }
    }

    onCreationCompleted: {
        Application.setCover(activeCover);
        _reddit.loadHomeFeed();
    }

    // BlackBerry Q10 / Classic / Passport Physical QWERTY Keyboard Shortcuts
    keyListeners: [
        KeyListener {
            onKeyPressed: {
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
                } else if (k == 99 || k == 67) { // 'c' or 'C' -> Toggle Card / Compact
                    _reddit.toggleViewMode();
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
                } else if (k == 49 || k == 104 || k == 72) { // '1' or 'h' or 'H' -> Feeds (Home) Tab
                    rootTabbedPane.activeTab = feedsTab;
                } else if (k == 50 || k == 101 || k == 69) { // '2' or 'e' or 'E' -> Subreddits (Explore) Tab
                    rootTabbedPane.activeTab = subredditsTab;
                } else if (k == 51 || k == 102 || k == 70 || k == 47) { // '3' or 'f' or 'F' or '/' -> Search Tab
                    rootTabbedPane.activeTab = searchTab;
                } else if (k == 52 || k == 118 || k == 86) { // '4' or 'v' or 'V' -> Saved Tab
                    rootTabbedPane.activeTab = savedTab;
                } else if (k == 53 || k == 97 || k == 65) { // '5' or 'a' or 'A' -> About Tab
                    rootTabbedPane.activeTab = aboutTab;
                }
            }
        }
    ]

    // ==========================================
    // TAB 1: FEEDS (HOME & POPULAR WITH SORTING)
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
                ]                Container {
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
                                        }
                                        Label {
                                            text: " • u/" + (ListItemData.author ? ListItemData.author : "")
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: Color.create("#888888")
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

                attachedObjects: [
                    ComponentDefinition {
                        id: postDetailComponent
                        source: "PostDetailPage.qml"
                    }
                ]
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
                        dataModel: _reddit.subredditModel
                        horizontalAlignment: HorizontalAlignment.Fill
                        verticalAlignment: VerticalAlignment.Fill

                        onTriggered: {
                            var item = dataModel.data(indexPath);
                            _reddit.setActivePostFromMap(item);
                            var page = subPostDetailComponent.createObject();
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
    // TAB 3: SEARCH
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
                        dataModel: _reddit.searchModel
                        horizontalAlignment: HorizontalAlignment.Fill
                        verticalAlignment: VerticalAlignment.Fill

                        onTriggered: {
                            var item = dataModel.data(indexPath);
                            _reddit.setActivePostFromMap(item);
                            var page = searchPostDetailComponent.createObject();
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
                                        }
                                        Label {
                                            text: " • u/" + (ListItemData.author ? ListItemData.author : "")
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: Color.create("#888888")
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
                        dataModel: (savedPage.activeMode === "saved" ? _reddit.savedPostsModel : _reddit.recentPostsModel)
                        horizontalAlignment: HorizontalAlignment.Fill
                        verticalAlignment: VerticalAlignment.Fill

                        onTriggered: {
                            var item = dataModel.data(indexPath);
                            _reddit.setActivePostFromMap(item);
                            var page = savedPostDetailComponent.createObject();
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
                                        }
                                        Label {
                                            text: " • u/" + (ListItemData.author ? ListItemData.author : "")
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: Color.create("#888888")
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
    // TAB 5: ABOUT / SETTINGS / DATA SAVER / FILTERS
    // ==========================================
    Tab {
        id: aboutTab
        title: "About"
        imageSource: "asset:///icons/ic_info.png"

        Page {
            id: settingsPage
            actionBarAutoHideBehavior: ActionBarAutoHideBehavior.HideOnScroll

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

            titleBar: TitleBar {
                title: "Settings & About"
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
                        bottomMargin: 16.0
                    }

                    Divider {
                        bottomMargin: 12.0
                    }

                    // ==========================================
                    // THEME & ACCENT CUSTOMIZATION SETTINGS
                    // ==========================================
                    Container {
                        horizontalAlignment: HorizontalAlignment.Fill
                        background: Color.create(_reddit.surfaceColor)
                        topPadding: 12.0
                        bottomPadding: 12.0
                        leftPadding: 14.0
                        rightPadding: 14.0
                        bottomMargin: 14.0

                        Label {
                            text: "🎨 Theme & Accent Customizer"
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
                                        text: "🌫️ Deep Slate Gray"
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

                    // Content Filters & Blacklist Section
                    Container {
                        horizontalAlignment: HorizontalAlignment.Fill
                        background: Color.create(_reddit.surfaceColor)
                        topPadding: 12.0
                        bottomPadding: 12.0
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
                                layout: StackLayout {
                                    orientation: LayoutOrientation.LeftToRight
                                }
                                horizontalAlignment: HorizontalAlignment.Fill
                                bottomMargin: 6.0

                                TextField {
                                    id: keywordInputField
                                    hintText: "Enter keyword to block..."
                                    layoutProperties: StackLayoutProperties { spaceQuota: 1.0 }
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

                            // Dynamic Keyword Chips ScrollView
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
                                layout: StackLayout {
                                    orientation: LayoutOrientation.LeftToRight
                                }
                                horizontalAlignment: HorizontalAlignment.Fill
                                bottomMargin: 6.0

                                TextField {
                                    id: subBlacklistInputField
                                    hintText: "e.g. memes..."
                                    layoutProperties: StackLayoutProperties { spaceQuota: 1.0 }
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

                            // Dynamic Subreddit Blacklist Chips ScrollView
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
                    // STORAGE & CACHE CLEANER SETTINGS
                    // ==========================================
                    Container {
                        horizontalAlignment: HorizontalAlignment.Fill
                        background: Color.create(_reddit.surfaceColor)
                        topPadding: 12.0
                        bottomPadding: 12.0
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
                            layout: StackLayout {
                                orientation: LayoutOrientation.TopToBottom
                            }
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

                    // Data Saver Mode Setting
                    Container {
                        horizontalAlignment: HorizontalAlignment.Fill
                        background: Color.create(_reddit.surfaceColor)
                        topPadding: 12.0
                        bottomPadding: 12.0
                        leftPadding: 14.0
                        rightPadding: 14.0
                        bottomMargin: 12.0

                        Label {
                            text: "Data Saver Mode: " + (_reddit.dataSaver ? "⚡ ENABLED" : "OFF")
                            textStyle.fontWeight: FontWeight.Bold
                            textStyle.fontSize: FontSize.Medium
                            textStyle.color: _reddit.dataSaver ? Color.create("#00FF66") : Color.create("#AAAAAA")
                            bottomMargin: 4.0
                        }

                        Label {
                            text: "When enabled, feed thumbnail downloads are suppressed to save cellular data bandwidth."
                            textStyle.fontSize: FontSize.XSmall
                            textStyle.color: Color.create("#777777")
                            multiline: true
                            bottomMargin: 8.0
                        }

                        Button {
                            text: _reddit.dataSaver ? "Disable Data Saver" : "Enable Data Saver"
                            horizontalAlignment: HorizontalAlignment.Fill
                            onClicked: {
                                _reddit.toggleDataSaver();
                            }
                        }
                    }

                    // View Mode Switcher
                    Container {
                        horizontalAlignment: HorizontalAlignment.Fill
                        background: Color.create(_reddit.surfaceColor)
                        topPadding: 12.0
                        bottomPadding: 12.0
                        leftPadding: 14.0
                        rightPadding: 14.0
                        bottomMargin: 14.0

                        Label {
                            text: "Feed Layout: " + (_reddit.viewMode === "card" ? "🎴 Card View" : "📋 Compact View")
                            textStyle.fontWeight: FontWeight.Bold
                            textStyle.fontSize: FontSize.Medium
                            textStyle.color: Color.create(_reddit.accentColor)
                            bottomMargin: 8.0
                        }

                        Button {
                            text: "Switch to " + (_reddit.viewMode === "card" ? "Compact View" : "Card View")
                            horizontalAlignment: HorizontalAlignment.Fill
                            onClicked: {
                                _reddit.toggleViewMode();
                            }
                        }
                    }

                    Label {
                        text: "Keyboard Shortcuts (BlackBerry Q10):"
                        textStyle.fontWeight: FontWeight.Bold
                        textStyle.fontSize: FontSize.Small
                        textStyle.color: Color.create(_reddit.accentColor)
                        bottomMargin: 6.0
                    }

                    Label {
                        text: "• J / K : Scroll feed or comments down / up\n• Space / B : Page down / bottom\n• T : Jump to top\n• N / P : Jump next / prev root comment\n• S : Save post | R : Reload | C : Toggle view\n• 1-5 : Switch tabs\n• Video: Space/K (Play/Pause), M (Mute), J/L (Seek)"
                        textStyle.fontSize: FontSize.XSmall
                        textStyle.color: Color.create("#AAAAAA")
                        multiline: true
                        bottomMargin: 14.0
                    }
                }
            }
        }
    }

    attachedObjects: [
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