import bb.cascades 1.2

Page {
    id: communityInfoPage
    actionBarAutoHideBehavior: ActionBarAutoHideBehavior.HideOnScroll

    titleBar: TitleBar {
        title: "About r/" + (_reddit.currentSubreddit ? _reddit.currentSubreddit : "subreddit")
        scrollBehavior: TitleBarScrollBehavior.NonSticky
    }

    actions: [
        ActionItem {
            title: "Open on Web"
            imageSource: "asset:///icons/ic_open_link.png"
            ActionBar.placement: ActionBarPlacement.OnBar
            onTriggered: {
                _reddit.openBrowser("https://www.reddit.com/r/" + _reddit.currentSubreddit);
            }
        },
        ActionItem {
            title: "Refresh Info"
            imageSource: "asset:///icons/ic_reload.png"
            ActionBar.placement: ActionBarPlacement.InOverflow
            onTriggered: {
                _reddit.loadCurrentSubredditAbout();
            }
        }
    ]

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
            leftPadding: 16.0
            rightPadding: 16.0

            // Subreddit Title Header Card
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                background: Color.create(_reddit.surfaceColor)
                topPadding: 16.0
                bottomPadding: 16.0
                leftPadding: 16.0
                rightPadding: 16.0
                bottomMargin: 16.0

                Label {
                    text: "r/" + (_reddit.currentSubreddit ? _reddit.currentSubreddit : "")
                    textStyle.fontSize: FontSize.Large
                    textStyle.fontWeight: FontWeight.Bold
                    textStyle.color: Color.create(_reddit.accentColor)
                    bottomMargin: 4.0
                }

                Label {
                    text: _reddit.currentSubredditAbout.title ? _reddit.currentSubredditAbout.title : ""
                    textStyle.fontSize: FontSize.Medium
                    textStyle.fontWeight: FontWeight.Bold
                    textStyle.color: Color.White
                    multiline: true
                    bottomMargin: 12.0
                }

                // Stats Row: Subscribers and Online Users
                Container {
                    layout: StackLayout {
                        orientation: LayoutOrientation.LeftToRight
                    }
                    horizontalAlignment: HorizontalAlignment.Fill

                    Container {
                        background: Color.create(_reddit.cardBackgroundColor)
                        leftPadding: 10.0
                        rightPadding: 10.0
                        topPadding: 4.0
                        bottomPadding: 4.0
                        rightMargin: 10.0

                        Label {
                            text: "👥 " + (_reddit.currentSubredditAbout.subscribers ? _reddit.currentSubredditAbout.subscribers : "–") + " members"
                            textStyle.fontSize: FontSize.Small
                            textStyle.fontWeight: FontWeight.Bold
                            textStyle.color: Color.create(_reddit.accentColor)
                        }
                    }

                    Container {
                        background: Color.create(_reddit.cardBackgroundColor)
                        leftPadding: 10.0
                        rightPadding: 10.0
                        topPadding: 4.0
                        bottomPadding: 4.0

                        Label {
                            text: "🟢 " + (_reddit.currentSubredditAbout.accounts_active ? _reddit.currentSubredditAbout.accounts_active : "–") + " online"
                            textStyle.fontSize: FontSize.Small
                            textStyle.color: Color.create("#00FF66")
                        }
                    }
                }
            }

            // Description Header
            Label {
                text: "COMMUNITY DESCRIPTION"
                textStyle.fontSize: FontSize.XSmall
                textStyle.fontWeight: FontWeight.Bold
                textStyle.color: Color.create("#888888")
                bottomMargin: 8.0
            }

            // Description Body
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                background: Color.create(_reddit.surfaceColor)
                topPadding: 14.0
                bottomPadding: 14.0
                leftPadding: 14.0
                rightPadding: 14.0
                bottomMargin: 20.0

                Label {
                    text: _reddit.currentSubredditAbout.public_description ? _reddit.currentSubredditAbout.public_description : "No description provided."
                    textStyle.fontSize: FontSize.Small
                    textStyle.color: Color.create("#DDDDDD")
                    multiline: true
                }
            }

            // Quick Action Buttons
            Button {
                text: "🌐 View Community on Reddit.com"
                horizontalAlignment: HorizontalAlignment.Fill
                bottomMargin: 10.0
                onClicked: {
                    _reddit.openBrowser("https://www.reddit.com/r/" + _reddit.currentSubreddit);
                }
            }
        }
    }
}
