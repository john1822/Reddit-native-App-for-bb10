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

    // BlackBerry Q10 Physical QWERTY Keyboard Shortcuts
    keyListeners: [
        KeyListener {
            onKeyPressed: {
                if (event.key == 114 || event.key == 82) { // 'r' or 'R' -> Refresh
                    _reddit.setFeedSort(_reddit.currentFeedSort);
                } else if (event.key == 99 || event.key == 67) { // 'c' or 'C' -> Toggle Card / Compact
                    _reddit.toggleViewMode();
                } else if (event.key == 106 || event.key == 74) { // 'j' or 'J' -> Scroll Down
                    feedListView.scrollToPosition(ScrollPosition.Next, ScrollAnimation.Smooth);
                } else if (event.key == 107 || event.key == 75) { // 'k' or 'K' -> Scroll Up
                    feedListView.scrollToPosition(ScrollPosition.Previous, ScrollAnimation.Smooth);
                } else if (event.key == 116 || event.key == 84) { // 't' or 'T' -> Top of Feed
                    feedListView.scrollToPosition(ScrollPosition.Beginning, ScrollAnimation.Smooth);
                } else if (event.key == 98 || event.key == 66 || event.key == 32) { // 'b', 'B', or Space -> Page Down
                    feedListView.scrollToPosition(ScrollPosition.End, ScrollAnimation.Smooth);
                } else if (event.key == 49) { // '1' -> Feeds Tab
                    rootTabbedPane.activeTab = feedsTab;
                } else if (event.key == 50) { // '2' -> Subreddits Tab
                    rootTabbedPane.activeTab = subredditsTab;
                } else if (event.key == 51) { // '3' -> Search Tab
                    rootTabbedPane.activeTab = searchTab;
                } else if (event.key == 52) { // '4' -> Saved Tab
                    rootTabbedPane.activeTab = savedTab;
                } else if (event.key == 53) { // '5' -> About Tab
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
                ]

                Container {
                    layout: DockLayout {}
                    horizontalAlignment: HorizontalAlignment.Fill
                    verticalAlignment: VerticalAlignment.Fill
                    background: Color.create("#000000") // AMOLED Pure Black

                    ListView {
                        id: feedListView
                        scrollRole: ScrollRole.Main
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
                            background: Color.create("#000000")

                            // Loading Bar / Status Indicator
                            Container {
                                visible: _reddit.isLoading && !_reddit.isLoadingMore
                                horizontalAlignment: HorizontalAlignment.Fill
                                topPadding: 8.0
                                bottomPadding: 8.0
                                leftPadding: 16.0
                                rightPadding: 16.0
                                background: Color.create("#181818")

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
                                    background: Color.create("#0D0D0D")

                                    // Hot
                                    Container {
                                        background: (_reddit.currentFeedSort === "hot") ? Color.create("#272729") : Color.create("#161618")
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
                                            textStyle.color: (_reddit.currentFeedSort === "hot") ? Color.create("#FF4500") : Color.create("#D7DADC")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { _reddit.setFeedSort("hot"); } } ]
                                    }

                                    // New
                                    Container {
                                        background: (_reddit.currentFeedSort === "new") ? Color.create("#272729") : Color.create("#161618")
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
                                            textStyle.color: (_reddit.currentFeedSort === "new") ? Color.create("#FF4500") : Color.create("#D7DADC")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { _reddit.setFeedSort("new"); } } ]
                                    }

                                    // Top
                                    Container {
                                        background: (_reddit.currentFeedSort === "top") ? Color.create("#272729") : Color.create("#161618")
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
                                            textStyle.color: (_reddit.currentFeedSort === "top") ? Color.create("#FF4500") : Color.create("#D7DADC")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { _reddit.setFeedSort("top", "day"); } } ]
                                    }

                                    // Rising
                                    Container {
                                        background: (_reddit.currentFeedSort === "rising") ? Color.create("#272729") : Color.create("#161618")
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
                                            textStyle.color: (_reddit.currentFeedSort === "rising") ? Color.create("#FF4500") : Color.create("#D7DADC")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { _reddit.setFeedSort("rising"); } } ]
                                    }

                                    // Popular
                                    Container {
                                        background: Color.create("#161618")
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
                                    background: Color.create("#000000")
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
                                            textStyle.color: Color.create("#FF4500")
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

                                    // Badges Row (Video, Stickied, NSFW, Flair, Domain)
                                    Container {
                                        layout: StackLayout {
                                            orientation: LayoutOrientation.LeftToRight
                                        }
                                        horizontalAlignment: HorizontalAlignment.Fill
                                        bottomPadding: 4.0

                                        // Video Badge
                                        Container {
                                            visible: (ListItemData.isVideoPost === true)
                                            background: Color.create("#FF4500")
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
                                            background: Color.create("#18181A")
                                            leftPadding: 8.0
                                            rightPadding: 8.0
                                            topPadding: 3.0
                                            bottomPadding: 3.0
                                            rightMargin: 8.0

                                            Label {
                                                text: "▲ " + (ListItemData.scoreString ? ListItemData.scoreString : "0")
                                                textStyle.fontSize: FontSize.XSmall
                                                textStyle.fontWeight: FontWeight.Bold
                                                textStyle.color: Color.create("#FF4500")
                                            }
                                        }

                                        Container {
                                            background: Color.create("#18181A")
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
                    background: Color.create("#000000") // AMOLED Black

                    // Subreddit Posts List
                    ListView {
                        id: subListView
                        scrollRole: ScrollRole.Main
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
                            background: Color.create("#000000")

                            // 1. Sleek Subreddit Community Banner
                            Container {
                                horizontalAlignment: HorizontalAlignment.Fill
                                background: Color.create("#0D0D0E")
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
                                    background: Color.create("#FF4500")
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
                                    background: Color.create("#1E1E20")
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
                                background: Color.create("#050505")
                                topPadding: 4.0
                                bottomPadding: 4.0
                                leftPadding: 10.0
                                rightPadding: 10.0

                                Container {
                                    layout: StackLayout {
                                        orientation: LayoutOrientation.LeftToRight
                                    }
                                    horizontalAlignment: HorizontalAlignment.Fill
                                    background: Color.create("#161618")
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
                                        background: Color.create("#FF4500")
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
                                    background: Color.create("#0A0A0B")

                                    // Hot Sort Chip
                                    Container {
                                        background: (_reddit.currentSubSort === "hot") ? Color.create("#272729") : Color.create("#161618")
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
                                            textStyle.color: (_reddit.currentSubSort === "hot") ? Color.create("#FF4500") : Color.create("#D7DADC")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { _reddit.setSubredditSort("hot"); } } ]
                                    }

                                    // New Sort Chip
                                    Container {
                                        background: (_reddit.currentSubSort === "new") ? Color.create("#272729") : Color.create("#161618")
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
                                            textStyle.color: (_reddit.currentSubSort === "new") ? Color.create("#FF4500") : Color.create("#D7DADC")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { _reddit.setSubredditSort("new"); } } ]
                                    }

                                    // Top Sort Chip
                                    Container {
                                        background: (_reddit.currentSubSort === "top") ? Color.create("#272729") : Color.create("#161618")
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
                                            textStyle.color: (_reddit.currentSubSort === "top") ? Color.create("#FF4500") : Color.create("#D7DADC")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { _reddit.setSubredditSort("top", "day"); } } ]
                                    }

                                    // Rising Sort Chip
                                    Container {
                                        background: (_reddit.currentSubSort === "rising") ? Color.create("#272729") : Color.create("#161618")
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
                                            textStyle.color: (_reddit.currentSubSort === "rising") ? Color.create("#FF4500") : Color.create("#D7DADC")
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

                                    // Quick Subreddits
                                    Container {
                                        background: (_reddit.currentSubreddit === "gadgets") ? Color.create("#272729") : Color.create("#141416")
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 4.0
                                        verticalAlignment: VerticalAlignment.Center
                                        Label {
                                            text: "r/gadgets"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: (_reddit.currentSubreddit === "gadgets") ? Color.create("#FF4500") : Color.create("#A0A0A0")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { subInputField.text = "gadgets"; _reddit.loadSubreddit("gadgets"); } } ]
                                    }
                                    Container {
                                        background: (_reddit.currentSubreddit === "programming") ? Color.create("#272729") : Color.create("#141416")
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 4.0
                                        verticalAlignment: VerticalAlignment.Center
                                        Label {
                                            text: "r/programming"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: (_reddit.currentSubreddit === "programming") ? Color.create("#FF4500") : Color.create("#A0A0A0")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { subInputField.text = "programming"; _reddit.loadSubreddit("programming"); } } ]
                                    }
                                    Container {
                                        background: (_reddit.currentSubreddit === "todayilearned") ? Color.create("#272729") : Color.create("#141416")
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 4.0
                                        verticalAlignment: VerticalAlignment.Center
                                        Label {
                                            text: "r/todayilearned"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: (_reddit.currentSubreddit === "todayilearned") ? Color.create("#FF4500") : Color.create("#A0A0A0")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { subInputField.text = "todayilearned"; _reddit.loadSubreddit("todayilearned"); } } ]
                                    }
                                    Container {
                                        background: (_reddit.currentSubreddit === "askreddit") ? Color.create("#272729") : Color.create("#141416")
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 4.0
                                        verticalAlignment: VerticalAlignment.Center
                                        Label {
                                            text: "r/askreddit"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: (_reddit.currentSubreddit === "askreddit") ? Color.create("#FF4500") : Color.create("#A0A0A0")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { subInputField.text = "askreddit"; _reddit.loadSubreddit("askreddit"); } } ]
                                    }
                                    Container {
                                        background: (_reddit.currentSubreddit === "news") ? Color.create("#272729") : Color.create("#141416")
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 4.0
                                        verticalAlignment: VerticalAlignment.Center
                                        Label {
                                            text: "r/news"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: (_reddit.currentSubreddit === "news") ? Color.create("#FF4500") : Color.create("#A0A0A0")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { subInputField.text = "news"; _reddit.loadSubreddit("news"); } } ]
                                    }
                                    Container {
                                        background: (_reddit.currentSubreddit === "science") ? Color.create("#272729") : Color.create("#141416")
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 4.0
                                        verticalAlignment: VerticalAlignment.Center
                                        Label {
                                            text: "r/science"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: (_reddit.currentSubreddit === "science") ? Color.create("#FF4500") : Color.create("#A0A0A0")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { subInputField.text = "science"; _reddit.loadSubreddit("science"); } } ]
                                    }
                                    Container {
                                        background: (_reddit.currentSubreddit === "gaming") ? Color.create("#272729") : Color.create("#141416")
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 4.0
                                        verticalAlignment: VerticalAlignment.Center
                                        Label {
                                            text: "r/gaming"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: (_reddit.currentSubreddit === "gaming") ? Color.create("#FF4500") : Color.create("#A0A0A0")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { subInputField.text = "gaming"; _reddit.loadSubreddit("gaming"); } } ]
                                    }
                                    Container {
                                        background: (_reddit.currentSubreddit === "worldnews") ? Color.create("#272729") : Color.create("#141416")
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 4.0
                                        verticalAlignment: VerticalAlignment.Center
                                        Label {
                                            text: "r/worldnews"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: (_reddit.currentSubreddit === "worldnews") ? Color.create("#FF4500") : Color.create("#A0A0A0")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { subInputField.text = "worldnews"; _reddit.loadSubreddit("worldnews"); } } ]
                                    }
                                    Container {
                                        background: (_reddit.currentSubreddit === "books") ? Color.create("#272729") : Color.create("#141416")
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 4.0
                                        verticalAlignment: VerticalAlignment.Center
                                        Label {
                                            text: "r/books"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: (_reddit.currentSubreddit === "books") ? Color.create("#FF4500") : Color.create("#A0A0A0")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { subInputField.text = "books"; _reddit.loadSubreddit("books"); } } ]
                                    }
                                    Container {
                                        background: (_reddit.currentSubreddit === "movies") ? Color.create("#272729") : Color.create("#141416")
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        verticalAlignment: VerticalAlignment.Center
                                        Label {
                                            text: "r/movies"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: (_reddit.currentSubreddit === "movies") ? Color.create("#FF4500") : Color.create("#A0A0A0")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { subInputField.text = "movies"; _reddit.loadSubreddit("movies"); } } ]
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
                                background: Color.create("#181818")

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
                                    background: Color.create("#000000")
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
                                            textStyle.color: Color.create("#A5A4A4")
                                        }
                                        Label {
                                            text: " • " + (ListItemData.createdAgo ? ListItemData.createdAgo : "")
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.color: Color.create("#717172")
                                        }
                                    }

                                    // Badges Row (Video, Stickied, NSFW, Flair, Domain)
                                    Container {
                                        layout: StackLayout {
                                            orientation: LayoutOrientation.LeftToRight
                                        }
                                        horizontalAlignment: HorizontalAlignment.Fill
                                        bottomPadding: 4.0

                                        // Video Badge
                                        Container {
                                            visible: (ListItemData.isVideoPost === true)
                                            background: Color.create("#FF4500")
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
                                            background: Color.create("#18181A")
                                            leftPadding: 8.0
                                            rightPadding: 8.0
                                            topPadding: 3.0
                                            bottomPadding: 3.0
                                            rightMargin: 8.0

                                            Label {
                                                text: "▲ " + (ListItemData.scoreString ? ListItemData.scoreString : "0")
                                                textStyle.fontSize: FontSize.XSmall
                                                textStyle.fontWeight: FontWeight.Bold
                                                textStyle.color: Color.create("#FF4500")
                                            }
                                        }

                                        Container {
                                            background: Color.create("#18181A")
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
                    background: Color.create("#000000") // AMOLED Black

                    ListView {
                        id: searchListView
                        scrollRole: ScrollRole.Main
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
                            background: Color.create("#050505")
                            topPadding: 8.0
                            bottomPadding: 8.0
                            leftPadding: 10.0
                            rightPadding: 10.0

                            Container {
                                layout: StackLayout {
                                    orientation: LayoutOrientation.LeftToRight
                                }
                                horizontalAlignment: HorizontalAlignment.Fill
                                background: Color.create("#161618")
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
                                    hintText: "Search posts, topics, discussions..."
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
                                    background: Color.create("#FF4500")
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
                        }

                        listItemComponents: [
                            ListItemComponent {
                                type: ""
                                Container {
                                    id: itemRoot
                                    horizontalAlignment: HorizontalAlignment.Fill
                                    background: Color.create("#000000")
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
                                            textStyle.color: Color.create("#FF4500")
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
                                            background: Color.create("#18181A")
                                            leftPadding: 8.0
                                            rightPadding: 8.0
                                            topPadding: 3.0
                                            bottomPadding: 3.0
                                            rightMargin: 8.0

                                            Label {
                                                text: "▲ " + (ListItemData.scoreString ? ListItemData.scoreString : "0")
                                                textStyle.fontSize: FontSize.XSmall
                                                textStyle.fontWeight: FontWeight.Bold
                                                textStyle.color: Color.create("#FF4500")
                                            }
                                        }

                                        Container {
                                            background: Color.create("#18181A")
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
                        id: searchPostDetailComponent
                        source: "PostDetailPage.qml"
                    }
                ]
            }
        }
    }

    // ==========================================
    // TAB 4: SAVED POSTS (OFFLINE BOOKMARKS)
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
                actionBarAutoHideBehavior: ActionBarAutoHideBehavior.HideOnScroll

                titleBar: TitleBar {
                    title: "Offline Saved Posts"
                    scrollBehavior: TitleBarScrollBehavior.NonSticky
                }

                actions: [
                    ActionItem {
                        title: "Reload Saved"
                        imageSource: "asset:///icons/ic_reload.png"
                        ActionBar.placement: ActionBarPlacement.OnBar
                        onTriggered: {
                            _reddit.loadSavedPosts();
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
                    background: Color.create("#000000") // AMOLED Black

                    // Saved Posts List
                    ListView {
                        id: savedListView
                        scrollRole: ScrollRole.Main
                        property string currentViewMode: _reddit.viewMode
                        property bool isDataSaver: _reddit.dataSaver
                        dataModel: _reddit.savedPostsModel
                        horizontalAlignment: HorizontalAlignment.Fill
                        verticalAlignment: VerticalAlignment.Fill

                        onTriggered: {
                            var item = dataModel.data(indexPath);
                            _reddit.setActivePostFromMap(item);
                            var page = savedPostDetailComponent.createObject();
                            savedNavPane.push(page);
                        }

                        leadingVisual: Container {
                            visible: _reddit.savedPostsModel.size() === 0
                            horizontalAlignment: HorizontalAlignment.Center
                            verticalAlignment: VerticalAlignment.Center
                            topPadding: 40.0
                            leftPadding: 20.0
                            rightPadding: 20.0

                            Label {
                                text: "No Saved Posts"
                                textStyle.fontSize: FontSize.Large
                                textStyle.fontWeight: FontWeight.Bold
                                textStyle.color: Color.create("#AAAAAA")
                                horizontalAlignment: HorizontalAlignment.Center
                                bottomMargin: 8.0
                            }

                            Label {
                                text: "Tap the Save button on any post to bookmark it for offline reading."
                                textStyle.fontSize: FontSize.Small
                                textStyle.color: Color.create("#666666")
                                multiline: true
                                horizontalAlignment: HorizontalAlignment.Center
                            }
                        }

                        listItemComponents: [
                            ListItemComponent {
                                type: ""
                                Container {
                                    id: itemRoot
                                    horizontalAlignment: HorizontalAlignment.Fill
                                    background: Color.create("#000000")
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
                                            textStyle.color: Color.create("#FF4500")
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
                                            background: Color.create("#18181A")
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
                                            background: Color.create("#18181A")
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
    // TAB 5: ABOUT / SETTINGS / DATA SAVER
    // ==========================================
    Tab {
        id: aboutTab
        title: "About"
        imageSource: "asset:///icons/ic_info.png"

        Page {
            actionBarAutoHideBehavior: ActionBarAutoHideBehavior.HideOnScroll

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
                    background: Color.create("#000000") // AMOLED Black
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

                    // Data Saver Mode Setting
                    Container {
                        horizontalAlignment: HorizontalAlignment.Fill
                        background: Color.create("#111111")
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
                        background: Color.create("#111111")
                        topPadding: 12.0
                        bottomPadding: 12.0
                        leftPadding: 14.0
                        rightPadding: 14.0
                        bottomMargin: 14.0

                        Label {
                            text: "Feed Layout: " + (_reddit.viewMode === "card" ? "🎴 Card View" : "📋 Compact View")
                            textStyle.fontWeight: FontWeight.Bold
                            textStyle.fontSize: FontSize.Medium
                            textStyle.color: Color.create("#FF4500")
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
                        textStyle.color: Color.create("#FF4500")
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
        SceneCover {
            id: activeCover
            content: Container {
                background: Color.create("#000000")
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
                        textStyle.color: Color.create("#FF4500")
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
                        textStyle.color: Color.create("#FF4500")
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