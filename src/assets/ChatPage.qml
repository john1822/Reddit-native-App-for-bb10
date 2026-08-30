import bb.cascades 1.2

Page {
    id: chatPage
    actionBarAutoHideBehavior: ActionBarAutoHideBehavior.HideOnScroll

    titleBar: TitleBar {
        id: chatTitleBar
        title: "Reddit Direct Chat"
        scrollBehavior: TitleBarScrollBehavior.NonSticky
    }

    actions: [
        ActionItem {
            title: "Refresh"
            imageSource: "asset:///icons/ic_reload.png"
            ActionBar.placement: ActionBarPlacement.OnBar
            onTriggered: {
                _reddit.loadChatMessages();
            }
        },
        ActionItem {
            title: composerContainer.visible ? "Close Composer" : "New Message"
            imageSource: "asset:///icons/ic_feed.png"
            ActionBar.placement: ActionBarPlacement.OnBar
            enabled: _reddit.isLoggedIn
            onTriggered: {
                composerContainer.visible = !composerContainer.visible;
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

            // Guest Banner
            Container {
                visible: !_reddit.isLoggedIn
                horizontalAlignment: HorizontalAlignment.Fill
                background: Color.create(_reddit.surfaceColor)
                topPadding: 16.0
                bottomPadding: 16.0
                leftPadding: 16.0
                rightPadding: 16.0
                bottomMargin: 8.0

                Label {
                    text: "💬 Reddit Direct Chat"
                    textStyle.fontWeight: FontWeight.Bold
                    textStyle.fontSize: FontSize.Medium
                    textStyle.color: Color.create(_reddit.accentColor)
                    bottomMargin: 4.0
                }

                Label {
                    text: "Sign in with your Reddit account to chat in real-time with other Reddit users, send direct messages, and reply to conversations."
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
                            if (p && typeof chatNavPane !== "undefined") {
                                chatNavPane.push(p);
                            }
                        }
                    }
                }
            }

            // Message Composer Sheet (Collapsible)
            Container {
                id: composerContainer
                visible: false
                horizontalAlignment: HorizontalAlignment.Fill
                background: Color.create(_reddit.surfaceColor)
                topPadding: 12.0
                bottomPadding: 12.0
                leftPadding: 12.0
                rightPadding: 12.0
                bottomMargin: 8.0

                Label {
                    text: "✉️ Compose Direct Message"
                    textStyle.fontWeight: FontWeight.Bold
                    textStyle.fontSize: FontSize.Small
                    textStyle.color: Color.create(_reddit.accentColor)
                    bottomMargin: 6.0
                }

                TextField {
                    id: recipientField
                    hintText: "Recipient username (e.g. spez)"
                    horizontalAlignment: HorizontalAlignment.Fill
                    bottomMargin: 6.0
                    onFocusedChanged: {
                        _reddit.setInputFocused(focused);
                    }
                }

                TextField {
                    id: subjectField
                    hintText: "Subject (optional)"
                    horizontalAlignment: HorizontalAlignment.Fill
                    bottomMargin: 6.0
                    onFocusedChanged: {
                        _reddit.setInputFocused(focused);
                    }
                }

                TextArea {
                    id: messageBodyField
                    hintText: "Write your message here..."
                    preferredHeight: 120.0
                    horizontalAlignment: HorizontalAlignment.Fill
                    bottomMargin: 8.0
                    onFocusedChanged: {
                        _reddit.setInputFocused(focused);
                    }
                }

                Container {
                    layout: StackLayout { orientation: LayoutOrientation.LeftToRight }
                    horizontalAlignment: HorizontalAlignment.Fill

                    Button {
                        text: "Cancel"
                        layoutProperties: StackLayoutProperties { spaceQuota: 1.0 }
                        rightMargin: 6.0
                        onClicked: {
                            composerContainer.visible = false;
                        }
                    }

                    Button {
                        text: _reddit.isSendingChatMessage ? "Sending..." : "🚀 Send Message"
                        enabled: !_reddit.isSendingChatMessage
                        layoutProperties: StackLayoutProperties { spaceQuota: 2.0 }
                        onClicked: {
                            if (recipientField.text.trim().length > 0 && messageBodyField.text.trim().length > 0) {
                                _reddit.sendChatMessage(recipientField.text, subjectField.text, messageBodyField.text);
                                messageBodyField.text = "";
                                composerContainer.visible = false;
                            }
                        }
                    }
                }
            }

            // Real-Time Chat Conversation List
            ListView {
                id: chatListView
                scrollRole: ScrollRole.Main
                dataModel: _reddit.chatMessagesModel
                layoutProperties: StackLayoutProperties { spaceQuota: 1.0 }

                listItemComponents: [
                    ListItemComponent {
                        type: "item"

                        Container {
                            id: chatItemRoot
                            horizontalAlignment: HorizontalAlignment.Fill
                            background: Color.create(_reddit.cardBackgroundColor)
                            topPadding: 12.0
                            bottomPadding: 12.0
                            leftPadding: 14.0
                            rightPadding: 14.0
                            bottomMargin: 8.0

                            Container {
                                layout: StackLayout { orientation: LayoutOrientation.LeftToRight }
                                horizontalAlignment: HorizontalAlignment.Fill
                                bottomMargin: 4.0

                                Label {
                                    text: "👤 u/" + (ListItemData.author ? ListItemData.author : "reddit_user")
                                    textStyle.fontWeight: FontWeight.Bold
                                    textStyle.fontSize: FontSize.Small
                                    textStyle.color: Color.White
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
                                textStyle.color: Color.create("#EEEEEE")
                                multiline: true
                                bottomMargin: 8.0
                            }

                            Container {
                                layout: StackLayout { orientation: LayoutOrientation.LeftToRight }
                                horizontalAlignment: HorizontalAlignment.Right

                                Button {
                                    text: "💬 Reply"
                                    preferredHeight: 40.0
                                    onClicked: {
                                        if (typeof recipientField !== "undefined" && typeof composerContainer !== "undefined") {
                                            recipientField.text = ListItemData.author ? ListItemData.author : "";
                                            subjectField.text = "Re: " + (ListItemData.subject ? ListItemData.subject : "Chat");
                                            composerContainer.visible = true;
                                        }
                                    }
                                }
                            }
                        }
                    }
                ]
            }
        }
    }
}
