import bb.cascades 1.2
import WebImageView 1.0

Page {
    id: userProfilePage

    keyListeners: [
        KeyListener {
            onKeyPressed: {
                if (_reddit.isInputFocused) return;

                var k = event.key;
                if (k == 116 || k == 84) { // 't' or 'T' -> Top
                    userPostsListView.scrollToPosition(ScrollPosition.Beginning, ScrollAnimation.Smooth);
                } else if (k == 98 || k == 66 || k == 32) { // 'b', 'B', Space -> Page Down
                    userPostsListView.scrollToPosition(ScrollPosition.Next, ScrollAnimation.Smooth);
                } else if (k == 106 || k == 74) { // 'j' or 'J' -> Scroll Down
                    userPostsListView.scrollToPosition(ScrollPosition.Next, ScrollAnimation.Smooth);
                } else if (k == 107 || k == 75) { // 'k' or 'K' -> Scroll Up
                    userPostsListView.scrollToPosition(ScrollPosition.Previous, ScrollAnimation.Smooth);
                } else if (k == 114 || k == 82) { // 'r' or 'R' -> Refresh
                    _reddit.loadUserProfile(_reddit.currentUser);
                }
            }
        }
    ]

    titleBar: TitleBar {
        title: "u/" + (_reddit.currentUser ? _reddit.currentUser : "User Profile")
        scrollBehavior: TitleBarScrollBehavior.NonSticky
    }

    actions: [
        ActionItem {
            title: "Refresh"
            imageSource: "asset:///icons/ic_reload.png"
            ActionBar.placement: ActionBarPlacement.OnBar
            onTriggered: {
                _reddit.loadUserProfile(_reddit.currentUser);
            }
        },
        ActionItem {
            title: "Open on Reddit"
            imageSource: "asset:///icons/ic_browser.png"
            ActionBar.placement: ActionBarPlacement.InOverflow
            onTriggered: {
                _reddit.openBrowser("https://www.reddit.com/user/" + _reddit.currentUser);
            }
        }
    ]

    Container {
        layout: DockLayout {}
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
        background: Color.create(_reddit.backgroundColor)

        ListView {
            id: userPostsListView
            scrollRole: ScrollRole.Main
            property string themeAccent: _reddit.accentColor
            property string themeBackground: _reddit.backgroundColor
            property string themeSurface: _reddit.surfaceColor
            property string themeCardBackground: _reddit.cardBackgroundColor
            property string currentViewMode: _reddit.viewMode
            property bool isDataSaver: _reddit.dataSaver
            dataModel: _reddit.userPostsModel
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill

            onTriggered: {
                var item = dataModel.data(indexPath);
                _reddit.setActivePostFromMap(item);
                var postPage = userPostDetailComponent.createObject();
                if (postPage) {
                    if (userProfilePage.navigationPane) {
                        userProfilePage.navigationPane.push(postPage);
                    } else if (userProfilePage.pane) {
                        userProfilePage.pane.push(postPage);
                    } else {
                        var parentNav = userProfilePage.parent;
                        while (parentNav && !parentNav.push) {
                            parentNav = parentNav.parent;
                        }
                        if (parentNav && parentNav.push) {
                            parentNav.push(postPage);
                        }
                    }
                }
            }

            leadingVisual: Container {
                horizontalAlignment: HorizontalAlignment.Fill
                background: Color.create(_reddit.surfaceColor)
                bottomPadding: 10.0

                // Banner Image (if available)
                Container {
                    visible: (_reddit.currentUserProfile.hasBanner === true && !_reddit.dataSaver)
                    horizontalAlignment: HorizontalAlignment.Fill
                    preferredHeight: 120.0
                    background: Color.create("#111113")

                    WebImageView {
                        url: _reddit.currentUserProfile.bannerUrl ? _reddit.currentUserProfile.bannerUrl : ""
                        scalingMethod: ScalingMethod.AspectFill
                        horizontalAlignment: HorizontalAlignment.Fill
                        verticalAlignment: VerticalAlignment.Fill
                    }
                }

                // Profile Header Info Box
                Container {
                    horizontalAlignment: HorizontalAlignment.Fill
                    leftPadding: 12.0
                    rightPadding: 12.0
                    topPadding: 12.0
                    bottomPadding: 8.0

                    Container {
                        layout: StackLayout {
                            orientation: LayoutOrientation.LeftToRight
                        }
                        horizontalAlignment: HorizontalAlignment.Fill

                        // Avatar Icon
                        Container {
                            preferredWidth: 64.0
                            preferredHeight: 64.0
                            minWidth: 64.0
                            minHeight: 64.0
                            background: Color.create(_reddit.cardBackgroundColor)
                            verticalAlignment: VerticalAlignment.Center
                            rightMargin: 10.0

                            WebImageView {
                                visible: (_reddit.currentUserProfile.hasIcon === true && !_reddit.dataSaver)
                                url: _reddit.currentUserProfile.iconUrl ? _reddit.currentUserProfile.iconUrl : ""
                                scalingMethod: ScalingMethod.AspectFit
                                horizontalAlignment: HorizontalAlignment.Fill
                                verticalAlignment: VerticalAlignment.Fill
                            }

                            Label {
                                visible: (!_reddit.currentUserProfile.hasIcon || _reddit.dataSaver)
                                text: "👤"
                                textStyle.fontSize: FontSize.XLarge
                                horizontalAlignment: HorizontalAlignment.Center
                                verticalAlignment: VerticalAlignment.Center
                            }
                        }

                        // Username, Badges, and Bio
                        Container {
                            layoutProperties: StackLayoutProperties {
                                spaceQuota: 1.0
                            }
                            verticalAlignment: VerticalAlignment.Center

                            Container {
                                layout: StackLayout {
                                    orientation: LayoutOrientation.LeftToRight
                                }

                                Label {
                                    text: "u/" + (_reddit.currentUserProfile.username ? _reddit.currentUserProfile.username : _reddit.currentUser)
                                    textStyle.fontSize: FontSize.Medium
                                    textStyle.fontWeight: FontWeight.Bold
                                    textStyle.color: Color.White
                                    verticalAlignment: VerticalAlignment.Center
                                }

                                // Verified Badge
                                Container {
                                    visible: (_reddit.currentUserProfile.isVerified === true)
                                    background: Color.create("#0088FF")
                                    leftPadding: 4.0
                                    rightPadding: 4.0
                                    topPadding: 1.0
                                    bottomPadding: 1.0
                                    leftMargin: 6.0
                                    verticalAlignment: VerticalAlignment.Center
                                    Label {
                                        text: "✓"
                                        textStyle.fontSize: FontSize.XXSmall
                                        textStyle.fontWeight: FontWeight.Bold
                                        textStyle.color: Color.White
                                    }
                                }

                                // Gold / Premium Badge
                                Container {
                                    visible: (_reddit.currentUserProfile.isGold === true)
                                    background: Color.create("#FFB700")
                                    leftPadding: 4.0
                                    rightPadding: 4.0
                                    topPadding: 1.0
                                    bottomPadding: 1.0
                                    leftMargin: 4.0
                                    verticalAlignment: VerticalAlignment.Center
                                    Label {
                                        text: "★ GOLD"
                                        textStyle.fontSize: FontSize.XXSmall
                                        textStyle.fontWeight: FontWeight.Bold
                                        textStyle.color: Color.Black
                                    }
                                }
                            }

                            Label {
                                visible: (_reddit.currentUserProfile.hasBio === true)
                                text: _reddit.currentUserProfile.bio ? _reddit.currentUserProfile.bio : ""
                                textStyle.fontSize: FontSize.XSmall
                                textStyle.color: Color.create("#AAAAAA")
                                multiline: true
                                topMargin: 2.0
                            }
                        }
                    }

                    Divider {
                        topMargin: 10.0
                        bottomMargin: 8.0
                    }

                    // 4-Pill Karma Breakdown Card
                    Container {
                        horizontalAlignment: HorizontalAlignment.Fill
                        background: Color.create(_reddit.cardBackgroundColor)
                        topPadding: 8.0
                        bottomPadding: 8.0
                        leftPadding: 8.0
                        rightPadding: 8.0

                        Container {
                            layout: StackLayout {
                                orientation: LayoutOrientation.LeftToRight
                            }
                            horizontalAlignment: HorizontalAlignment.Fill

                            // Post Karma
                            Container {
                                layoutProperties: StackLayoutProperties { spaceQuota: 1.0 }
                                horizontalAlignment: HorizontalAlignment.Center

                                Label {
                                    text: _reddit.currentUserProfile.linkKarmaString ? _reddit.currentUserProfile.linkKarmaString : "0"
                                    textStyle.fontSize: FontSize.Small
                                    textStyle.fontWeight: FontWeight.Bold
                                    textStyle.color: Color.create(_reddit.accentColor)
                                    horizontalAlignment: HorizontalAlignment.Center
                                }
                                Label {
                                    text: "Post Karma"
                                    textStyle.fontSize: FontSize.XXSmall
                                    textStyle.color: Color.create("#777777")
                                    horizontalAlignment: HorizontalAlignment.Center
                                }
                            }

                            // Comment Karma
                            Container {
                                layoutProperties: StackLayoutProperties { spaceQuota: 1.0 }
                                horizontalAlignment: HorizontalAlignment.Center

                                Label {
                                    text: _reddit.currentUserProfile.commentKarmaString ? _reddit.currentUserProfile.commentKarmaString : "0"
                                    textStyle.fontSize: FontSize.Small
                                    textStyle.fontWeight: FontWeight.Bold
                                    textStyle.color: Color.create("#29B6F6")
                                    horizontalAlignment: HorizontalAlignment.Center
                                }
                                Label {
                                    text: "Comment Karma"
                                    textStyle.fontSize: FontSize.XXSmall
                                    textStyle.color: Color.create("#777777")
                                    horizontalAlignment: HorizontalAlignment.Center
                                }
                            }

                            // Total Karma
                            Container {
                                layoutProperties: StackLayoutProperties { spaceQuota: 1.0 }
                                horizontalAlignment: HorizontalAlignment.Center

                                Label {
                                    text: _reddit.currentUserProfile.totalKarmaString ? _reddit.currentUserProfile.totalKarmaString : "0"
                                    textStyle.fontSize: FontSize.Small
                                    textStyle.fontWeight: FontWeight.Bold
                                    textStyle.color: Color.create("#AB47BC")
                                    horizontalAlignment: HorizontalAlignment.Center
                                }
                                Label {
                                    text: "Total Karma"
                                    textStyle.fontSize: FontSize.XXSmall
                                    textStyle.color: Color.create("#777777")
                                    horizontalAlignment: HorizontalAlignment.Center
                                }
                            }

                            // Cake Day / Age
                            Container {
                                layoutProperties: StackLayoutProperties { spaceQuota: 1.0 }
                                horizontalAlignment: HorizontalAlignment.Center

                                Label {
                                    text: _reddit.currentUserProfile.accountAge ? _reddit.currentUserProfile.accountAge : "—"
                                    textStyle.fontSize: FontSize.Small
                                    textStyle.fontWeight: FontWeight.Bold
                                    textStyle.color: Color.create("#4CAF50")
                                    horizontalAlignment: HorizontalAlignment.Center
                                }
                                Label {
                                    text: "Account Age"
                                    textStyle.fontSize: FontSize.XXSmall
                                    textStyle.color: Color.create("#777777")
                                    horizontalAlignment: HorizontalAlignment.Center
                                }
                            }
                        }
                    }

                    // Section Heading: Submissions
                    Container {
                        layout: StackLayout {
                            orientation: LayoutOrientation.LeftToRight
                        }
                        topMargin: 12.0
                        horizontalAlignment: HorizontalAlignment.Fill

                        Label {
                            text: "RECENT SUBMISSIONS"
                            textStyle.fontSize: FontSize.Small
                            textStyle.fontWeight: FontWeight.Bold
                            textStyle.color: Color.create(_reddit.accentColor)
                            verticalAlignment: VerticalAlignment.Center
                        }

                        ActivityIndicator {
                            visible: _reddit.isLoading
                            running: _reddit.isLoading
                            preferredWidth: 24.0
                            preferredHeight: 24.0
                            leftMargin: 8.0
                            verticalAlignment: VerticalAlignment.Center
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

                        // Subreddit & Time Line
                        Container {
                            layout: StackLayout {
                                orientation: LayoutOrientation.LeftToRight
                            }
                            horizontalAlignment: HorizontalAlignment.Fill
                            bottomPadding: 4.0

                            Label {
                                text: ListItemData.subreddit ? (ListItemData.subreddit.indexOf("r/") == 0 ? ListItemData.subreddit : ("r/" + ListItemData.subreddit)) : ""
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

                        // Post Title
                        Label {
                            text: ListItemData.title ? ListItemData.title : ""
                            textStyle.fontSize: FontSize.Medium
                            textStyle.fontWeight: FontWeight.Bold
                            textStyle.color: Color.White
                            multiline: true
                            horizontalAlignment: HorizontalAlignment.Fill
                            bottomMargin: 6.0
                        }

                        // Image / Preview if available
                        Container {
                            visible: ((ListItemData.hasPreviewImage === true || ListItemData.hasThumbnail === true) && !itemRoot.ListItem.view.isDataSaver)
                            horizontalAlignment: HorizontalAlignment.Center
                            topMargin: 4.0
                            bottomMargin: 8.0

                            WebImageView {
                                url: ListItemData.previewImage ? ListItemData.previewImage : (ListItemData.thumbnail ? ListItemData.thumbnail : "")
                                preferredHeight: 280.0
                                scalingMethod: ScalingMethod.AspectFit
                                horizontalAlignment: HorizontalAlignment.Center
                            }
                        }

                        // Stats Row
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
                    }
                }
            ]
        }
    }

    attachedObjects: [
        ComponentDefinition {
            id: userPostDetailComponent
            source: "PostDetailPage.qml"
        }
    ]
}
