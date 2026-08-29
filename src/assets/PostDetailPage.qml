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

    titleBar: TitleBar {
        id: detailTitleBar
        title: _reddit.activePost.subreddit ? _reddit.activePost.subreddit : "Post Details"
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
            enabled: (_reddit.commentsModel.size() > 0)
            onTriggered: {
                var nextIdx = _reddit.getNextRootCommentIndex(currentCommentIndex);
                if (nextIdx >= 0) {
                    currentCommentIndex = nextIdx;
                    detailListView.scrollToItem([nextIdx], ScrollAnimation.Smooth);
                } else {
                    currentCommentIndex = -1;
                    var wrapIdx = _reddit.getNextRootCommentIndex(-1);
                    if (wrapIdx >= 0) {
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
            enabled: (_reddit.commentsModel.size() > 0)
            onTriggered: {
                var prevIdx = _reddit.getPreviousRootCommentIndex(currentCommentIndex);
                if (prevIdx >= 0) {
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

            onTriggered: {
                if (indexPath.length > 0) {
                    currentCommentIndex = indexPath[0];
                    _reddit.toggleComment(indexPath[0]);
                }
            }

            leadingVisual: Container {
                horizontalAlignment: HorizontalAlignment.Fill
                background: Color.create("#101010")
                topPadding: 16.0
                bottomPadding: 16.0
                leftPadding: 16.0
                rightPadding: 16.0

                // Subreddit, Author, Timestamp
                Container {
                    layout: StackLayout {
                        orientation: LayoutOrientation.LeftToRight
                    }
                    horizontalAlignment: HorizontalAlignment.Fill
                    bottomPadding: 6.0

                    Label {
                        text: _reddit.activePost.subreddit ? _reddit.activePost.subreddit : ""
                        textStyle.fontWeight: FontWeight.Bold
                        textStyle.fontSize: FontSize.Small
                        textStyle.color: Color.create("#FF4500")
                    }

                    Label {
                        text: " • u/" + (_reddit.activePost.author ? _reddit.activePost.author : "")
                        textStyle.fontSize: FontSize.XSmall
                        textStyle.color: Color.create("#AAAAAA")
                    }

                    Label {
                        text: " • " + (_reddit.activePost.createdAgo ? _reddit.activePost.createdAgo : "")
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
                        visible: (_reddit.activePost.isStickied === true)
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
                        visible: (_reddit.activePost.isNSFW === true)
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
                        visible: (_reddit.activePost.hasFlair === true)
                        background: Color.create("#2A2A2A")
                        leftPadding: 6.0
                        rightPadding: 6.0
                        topPadding: 2.0
                        bottomPadding: 2.0
                        rightMargin: 8.0

                        Label {
                            text: _reddit.activePost.flair ? _reddit.activePost.flair : ""
                            textStyle.fontSize: FontSize.XSmall
                            textStyle.fontWeight: FontWeight.Bold
                            textStyle.color: Color.create("#00CCFF")
                        }
                    }

                    // Domain Pill
                    Container {
                        visible: (_reddit.activePost.hasDomain === true)
                        background: Color.create("#202020")
                        leftPadding: 6.0
                        rightPadding: 6.0
                        topPadding: 2.0
                        bottomPadding: 2.0

                        Label {
                            text: "🌐 " + (_reddit.activePost.domain ? _reddit.activePost.domain : "")
                            textStyle.fontSize: FontSize.XSmall
                            textStyle.color: Color.create("#888888")
                        }
                    }
                }

                // Full Post Title
                Label {
                    text: _reddit.activePost.title ? _reddit.activePost.title : ""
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
                            text: "▲ " + (_reddit.activePost.scoreString ? _reddit.activePost.scoreString : "0")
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
                            text: "💬 " + (_reddit.activePost.commentCountString ? _reddit.activePost.commentCountString : "0") + " comments"
                            textStyle.fontSize: FontSize.Small
                            textStyle.color: Color.create("#CCCCCC")
                        }
                    }
                }

                // Thumbnail / Media Preview (Images & Videos)
                Container {
                    visible: (_reddit.activePost.isImagePost === true || _reddit.activePost.isVideoPost === true)
                    horizontalAlignment: HorizontalAlignment.Center
                    bottomMargin: 12.0

                    Container {
                        layout: DockLayout {}
                        horizontalAlignment: HorizontalAlignment.Center

                        WebImageView {
                            id: postPreviewImage
                            url: _reddit.activePost.previewImage ? _reddit.activePost.previewImage : (_reddit.activePost.thumbnail ? _reddit.activePost.thumbnail : "")
                            preferredHeight: 380.0
                            scalingMethod: ScalingMethod.AspectFit
                            horizontalAlignment: HorizontalAlignment.Center
                        }

                        // Video Play Icon Overlay
                        ImageView {
                            visible: (_reddit.activePost.isVideoPost === true)
                            imageSource: "asset:///icons/ic_play.png"
                            preferredWidth: 72.0
                            preferredHeight: 72.0
                            horizontalAlignment: HorizontalAlignment.Center
                            verticalAlignment: VerticalAlignment.Center

                            gestureHandlers: [
                                TapHandler {
                                    onTapped: {
                                        openVideoPlayer();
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
                            visible: (_reddit.activePost.isVideoPost === true)
                            text: "Play Video"
                            onClicked: {
                                openVideoPlayer();
                            }
                        }

                        Button {
                            visible: (_reddit.activePost.isImagePost === true && _reddit.activePost.isVideoPost !== true)
                            text: "View Full Image"
                            onClicked: {
                                openImageViewer();
                            }
                        }
                    }
                }

                // Post Spoiler Notice
                Container {
                    visible: (_reddit.activePost.hasSpoiler === true && _reddit.activePost.showSpoiler !== true)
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
                    visible: (_reddit.activePost.selftext && _reddit.activePost.selftext.length > 0 && (_reddit.activePost.showSpoiler === true || !_reddit.activePost.hasSpoiler))
                    text: _reddit.activePost.selftext ? _reddit.activePost.selftext : ""
                    textStyle.fontSize: FontSize.Medium
                    textStyle.color: Color.create("#E8E8E8")
                    multiline: true
                    horizontalAlignment: HorizontalAlignment.Fill
                    bottomMargin: 14.0
                }

                // Open Link Button
                Button {
                    visible: (_reddit.activePost.url && _reddit.activePost.url.length > 0 && !_reddit.activePost.url.indexOf("http") == 0)
                    text: "Open Article / Media Link"
                    horizontalAlignment: HorizontalAlignment.Fill
                    onClicked: {
                        _reddit.openBrowser(_reddit.activePost.url);
                    }
                    bottomMargin: 10.0
                }

                Divider {
                    topMargin: 8.0
                    bottomMargin: 8.0
                }

                // Comments Header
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
                }
            }

            listItemComponents: [
                ListItemComponent {
                    type: ""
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
