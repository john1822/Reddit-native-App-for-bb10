import bb.cascades 1.2
import WebImageView 1.0

Page {
    id: postDetailPage
    property int currentCommentIndex: -1
    actionBarAutoHideBehavior: ActionBarAutoHideBehavior.HideOnScroll

    function getActiveNavPane() {
        if (typeof postDetailPage !== "undefined" && postDetailPage.navigationPane) return postDetailPage.navigationPane;
        if (typeof postDetailPage !== "undefined" && postDetailPage.pane) return postDetailPage.pane;
        if (typeof rootTabbedPane !== "undefined") {
            if (rootTabbedPane.activeTab === feedsTab && typeof feedNavPane !== "undefined") return feedNavPane;
            if (rootTabbedPane.activeTab === subredditsTab && typeof subNavPane !== "undefined") return subNavPane;
            if (typeof notificationsTab !== "undefined" && rootTabbedPane.activeTab === notificationsTab && typeof notifNavPane !== "undefined") return notifNavPane;
            if (typeof chatTab !== "undefined" && rootTabbedPane.activeTab === chatTab && typeof chatNavPane !== "undefined") return chatNavPane;
            if (rootTabbedPane.activeTab === searchTab && typeof searchNavPane !== "undefined") return searchNavPane;
            if (rootTabbedPane.activeTab === savedTab && typeof savedNavPane !== "undefined") return savedNavPane;
            if (typeof settingsTab !== "undefined" && rootTabbedPane.activeTab === settingsTab && typeof settingsNavPane !== "undefined") return settingsNavPane;
            if (typeof aboutTab !== "undefined" && rootTabbedPane.activeTab === aboutTab && typeof aboutNavPane !== "undefined") return aboutNavPane;
        }
        if (typeof feedNavPane !== "undefined") return feedNavPane;
        return null;
    }

    function pushPage(newPage) {
        if (!newPage) return;
        var nav = getActiveNavPane();
        if (nav && typeof nav.push === "function") {
            nav.push(newPage);
        } else if (postDetailPage.parent && typeof postDetailPage.parent.push === "function") {
            postDetailPage.parent.push(newPage);
        }
    }

    function openSubreddit(subName) {
        if (!subName || subName.length === 0) return;
        var clean = subName.trim();
        if (clean.indexOf("r/") === 0) clean = clean.substring(2);
        _reddit.loadSubreddit(clean);
        if (typeof rootTabbedPane !== "undefined" && typeof subredditsTab !== "undefined") {
            rootTabbedPane.activeTab = subredditsTab;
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

    function openImageViewer(initialIdx) {
        var imgPage = imageViewerComponent.createObject();
        if (!imgPage) return;
        if (_reddit.activePost.isGallery === true && _reddit.activePost.galleryImages && _reddit.activePost.galleryImages.length > 0) {
            imgPage.imageList = _reddit.activePost.galleryImages;
            imgPage.currentIndex = (typeof initialIdx === "number" ? initialIdx : 0);
        } else {
            var singleUrl = _reddit.activePost.url ? _reddit.activePost.url : (_reddit.activePost.previewImage ? _reddit.activePost.previewImage : _reddit.activePost.thumbnail);
            imgPage.imageList = [ singleUrl ];
            imgPage.currentIndex = 0;
        }
        imgPage.imageTitle = _reddit.activePost.title ? _reddit.activePost.title : "Image";
        pushPage(imgPage);
    }

    function openUserProfile(username) {
        if (!username || username.length === 0) return;
        var clean = username.trim();
        if (clean.indexOf("u/") === 0) clean = clean.substring(2);
        _reddit.loadUserProfile(clean);
        if (typeof userProfileComponent !== "undefined" && userProfileComponent) {
            var userPage = userProfileComponent.createObject();
            if (userPage) {
                pushPage(userPage);
            }
        }
    }

    // Q10 / Classic / Passport Hardware Keyboard Navigation for Post Details & Comments
    keyListeners: [
        KeyListener {
            onKeyPressed: {
                if (_reddit.isInputFocused) return;

                var k = event.key;
                if (k == 116 || k == 84) { // 't' or 'T' -> Top of Post
                    detailListView.scrollToPosition(ScrollPosition.Beginning, ScrollAnimation.Smooth);
                } else if (k == 98 || k == 66 || k == 32) { // 'b', 'B', Space -> Page Down
                    detailListView.scrollToPosition(ScrollPosition.Next, ScrollAnimation.Smooth);
                } else if (k == 106 || k == 74) { // 'j' or 'J' -> Scroll Down
                    detailListView.scrollToPosition(ScrollPosition.Next, ScrollAnimation.Smooth);
                } else if (k == 107 || k == 75) { // 'k' or 'K' -> Scroll Up
                    detailListView.scrollToPosition(ScrollPosition.Previous, ScrollAnimation.Smooth);
                } else if (k == 99 || k == 67) { // 'c' or 'C' -> Jump to Comments
                    if (_reddit.commentsModel.size() > 1) {
                        detailListView.scrollToItem([1], ScrollAnimation.Smooth);
                    }
                } else if (k == 110 || k == 78) { // 'n' or 'N' -> Next Root Comment
                    var nextIdx = _reddit.getNextRootCommentIndex(currentCommentIndex);
                    if (nextIdx >= 1) {
                        currentCommentIndex = nextIdx;
                        detailListView.scrollToItem([nextIdx], ScrollAnimation.Smooth);
                    } else {
                        var wrapIdx = _reddit.getNextRootCommentIndex(0);
                        if (wrapIdx >= 1) {
                            currentCommentIndex = wrapIdx;
                            detailListView.scrollToItem([wrapIdx], ScrollAnimation.Smooth);
                        }
                    }
                } else if (k == 112 || k == 80) { // 'p' or 'P' -> Previous Root Comment
                    var prevIdx = _reddit.getPreviousRootCommentIndex(currentCommentIndex);
                    if (prevIdx >= 1) {
                        currentCommentIndex = prevIdx;
                        detailListView.scrollToItem([prevIdx], ScrollAnimation.Smooth);
                    }
                } else if (k == 115 || k == 83) { // 's' or 'S' -> Save Post
                    _reddit.toggleSavePost(_reddit.activePost);
                } else if (k == 114 || k == 82) { // 'r' or 'R' -> Refresh
                    if (_reddit.activePost.id) {
                        currentCommentIndex = -1;
                        _reddit.loadPost(_reddit.activePost.id);
                    }
                } else if (k == 111 || k == 79) { // 'o' or 'O' -> Open Link
                    if (_reddit.activePost.url) _reddit.openBrowser(_reddit.activePost.url);
                } else if (k == 119 || k == 87) { // 'w' or 'W' -> Open Reddit Web
                    if (_reddit.activePost.permalink) _reddit.openBrowser(_reddit.activePost.permalink);
                } else if (k == 118 || k == 86 || k == 103 || k == 71) { // 'v' / 'V' / 'g' / 'G' -> Open Media / Gallery
                    if (_reddit.activePost.isGallery === true) {
                        postDetailPage.openImageViewer(0);
                    } else if (_reddit.activePost.isVideoPost === true) {
                        postDetailPage.openVideoPlayer();
                    } else if (_reddit.activePost.isImagePost === true) {
                        postDetailPage.openImageViewer(0);
                    }
                } else if (k == 49) { // '1' -> Sort Best
                    _reddit.loadCommentsWithSort("confidence");
                } else if (k == 50) { // '2' -> Sort Top
                    _reddit.loadCommentsWithSort("top");
                } else if (k == 51) { // '3' -> Sort New
                    _reddit.loadCommentsWithSort("new");
                } else if (k == 52) { // '4' -> Sort Controversial
                    _reddit.loadCommentsWithSort("controversial");
                } else if (k == 53) { // '5' -> Sort Q&A
                    _reddit.loadCommentsWithSort("qa");
                } else if (k == 54) { // '6' -> Sort Old
                    _reddit.loadCommentsWithSort("old");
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
        background: Color.create(_reddit.backgroundColor)

        ListView {
            id: detailListView
            scrollRole: ScrollRole.Main
            property string themeAccent: _reddit.accentColor
            property string themeBackground: _reddit.backgroundColor
            property string themeSurface: _reddit.surfaceColor
            property string themeCardBackground: _reddit.cardBackgroundColor
            property bool isLoading: _reddit.isLoading
            property string currentCommentSort: _reddit.commentSort
            property int commentCount: _reddit.commentsModel.size()
            function loadCommentsWithSort(sort) {
                _reddit.loadCommentsWithSort(sort);
            }
            function togglePostSpoiler() {
                _reddit.togglePostSpoiler();
            }
            function openBrowser(url) {
                _reddit.openBrowser(url);
            }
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
                        property int galleryIndex: 0
                        horizontalAlignment: HorizontalAlignment.Fill
                        background: Color.create(postItemRoot.ListItem.view.themeSurface)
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
                                textStyle.color: Color.create(postItemRoot.ListItem.view.themeAccent)
                                gestureHandlers: [
                                    TapHandler {
                                        onTapped: {
                                            postDetailPage.openSubreddit(ListItemData.subreddit);
                                        }
                                    }
                                ]
                            }

                            Label {
                                text: " • u/" + (ListItemData.author ? ListItemData.author : "")
                                textStyle.fontSize: FontSize.XSmall
                                textStyle.color: Color.create(postItemRoot.ListItem.view.themeAccent)
                                textStyle.fontWeight: FontWeight.Bold
                                gestureHandlers: [
                                    TapHandler {
                                        onTapped: {
                                            postDetailPage.openUserProfile(ListItemData.author);
                                        }
                                    }
                                ]
                            }

                            Label {
                                text: " • " + (ListItemData.createdAgo ? ListItemData.createdAgo : "")
                                textStyle.fontSize: FontSize.XSmall
                                textStyle.color: Color.create("#777777")
                            }
                        }

                        // Badges Row (Gallery, Stickied, NSFW, Flair, Domain)
                        Container {
                            layout: StackLayout {
                                orientation: LayoutOrientation.LeftToRight
                            }
                            horizontalAlignment: HorizontalAlignment.Fill
                            bottomPadding: 8.0

                            // Gallery Badge
                            Container {
                                visible: (ListItemData.isGallery === true)
                                background: Color.create("#7B1FA2")
                                leftPadding: 6.0
                                rightPadding: 6.0
                                topPadding: 2.0
                                bottomPadding: 2.0
                                rightMargin: 8.0

                                Label {
                                    text: "🖼️ " + (ListItemData.galleryCount ? ListItemData.galleryCount : "") + " PHOTOS"
                                    textStyle.fontSize: FontSize.XSmall
                                    textStyle.fontWeight: FontWeight.Bold
                                    textStyle.color: Color.White
                                }
                            }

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

                        // ==========================================
                        // GALLERY CAROUSEL (FOR MULTI-IMAGE POSTS > 1)
                        // ==========================================
                        Container {
                            visible: (ListItemData.isGallery === true && ListItemData.galleryImages && ListItemData.galleryImages.length > 1)
                            horizontalAlignment: HorizontalAlignment.Center
                            bottomMargin: 12.0

                            Container {
                                layout: DockLayout {}
                                horizontalAlignment: HorizontalAlignment.Center

                                WebImageView {
                                    url: (ListItemData.galleryImages && ListItemData.galleryImages.length > postItemRoot.galleryIndex) ? ListItemData.galleryImages[postItemRoot.galleryIndex] : (ListItemData.previewImage ? ListItemData.previewImage : "")
                                    preferredHeight: 380.0
                                    scalingMethod: ScalingMethod.AspectFit
                                    horizontalAlignment: HorizontalAlignment.Center
                                }

                                // Photo X of Y Badge
                                Container {
                                    horizontalAlignment: HorizontalAlignment.Right
                                    verticalAlignment: VerticalAlignment.Top
                                    topMargin: 8.0
                                    rightMargin: 8.0
                                    background: Color.create("#CC000000")
                                    topPadding: 4.0
                                    bottomPadding: 4.0
                                    leftPadding: 8.0
                                    rightPadding: 8.0

                                    Label {
                                        text: (postItemRoot.galleryIndex + 1) + " / " + (ListItemData.galleryImages ? ListItemData.galleryImages.length : "1")
                                        textStyle.fontSize: FontSize.XSmall
                                        textStyle.fontWeight: FontWeight.Bold
                                        textStyle.color: Color.White
                                    }
                                }

                                // Full screen tap gesture on image
                                gestureHandlers: [
                                    TapHandler {
                                        onTapped: {
                                            postDetailPage.openImageViewer(postItemRoot.galleryIndex);
                                        }
                                    }
                                ]
                            }

                            // Carousel Controls (Prev, Full Screen, Next)
                            Container {
                                layout: StackLayout {
                                    orientation: LayoutOrientation.LeftToRight
                                }
                                horizontalAlignment: HorizontalAlignment.Center
                                topMargin: 8.0

                                Button {
                                    text: "◀ Prev"
                                    enabled: (postItemRoot.galleryIndex > 0)
                                    onClicked: {
                                        if (postItemRoot.galleryIndex > 0) {
                                            postItemRoot.galleryIndex = postItemRoot.galleryIndex - 1;
                                        }
                                    }
                                }

                                Button {
                                    text: "🔍 Full Gallery"
                                    onClicked: {
                                        postDetailPage.openImageViewer(postItemRoot.galleryIndex);
                                    }
                                }

                                Button {
                                    text: "Next ▶"
                                    enabled: (ListItemData.galleryImages && postItemRoot.galleryIndex < (ListItemData.galleryImages.length - 1))
                                    onClicked: {
                                        if (ListItemData.galleryImages && postItemRoot.galleryIndex < (ListItemData.galleryImages.length - 1)) {
                                            postItemRoot.galleryIndex = postItemRoot.galleryIndex + 1;
                                        }
                                    }
                                }
                            }
                        }

                        // ==========================================
                        // SINGLE IMAGE / VIDEO PREVIEW (NON-GALLERY OR SINGLE IMAGE)
                        // ==========================================
                        Container {
                            visible: (!ListItemData.galleryImages || ListItemData.galleryImages.length <= 1) && (ListItemData.isImagePost === true || ListItemData.isVideoPost === true || (ListItemData.previewImage && ListItemData.previewImage.length > 0) || (ListItemData.url && (ListItemData.url.indexOf("i.redd.it") !== -1 || ListItemData.url.indexOf("imgur.com") !== -1 || ListItemData.url.indexOf(".jpg") !== -1 || ListItemData.url.indexOf(".png") !== -1 || ListItemData.url.indexOf(".webp") !== -1 || ListItemData.url.indexOf(".gif") !== -1)))
                            horizontalAlignment: HorizontalAlignment.Center
                            bottomMargin: 12.0

                            Container {
                                layout: DockLayout {}
                                horizontalAlignment: HorizontalAlignment.Center

                                WebImageView {
                                    id: postPreviewImage
                                    url: (ListItemData.galleryImages && ListItemData.galleryImages.length > 0) ? ListItemData.galleryImages[0] : (ListItemData.previewImage ? ListItemData.previewImage : ((ListItemData.url && ListItemData.url.indexOf("http") === 0 && ListItemData.url.indexOf("reddit.com/r/") === -1) ? ListItemData.url : (ListItemData.thumbnail ? ListItemData.thumbnail : "")))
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

                                gestureHandlers: [
                                    TapHandler {
                                        onTapped: {
                                            if (ListItemData.isVideoPost === true) {
                                                postDetailPage.openVideoPlayer();
                                            } else {
                                                postDetailPage.openImageViewer(0);
                                            }
                                        }
                                    }
                                ]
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
                                        postDetailPage.openImageViewer(0);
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
                                    postItemRoot.ListItem.view.togglePostSpoiler();
                                }
                            }
                        }

                        // Post Selftext Body
                        Label {
                            visible: (ListItemData.selftext && ListItemData.selftext.length > 0 && (ListItemData.showSpoiler === true || !ListItemData.hasSpoiler))
                            text: ListItemData.selftextHtml ? ListItemData.selftextHtml : (ListItemData.selftext ? ListItemData.selftext : "")
                            textFormat: TextFormat.Html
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
                                postItemRoot.ListItem.view.openBrowser(ListItemData.url);
                            }
                            bottomMargin: 10.0
                        }

                        Divider {
                            topMargin: 8.0
                            bottomMargin: 8.0
                        }

                        // Comments Discussion Header & Sort Selector
                        Container {
                            horizontalAlignment: HorizontalAlignment.Fill
                            topMargin: 4.0

                            Container {
                                layout: StackLayout {
                                    orientation: LayoutOrientation.LeftToRight
                                }
                                horizontalAlignment: HorizontalAlignment.Fill
                                bottomPadding: 6.0

                                Label {
                                    text: "DISCUSSION"
                                    textStyle.fontSize: FontSize.Small
                                    textStyle.fontWeight: FontWeight.Bold
                                    textStyle.color: Color.create(postItemRoot.ListItem.view.themeAccent)
                                    verticalAlignment: VerticalAlignment.Center
                                }

                                ActivityIndicator {
                                    visible: postItemRoot.ListItem.view.isLoading
                                    running: postItemRoot.ListItem.view.isLoading
                                    preferredWidth: 28.0
                                    preferredHeight: 28.0
                                    verticalAlignment: VerticalAlignment.Center
                                    leftMargin: 10.0
                                }

                                Label {
                                    visible: postItemRoot.ListItem.view.isLoading
                                    text: "Loading comments..."
                                    textStyle.fontSize: FontSize.XSmall
                                    textStyle.color: Color.create("#777777")
                                    verticalAlignment: VerticalAlignment.Center
                                    leftMargin: 8.0
                                }

                                Label {
                                    visible: !postItemRoot.ListItem.view.isLoading && postItemRoot.ListItem.view.commentCount <= 1
                                    text: "No comments yet"
                                    textStyle.fontSize: FontSize.XSmall
                                    textStyle.fontStyle: FontStyle.Italic
                                    textStyle.color: Color.create("#777777")
                                    verticalAlignment: VerticalAlignment.Center
                                    leftMargin: 8.0
                                }
                            }

                            // Horizontal Scrollable Comment Sort Chips
                            ScrollView {
                                scrollViewProperties {
                                    scrollMode: ScrollMode.Horizontal
                                }
                                horizontalAlignment: HorizontalAlignment.Fill

                                Container {
                                    layout: StackLayout {
                                        orientation: LayoutOrientation.LeftToRight
                                    }
                                    topPadding: 2.0
                                    bottomPadding: 6.0

                                    // Best
                                    Container {
                                        background: (postItemRoot.ListItem.view.currentCommentSort === "confidence" || postItemRoot.ListItem.view.currentCommentSort === "best") ? Color.create(postItemRoot.ListItem.view.themeAccent) : Color.create(postItemRoot.ListItem.view.themeCardBackground)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 6.0
                                        Label {
                                            text: "🌟 Best"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.fontWeight: FontWeight.Bold
                                            textStyle.color: (postItemRoot.ListItem.view.currentCommentSort === "confidence" || postItemRoot.ListItem.view.currentCommentSort === "best") ? Color.White : Color.create("#D7DADC")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { postItemRoot.ListItem.view.loadCommentsWithSort("confidence"); } } ]
                                    }

                                    // Top
                                    Container {
                                        background: (postItemRoot.ListItem.view.currentCommentSort === "top") ? Color.create(postItemRoot.ListItem.view.themeAccent) : Color.create(postItemRoot.ListItem.view.themeCardBackground)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 6.0
                                        Label {
                                            text: "🔥 Top"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.fontWeight: FontWeight.Bold
                                            textStyle.color: (postItemRoot.ListItem.view.currentCommentSort === "top") ? Color.White : Color.create("#D7DADC")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { postItemRoot.ListItem.view.loadCommentsWithSort("top"); } } ]
                                    }

                                    // New
                                    Container {
                                        background: (postItemRoot.ListItem.view.currentCommentSort === "new") ? Color.create(postItemRoot.ListItem.view.themeAccent) : Color.create(postItemRoot.ListItem.view.themeCardBackground)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 6.0
                                        Label {
                                            text: "✨ New"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.fontWeight: FontWeight.Bold
                                            textStyle.color: (postItemRoot.ListItem.view.currentCommentSort === "new") ? Color.White : Color.create("#D7DADC")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { postItemRoot.ListItem.view.loadCommentsWithSort("new"); } } ]
                                    }

                                    // Controversial
                                    Container {
                                        background: (postItemRoot.ListItem.view.currentCommentSort === "controversial") ? Color.create(postItemRoot.ListItem.view.themeAccent) : Color.create(postItemRoot.ListItem.view.themeCardBackground)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 6.0
                                        Label {
                                            text: "⚡ Controversial"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.fontWeight: FontWeight.Bold
                                            textStyle.color: (postItemRoot.ListItem.view.currentCommentSort === "controversial") ? Color.White : Color.create("#D7DADC")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { postItemRoot.ListItem.view.loadCommentsWithSort("controversial"); } } ]
                                    }

                                    // Q&A
                                    Container {
                                        background: (postItemRoot.ListItem.view.currentCommentSort === "qa") ? Color.create(postItemRoot.ListItem.view.themeAccent) : Color.create(postItemRoot.ListItem.view.themeCardBackground)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        rightMargin: 6.0
                                        Label {
                                            text: "❓ Q&A"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.fontWeight: FontWeight.Bold
                                            textStyle.color: (postItemRoot.ListItem.view.currentCommentSort === "qa") ? Color.White : Color.create("#D7DADC")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { postItemRoot.ListItem.view.loadCommentsWithSort("qa"); } } ]
                                    }

                                    // Old
                                    Container {
                                        background: (postItemRoot.ListItem.view.currentCommentSort === "old") ? Color.create(postItemRoot.ListItem.view.themeAccent) : Color.create(postItemRoot.ListItem.view.themeCardBackground)
                                        leftPadding: 8.0
                                        rightPadding: 8.0
                                        topPadding: 4.0
                                        bottomPadding: 4.0
                                        Label {
                                            text: "⏳ Old"
                                            textStyle.fontSize: FontSize.XSmall
                                            textStyle.fontWeight: FontWeight.Bold
                                            textStyle.color: (postItemRoot.ListItem.view.currentCommentSort === "old") ? Color.White : Color.create("#D7DADC")
                                        }
                                        gestureHandlers: [ TapHandler { onTapped: { postItemRoot.ListItem.view.loadCommentsWithSort("old"); } } ]
                                    }
                                }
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
                        background: ListItemData.isOp ? Color.create("#001122") : (ListItemData.isMod ? Color.create("#001A0E") : Color.create(commentItemRoot.ListItem.view.themeBackground))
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
                                        gestureHandlers: [
                                            TapHandler {
                                                onTapped: {
                                                    if (ListItemData.author && ListItemData.author !== "[deleted]") {
                                                        postDetailPage.openUserProfile(ListItemData.author);
                                                    }
                                                }
                                            }
                                        ]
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
                                    text: ListItemData.bodyHtml ? ListItemData.bodyHtml : (ListItemData.body ? ListItemData.body : "")
                                    textFormat: TextFormat.Html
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
        },
        ComponentDefinition {
            id: userProfileComponent
            source: "UserProfilePage.qml"
        }
    ]
}
