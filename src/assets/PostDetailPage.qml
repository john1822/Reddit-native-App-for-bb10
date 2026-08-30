import bb.cascades 1.2
import WebImageView 1.0

Page {
    id: postDetailPage
    property int currentCommentIndex: -1
    actionBarAutoHideBehavior: ActionBarAutoHideBehavior.HideOnScroll

    function pushPage(newPage) {
        if (!newPage) return;
        if (postDetailPage.parent && typeof postDetailPage.parent.push === "function") {
            postDetailPage.parent.push(newPage);
        } else if (postDetailPage.pane && typeof postDetailPage.pane.push === "function") {
            postDetailPage.pane.push(newPage);
        }
    }

    function openVideoPlayer() {
        var vidPage = videoPlayerComponent.createObject();
        if (!vidPage) return;
        vidPage.videoUrl = _reddit.activePost.videoUrl ? _reddit.activePost.videoUrl : _reddit.activePost.url;
        vidPage.videoTitle = _reddit.activePost.title ? _reddit.activePost.title : "Video";
        vidPage.subredditName = _reddit.activePost.subreddit ? _reddit.activePost.subreddit : "";
        pushPage(vidPage);
    }

    function openImageViewer() {
        var imgPage = imageViewerComponent.createObject();
        if (!imgPage) return;
        imgPage.imageUrl = _reddit.activePost.url ? _reddit.activePost.url : (_reddit.activePost.previewImage ? _reddit.activePost.previewImage : _reddit.activePost.thumbnail);
        imgPage.imageTitle = _reddit.activePost.title ? _reddit.activePost.title : "Image";
        pushPage(imgPage);
    }

    // Q10 Hardware Keyboard Navigation for Post Details & Comments
    keyListeners: [
        KeyListener {
            onKeyPressed: {
                if (event.key == 116 || event.key == 84) { // 't' or 'T' -> Top of Post
                    detailListView.scrollToPosition(ScrollPosition.Beginning, ScrollAnimation.Smooth);
                } else if (event.key == 98 || event.key == 66 || event.key == 32) { // 'b', 'B', Space -> Page Down
                    detailListView.scrollToPosition(ScrollPosition.Next, ScrollAnimation.Smooth);
                } else if (event.key == 106 || event.key == 74) { // 'j' or 'J' -> Scroll Down
                    detailListView.scrollToPosition(ScrollPosition.Next, ScrollAnimation.Smooth);
                } else if (event.key == 107 || event.key == 75) { // 'k' or 'K' -> Scroll Up
                    detailListView.scrollToPosition(ScrollPosition.Previous, ScrollAnimation.Smooth);
                }
            }
        }
    ]

    titleBar: TitleBar {
        id: detailTitleBar
        title: _reddit.activePost.subreddit ? (_reddit.activePost.subreddit.indexOf("r/") == 0 ? _reddit.activePost.subreddit : ("r/" + _reddit.activePost.subreddit)) : "Post Details"
        scrollBehavior: TitleBarScrollBehavior.NonSticky
    }

    actions: [
        ActionItem {
            title: _reddit.isActivePostSaved ? "★ Saved" : "☆ Save Post"
            imageSource: "asset:///icons/ic_saved.png"
            ActionBar.placement: ActionBarPlacement.OnBar
            onTriggered: {
                _reddit.toggleSavePost(_reddit.activePost);
            }
        },
        ActionItem {
            title: "Next Root ↓"
            imageSource: "asset:///icons/ic_feed.png"
            ActionBar.placement: ActionBarPlacement.OnBar
            enabled: (_reddit.commentsModel.size() > 1)
            onTriggered: {
                var nextIdx = _reddit.getNextRootCommentIndex(currentCommentIndex);
                if (nextIdx >= 1) {
                    currentCommentIndex = nextIdx;
                    detailListView.scrollToItem([nextIdx], ScrollAnimation.Smooth);
                } else {
                    currentCommentIndex = -1;
                    var wrapIdx = _reddit.getNextRootCommentIndex(0);
                    if (wrapIdx >= 1) {
                        currentCommentIndex = wrapIdx;
                        detailListView.scrollToItem([wrapIdx], ScrollAnimation.Smooth);
                    }
                }
            }
        },
        ActionItem {
            title: "Prev Root ↑"
            imageSource: "asset:///icons/ic_feed.png"
            ActionBar.placement: ActionBarPlacement.InOverflow
            enabled: (_reddit.commentsModel.size() > 1)
            onTriggered: {
                var prevIdx = _reddit.getPreviousRootCommentIndex(currentCommentIndex);
                if (prevIdx >= 1) {
                    currentCommentIndex = prevIdx;
                    detailListView.scrollToItem([prevIdx], ScrollAnimation.Smooth);
                }
            }
        },
        ActionItem {
            title: "Open Link"
            imageSource: "asset:///icons/ic_open_link.png"
            ActionBar.placement: ActionBarPlacement.InOverflow
            enabled: (_reddit.activePost.url && _reddit.activePost.url.length > 0)
            onTriggered: {
                _reddit.openBrowser(_reddit.activePost.url);
            }
        },
        ActionItem {
            title: "Reddit Web"
            imageSource: "asset:///icons/ic_browser.png"
            ActionBar.placement: ActionBarPlacement.InOverflow
            enabled: (_reddit.activePost.permalink && _reddit.activePost.permalink.length > 0)
            onTriggered: {
                _reddit.openBrowser(_reddit.activePost.permalink);
            }
        },
        ActionItem {
            title: "Share"
            imageSource: "asset:///icons/ic_share.png"
            ActionBar.placement: ActionBarPlacement.InOverflow
            onTriggered: {
                _reddit.shareUrl(_reddit.activePost.permalink ? _reddit.activePost.permalink : _reddit.activePost.url, _reddit.activePost.title);
            }
        },
        ActionItem {
            title: "Refresh Comments"
            imageSource: "asset:///icons/ic_reload.png"
            ActionBar.placement: ActionBarPlacement.InOverflow
            onTriggered: {
                if (_reddit.activePost.id) {
                    currentCommentIndex = -1;
                    _reddit.loadPost(_reddit.activePost.id);
                }
            }
        }
    ]

    Container {
        layout: DockLayout {}
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
        background: Color.create("#000000") // AMOLED pitch black

        ListView {
            id: detailListView
            scrollRole: ScrollRole.Main
            dataModel: _reddit.commentsModel
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill

            function itemType(data, indexPath) {
                if (indexPath && indexPath.length > 0 && indexPath[0] === 0) {
                    return "post";
                }
                return "comment";
            }

            onTriggered: {
                if (indexPath && indexPath.length > 0 && indexPath[0] > 0) {
                    currentCommentIndex = indexPath[0];
                    _reddit.toggleComment(indexPath[0]);
                }
            }

            listItemComponents: [
                // ==========================================
                // ITEM TYPE: POST (HEADER AT INDEX 0)
                // ==========================================
                ListItemComponent {
                    type: "post"
                    Container {
                        id: postItemRoot
                        horizontalAlignment: HorizontalAlignment.Fill
                        background: Color.create("#101010")
                        topPadding: 16.0
                        bottomPadding: 16.0
                        leftPadding: 16.0
                        rightPadding: 16.0

                        // Subreddit, Author, Timestamp Line
                        Container {
                            layout: StackLayout {
                                orientation: LayoutOrientation.LeftToRight
                            }
                            horizontalAlignment: HorizontalAlignment.Fill
                            bottomPadding: 6.0

                            Label {
                                text: ListItemData.subreddit ? (ListItemData.subreddit.indexOf("r/") === 0 ? ListItemData.subreddit : ("r/" + ListItemData.subreddit)) : ""
                                textStyle.fontWeight: FontWeight.Bold
                                textStyle.fontSize: FontSize.Small
                                textStyle.color: Color.create("#FF4500")
                            }

                            Label {
                                text: " • u/" + (ListItemData.author ? ListItemData.author : "")
                                textStyle.fontSize: FontSize.XSmall
                                textStyle.color: Color.create("#AAAAAA")
                            }

                            Label {
                                text: " • " + (ListItemData.createdAgo ? ListItemData.createdAgo : "")
                                textStyle.fontSize: FontSize.XSmall
                                textStyle.color: Color.create("#777777")
                            }
                        }

                        // Badges Row (Stickied, NSFW, Flair, Domain)
                        Container {
                            layout: StackLayout {
                                orientation: LayoutOrientation.LeftToRight
                            }
                            horizontalAlignment: HorizontalAlignment.Fill
                            bottomPadding: 8.0

                            // Stickied / Pinned Badge
                            Container {
                                visible: (ListItemData.isStickied === true)
                                background: Color.create("#008844")
                                leftPadding: 6.0
                                rightPadding: 6.0
                                topPadding: 2.0
                                bottomPadding: 2.0
                                rightMargin: 8.0

                                Label {
                                    text: "📌 PINNED"
                                    textStyle.fontSize: FontSize.XSmall
                                    textStyle.fontWeight: FontWeight.Bold
                                    textStyle.color: Color.White
                                }
                            }

                            // NSFW Badge
                            Container {
                                visible: (ListItemData.isNSFW === true)
                                background: Color.create("#CC2222")
                                leftPadding: 6.0
                                rightPadding: 6.0
                                topPadding: 2.0
                                bottomPadding: 2.0
                                rightMargin: 8.0

                                Label {
                                    text: "🔞 NSFW"
                                    textStyle.fontSize: FontSize.XSmall
                                    textStyle.fontWeight: FontWeight.Bold
                                    textStyle.color: Color.White
                                }
                            }

                            // Flair Badge
                            Container {
                                visible: (ListItemData.hasFlair === true)
                                background: Color.create("#2A2A2A")
                                leftPadding: 6.0
                                rightPadding: 6.0
                                topPadding: 2.0
                                bottomPadding: 2.0
                                rightMargin: 8.0

                                Label {
                                    text: ListItemData.flair ? ListItemData.flair : ""
                                    textStyle.fontSize: FontSize.XSmall
                                    textStyle.fontWeight: FontWeight.Bold
                                    textStyle.color: Color.create("#00CCFF")
                                }
                            }

                            // Domain Pill
                            Container {
                                visible: (ListItemData.hasDomain === true)
                                background: Color.create("#202020")
                                leftPadding: 6.0
                                rightPadding: 6.0
                                topPadding: 2.0
                                bottomPadding: 2.0

                                Label {
                                    text: "🌐 " + (ListItemData.domain ? ListItemData.domain : "")
                                    textStyle.fontSize: FontSize.XSmall
                                    textStyle.color: Color.create("#888888")
                                }
                            }
                        }

                        // Full Post Title
                        Label {
                            text: ListItemData.title ? ListItemData.title : ""
                            textStyle.fontSize: FontSize.Large
                            textStyle.fontWeight: FontWeight.Bold
                            textStyle.color: Color.White
                            multiline: true
                            horizontalAlignment: HorizontalAlignment.Fill
                            bottomMargin: 12.0
                        }

                        // Score and Comments Stats Pill
                        Container {
                            layout: StackLayout {
                                orientation: LayoutOrientation.LeftToRight
                            }
                            horizontalAlignment: HorizontalAlignment.Fill
                            bottomPadding: 12.0

                            Container {
                                background: Color.create("#222222")
                                leftPadding: 10.0
                                rightPadding: 10.0
                                topPadding: 4.0
                                bottomPadding: 4.0
                                rightMargin: 10.0

                                Label {
                                    text: "▲ " + (ListItemData.scoreString ? ListItemData.scoreString : "0")
                                    textStyle.fontSize: FontSize.Small
                                    textStyle.fontWeight: FontWeight.Bold
                                    textStyle.color: Color.create("#FF4500")
                                }
                            }

                            Container {
                                background: Color.create("#222222")
                                leftPadding: 10.0
                                rightPadding: 10.0
                                topPadding: 4.0
                                bottomPadding: 4.0

                                Label {
                                    text: "💬 " + (ListItemData.commentCountString ? ListItemData.commentCountString : "0") + " comments"
                                    textStyle.fontSize: FontSize.Small
                                    textStyle.color: Color.create("#CCCCCC")
                                }
                            }
                        }

                        // Thumbnail / Media Preview (Images & Videos)
                        Container {
                            visible: (ListItemData.isImagePost === true || ListItemData.isVideoPost === true)
                            horizontalAlignment: HorizontalAlignment.Center
                            bottomMargin: 12.0

                            Container {
                                layout: DockLayout {}
                                horizontalAlignment: HorizontalAlignment.Center

                                WebImageView {
                                    id: postPreviewImage
                                    url: ListItemData.previewImage ? ListItemData.previewImage : (ListItemData.thumbnail ? ListItemData.thumbnail : "")
                                    preferredHeight: 380.0
                                    scalingMethod: ScalingMethod.AspectFit
                                    horizontalAlignment: HorizontalAlignment.Center
                                }

                                // Video Play Icon Overlay
                                ImageView {
                                    visible: (ListItemData.isVideoPost === true)
                                    imageSource: "asset:///icons/ic_play.png"
                                    preferredWidth: 72.0
                                    preferredHeight: 72.0
                                    horizontalAlignment: HorizontalAlignment.Center
                                    verticalAlignment: VerticalAlignment.Center

                                    gestureHandlers: [
                                        TapHandler {
                                            onTapped: {
                                                postDetailPage.openVideoPlayer();
                                            }
                                        }
                                    ]
                                }
                            }

                            // Action Buttons Row (Play Video / View Image)
                            Container {
                                layout: StackLayout {
                                    orientation: LayoutOrientation.LeftToRight
                                }
                                horizontalAlignment: HorizontalAlignment.Center
                                topMargin: 8.0

                                Button {
                                    visible: (ListItemData.isVideoPost === true)
                                    text: "Play Video"
                                    onClicked: {
                                        postDetailPage.openVideoPlayer();
                                    }
                                }

                                Button {
                                    visible: (ListItemData.isImagePost === true && ListItemData.isVideoPost !== true)
                                    text: "View Full Image"
                                    onClicked: {
                                        postDetailPage.openImageViewer();
                                    }
                                }
                            }
                        }

                        // Post Spoiler Notice
                        Container {
                            visible: (ListItemData.hasSpoiler === true && ListItemData.showSpoiler !== true)
                            background: Color.create("#332200")
                            topPadding: 10.0
                            bottomPadding: 10.0
                            leftPadding: 14.0
                            rightPadding: 14.0
                            horizontalAlignment: HorizontalAlignment.Fill
                            bottomMargin: 12.0

                            Button {
                                text: "⚠️ Content Hidden (Spoiler / NSFW) - Tap to Reveal"
                                horizontalAlignment: HorizontalAlignment.Fill
                                onClicked: {
                                    _reddit.togglePostSpoiler();
                                }
                            }
                        }

                        // Post Selftext Body
                        Label {
                            visible: (ListItemData.selftext && ListItemData.selftext.length > 0 && (ListItemData.showSpoiler === true || !ListItemData.hasSpoiler))
                            text: ListItemData.selftext ? ListItemData.selftext : ""
                            textStyle.fontSize: FontSize.Medium
                            textStyle.color: Color.create("#E8E8E8")
                            multiline: true
                            horizontalAlignment: HorizontalAlignment.Fill
                            bottomMargin: 14.0
                        }

                        // Open Link Button
                        Button {
                            visible: (ListItemData.url && ListItemData.url.length > 0 && ListItemData.url.indexOf("http") == 0)
                            text: "Open Article / Media Link"
                            horizontalAlignment: HorizontalAlignment.Fill
                            onClicked: {
                                _reddit.openBrowser(ListItemData.url);
                            }
                            bottomMargin: 10.0
                        }

                        Divider {
                            topMargin: 8.0
                            bottomMargin: 8.0
                        }

                        // Comments Discussion Header
                        Container {
                            layout: StackLayout {
                                orientation: LayoutOrientation.LeftToRight
                            }
                            horizontalAlignment: HorizontalAlignment.Fill

                            Label {
                                text: "DISCUSSION"
                                textStyle.fontSize: FontSize.Small
                                textStyle.fontWeight: FontWeight.Bold
                                textStyle.color: Color.create("#FF4500")
                                verticalAlignment: VerticalAlignment.Center
                            }

                            ActivityIndicator {
                                visible: _reddit.isLoading
                                running: _reddit.isLoading
                                preferredWidth: 28.0
                                preferredHeight: 28.0
                                verticalAlignment: VerticalAlignment.Center
                                leftMargin: 10.0
                            }

                            Label {
                                visible: _reddit.isLoading
                                text: "Loading comments..."
                                textStyle.fontSize: FontSize.XSmall
                                textStyle.color: Color.create("#777777")
                                verticalAlignment: VerticalAlignment.Center
                                leftMargin: 8.0
                            }
                        }
                    }
                },

                // ==========================================
                // ITEM TYPE: COMMENT (ROWS AT INDEX >= 1)
                // ==========================================
                ListItemComponent {
                    type: "comment"
                    Container {
                        id: commentItemRoot
                        horizontalAlignment: HorizontalAlignment.Fill
                        background: ListItemData.isOp ? Color.create("#001122") : (ListItemData.isMod ? Color.create("#001A0E") : Color.create("#000000"))
                        topPadding: 8.0
                        bottomPadding: 8.0
                        leftPadding: 12.0 + (ListItemData.indent ? ListItemData.indent : 0.0)
                        rightPadding: 12.0

                        // Main Comment Container with Vertical Rainbow Depth Bar
                        Container {
                            layout: StackLayout {
                                orientation: LayoutOrientation.LeftToRight
                            }
                            horizontalAlignment: HorizontalAlignment.Fill

                            // Color-Coded Depth Indicator Line
                            Container {
                                preferredWidth: 3.0
                                background: Color.create(ListItemData.depthColor ? ListItemData.depthColor : "#3399FF")
                                verticalAlignment: VerticalAlignment.Fill
                                rightMargin: 8.0
                            }

                            // Comment Content Box
                            Container {
                                horizontalAlignment: HorizontalAlignment.Fill

                                // Comment Header: Author, OP/MOD Badge, Score, Time, Collapse Toggle
                                Container {
                                    layout: StackLayout {
                                        orientation: LayoutOrientation.LeftToRight
                                    }
                                    horizontalAlignment: HorizontalAlignment.Fill
                                    bottomPadding: 4.0

                                    // Author Name
                                    Label {
                                        text: ListItemData.author ? ListItemData.author : "[deleted]"
                                        textStyle.fontSize: FontSize.XSmall
                                        textStyle.fontWeight: FontWeight.Bold
                                        textStyle.color: ListItemData.isOp ? Color.create("#3399FF") : (ListItemData.isMod ? Color.create("#00CC66") : Color.create("#DDDDDD"))
                                    }

                                    // OP Badge
                                    Container {
                                        visible: (ListItemData.isOp === true)
                                        background: Color.create("#1A3A66")
                                        leftPadding: 4.0
                                        rightPadding: 4.0
                                        leftMargin: 6.0

                                        Label {
                                            text: "OP"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.fontWeight: FontWeight.Bold
                                            textStyle.color: Color.create("#3399FF")
                                        }
                                    }

                                    // MOD Badge
                                    Container {
                                        visible: (ListItemData.isMod === true)
                                        background: Color.create("#1A4D2E")
                                        leftPadding: 4.0
                                        rightPadding: 4.0
                                        leftMargin: 6.0

                                        Label {
                                            text: "MOD"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.fontWeight: FontWeight.Bold
                                            textStyle.color: Color.create("#00CC66")
                                        }
                                    }

                                    // Score
                                    Label {
                                        text: " • ▲ " + (ListItemData.scoreString ? ListItemData.scoreString : "0")
                                        textStyle.fontSize: FontSize.XSmall
                                        textStyle.color: Color.create("#888888")
                                    }

                                    // Time
                                    Label {
                                        text: " • " + (ListItemData.createdAgo ? ListItemData.createdAgo : "")
                                        textStyle.fontSize: FontSize.XSmall
                                        textStyle.color: Color.create("#666666")
                                    }

                                    // Collapse Indicator
                                    Label {
                                        text: (ListItemData.isCollapsed ? " [+] Expand" : " [-]")
                                        textStyle.fontSize: FontSize.XSmall
                                        textStyle.color: Color.create("#555555")
                                        leftMargin: 8.0
                                    }
                                }

                                // Expanded Comment Body Text
                                Label {
                                    visible: (!ListItemData.isCollapsed && (ListItemData.showSpoiler === true || !ListItemData.hasSpoiler))
                                    text: ListItemData.body ? ListItemData.body : ""
                                    textStyle.fontSize: FontSize.Small
                                    textStyle.color: Color.create("#D0D0D0")
                                    multiline: true
                                    horizontalAlignment: HorizontalAlignment.Fill
                                }

                                // Spoiler Notice Button in Comment
                                Container {
                                    visible: (!ListItemData.isCollapsed && ListItemData.hasSpoiler === true && ListItemData.showSpoiler !== true)
                                    topPadding: 4.0
                                    bottomPadding: 4.0

                                    Label {
                                        text: "⚠️ Spoiler hidden • Tap comment to reveal"
                                        textStyle.fontSize: FontSize.XSmall
                                        textStyle.color: Color.create("#FFAA00")
                                        textStyle.fontStyle: FontStyle.Italic
                                    }
                                }

                                // Collapsed Muted Notice
                                Label {
                                    visible: (ListItemData.isCollapsed === true)
                                    text: "Comment thread collapsed"
                                    textStyle.fontSize: FontSize.XSmall
                                    textStyle.fontStyle: FontStyle.Italic
                                    textStyle.color: Color.create("#666666")
                                }
                            }
                        }

                        Divider {
                            topMargin: 6.0
                            bottomMargin: 2.0
                        }
                    }
                }
            ]
        }
    }

    attachedObjects: [
        ComponentDefinition {
            id: imageViewerComponent
            source: "ImageViewerPage.qml"
        },
        ComponentDefinition {
            id: videoPlayerComponent
            source: "VideoPlayerPage.qml"
        }
    ]
}
