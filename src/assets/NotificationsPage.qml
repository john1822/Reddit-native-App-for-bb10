import bb.cascades 1.2

Page {
    id: notificationsPage
    actionBarAutoHideBehavior: ActionBarAutoHideBehavior.HideOnScroll

    titleBar: TitleBar {
        id: notifTitleBar
        title: _reddit.unreadNotificationsCount > 0 ? ("Notifications (" + _reddit.unreadNotificationsCount + ")") : "Notifications"
        scrollBehavior: TitleBarScrollBehavior.NonSticky
    }

    actions: [
        ActionItem {
            title: "Refresh"
            imageSource: "asset:///icons/ic_reload.png"
            ActionBar.placement: ActionBarPlacement.OnBar
            onTriggered: {
                _reddit.loadNotifications(_reddit.currentNotificationFilter);
            }
        },
        ActionItem {
            title: "Mark All Read"
            imageSource: "asset:///icons/ic_feed.png"
            ActionBar.placement: ActionBarPlacement.OnBar
            enabled: _reddit.isLoggedIn
            onTriggered: {
                _reddit.markAllNotificationsRead();
            }
        }
    ]

    Container {
        layout: DockLayout {}
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
        background: Color.create(_reddit.backgroundColor)

        Container {
            layout: StackLayout { orientation: LayoutOrientation.TopToBottom }
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill

            // Filter Pills Bar (All, Unread, Comments, Mentions)
            ScrollView {
                scrollViewProperties.scrollMode: ScrollMode.Horizontal
                horizontalAlignment: HorizontalAlignment.Fill

                Container {
                    layout: StackLayout { orientation: LayoutOrientation.LeftToRight }
                    topPadding: 8.0
                    bottomPadding: 8.0
                    leftPadding: 10.0
                    rightPadding: 10.0

                    Button {
                        text: "All Inbox"
                        preferredWidth: 150.0
                        rightMargin: 6.0
                        onClicked: {
                            _reddit.loadNotifications("inbox");
                        }
                    }

                    Button {
                        text: "Unread"
                        preferredWidth: 140.0
                        rightMargin: 6.0
                        onClicked: {
                            _reddit.loadNotifications("unread");
                        }
                    }

                    Button {
                        text: "Comments"
                        preferredWidth: 160.0
                        rightMargin: 6.0
                        onClicked: {
                            _reddit.loadNotifications("comments");
                        }
                    }

                    Button {
                        text: "Mentions"
                        preferredWidth: 150.0
                        onClicked: {
                            _reddit.loadNotifications("mentions");
                        }
                    }
                }
            }

            Divider {}

            // Guest Banner (when not logged in)
            Container {
                visible: !_reddit.isLoggedIn
                horizontalAlignment: HorizontalAlignment.Fill
                background: Color.create(_reddit.surfaceColor)
                topPadding: 16.0
                bottomPadding: 16.0
                leftPadding: 16.0
                rightPadding: 16.0
                bottomMargin: 10.0

                Label {
                    text: "🔔 Reddit Notifications"
                    textStyle.fontWeight: FontWeight.Bold
                    textStyle.fontSize: FontSize.Medium
                    textStyle.color: Color.create(_reddit.accentColor)
                    bottomMargin: 4.0
                }

                Label {
                    text: "Sign in with your Reddit account to receive real-time notifications for replies, mentions, and messages."
                    textStyle.fontSize: FontSize.XSmall
                    textStyle.color: Color.create("#AAAAAA")
                    multiline: true
                    bottomMargin: 12.0
                }

                Button {
                    text: "🔐 Sign In to Reddit"
                    horizontalAlignment: HorizontalAlignment.Fill
                    onClicked: {
                        if (typeof oauthLoginPageDef !== "undefined" && oauthLoginPageDef) {
                            var p = oauthLoginPageDef.createObject();
                            if (p && typeof notifNavPane !== "undefined") {
                                notifNavPane.push(p);
                            }
                        }
                    }
                }
            }

            // Notifications List
            ListView {
                id: notifListView
                scrollRole: ScrollRole.Main
                dataModel: _reddit.notificationsModel
                layoutProperties: StackLayoutProperties { spaceQuota: 1.0 }

                listItemComponents: [
                    ListItemComponent {
                        type: "item"

                        Container {
                            id: notifItemRoot
                            horizontalAlignment: HorizontalAlignment.Fill
                            background: (ListItemData.new === true || ListItemData.isNew === true) ? Color.create(_reddit.surfaceColor) : Color.create(_reddit.cardBackgroundColor)
                            topPadding: 10.0
                            bottomPadding: 10.0
                            leftPadding: 12.0
                            rightPadding: 12.0
                            bottomMargin: 6.0

                            Container {
                                layout: StackLayout { orientation: LayoutOrientation.LeftToRight }
                                horizontalAlignment: HorizontalAlignment.Fill
                                bottomMargin: 4.0

                                Label {
                                    text: (ListItemData.new === true || ListItemData.isNew === true) ? "● UNREAD" : "✓ Read"
                                    textStyle.fontWeight: FontWeight.Bold
                                    textStyle.fontSize: FontSize.XXSmall
                                    textStyle.color: (ListItemData.new === true || ListItemData.isNew === true) ? Color.create(_reddit.accentColor) : Color.create("#777777")
                                    verticalAlignment: VerticalAlignment.Center
                                    layoutProperties: StackLayoutProperties { spaceQuota: 1.0 }
                                }

                                Label {
                                    text: ListItemData.timeAgo ? ListItemData.timeAgo : ""
                                    textStyle.fontSize: FontSize.XXSmall
                                    textStyle.color: Color.create("#888888")
                                    verticalAlignment: VerticalAlignment.Center
                                }
                            }

                            Label {
                                text: "From: u/" + (ListItemData.author ? ListItemData.author : "[reddit]")
                                textStyle.fontWeight: FontWeight.Bold
                                textStyle.fontSize: FontSize.Small
                                textStyle.color: Color.White
                                bottomMargin: 2.0
                            }

                            Label {
                                visible: (ListItemData.subject && ListItemData.subject.length > 0)
                                text: ListItemData.subject ? ListItemData.subject : ""
                                textStyle.fontWeight: FontWeight.Medium
                                textStyle.fontSize: FontSize.XSmall
                                textStyle.color: Color.create(_reddit.accentColor)
                                bottomMargin: 4.0
                            }

                            Label {
                                text: ListItemData.body ? ListItemData.body : ""
                                textStyle.fontSize: FontSize.Small
                                textStyle.color: Color.create("#DDDDDD")
                                multiline: true
                                bottomMargin: 6.0
                            }

                            Button {
                                text: "Mark as Read"
                                preferredHeight: 40.0
                                visible: (ListItemData.new === true || ListItemData.isNew === true)
                                horizontalAlignment: HorizontalAlignment.Right
                                onClicked: {
                                    _reddit.markNotificationRead(ListItemData.id ? ListItemData.id : ListItemData.name);
                                }
                            }
                        }
                    }
                ]
            }
        }
    }
}
