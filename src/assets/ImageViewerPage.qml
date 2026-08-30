import bb.cascades 1.2
import WebImageView 1.0

Page {
    id: imageViewerPage
    property variant imageList: []
    property int currentIndex: 0
    property string imageUrl: (imageList && imageList.length > 0 && currentIndex >= 0 && currentIndex < imageList.length) ? imageList[currentIndex] : ""
    property string imageTitle: ""

    function nextImage() {
        if (imageList && imageList.length > 1 && currentIndex < (imageList.length - 1)) {
            currentIndex = currentIndex + 1;
        }
    }

    function prevImage() {
        if (imageList && imageList.length > 1 && currentIndex > 0) {
            currentIndex = currentIndex - 1;
        }
    }

    keyListeners: [
        KeyListener {
            onKeyPressed: {
                if (_reddit.isInputFocused) return;

                var k = event.key;
                if (k == 110 || k == 78 || k == 108 || k == 76 || k == 93) { // 'n', 'N', 'l', 'L', ']' -> Next Image
                    nextImage();
                } else if (k == 112 || k == 80 || k == 104 || k == 72 || k == 91) { // 'p', 'P', 'h', 'H', '[' -> Previous Image
                    prevImage();
                } else if (k == 111 || k == 79) { // 'o' or 'O' -> Open Full Res
                    if (imageUrl.length > 0) _reddit.openBrowser(imageUrl);
                } else if (k == 115 || k == 83) { // 's' or 'S' -> Share Image
                    if (imageUrl.length > 0) _reddit.shareUrl(imageUrl, imageTitle);
                }
            }
        }
    ]

    titleBar: TitleBar {
        title: (imageList && imageList.length > 1) ? ("Photo " + (currentIndex + 1) + " of " + imageList.length) : (imageTitle.length > 0 ? imageTitle : "Image Preview")
        scrollBehavior: TitleBarScrollBehavior.Sticky
    }

    actions: [
        ActionItem {
            title: "◀ Prev"
            imageSource: "asset:///icons/ic_feed.png"
            ActionBar.placement: ActionBarPlacement.OnBar
            enabled: (imageList && imageList.length > 1 && currentIndex > 0)
            onTriggered: {
                prevImage();
            }
        },
        ActionItem {
            title: "Next ▶"
            imageSource: "asset:///icons/ic_feed.png"
            ActionBar.placement: ActionBarPlacement.OnBar
            enabled: (imageList && imageList.length > 1 && currentIndex < (imageList.length - 1))
            onTriggered: {
                nextImage();
            }
        },
        ActionItem {
            title: "Open Full Res"
            imageSource: "asset:///icons/ic_open_link.png"
            ActionBar.placement: ActionBarPlacement.InOverflow
            onTriggered: {
                if (imageUrl.length > 0) {
                    _reddit.openBrowser(imageUrl);
                }
            }
        },
        ActionItem {
            title: "Share Image"
            imageSource: "asset:///icons/ic_share.png"
            ActionBar.placement: ActionBarPlacement.InOverflow
            onTriggered: {
                if (imageUrl.length > 0) {
                    _reddit.shareUrl(imageUrl, imageTitle);
                }
            }
        }
    ]

    Container {
        layout: DockLayout {}
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
        background: Color.create("#000000") // Pure AMOLED pitch black

        ScrollView {
            scrollViewProperties {
                scrollMode: ScrollMode.Both
                pinchToZoomEnabled: true
                minContentScale: 1.0
                maxContentScale: 4.0
            }
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill

            Container {
                layout: DockLayout {}
                horizontalAlignment: HorizontalAlignment.Fill
                verticalAlignment: VerticalAlignment.Fill
                background: Color.create("#000000")

                WebImageView {
                    id: fullImageView
                    url: imageUrl
                    scalingMethod: ScalingMethod.AspectFit
                    horizontalAlignment: HorizontalAlignment.Center
                    verticalAlignment: VerticalAlignment.Center
                }
            }
        }

        // Overlay Navigation Controls for Gallery
        Container {
            visible: (imageList && imageList.length > 1)
            horizontalAlignment: HorizontalAlignment.Center
            verticalAlignment: VerticalAlignment.Bottom
            bottomMargin: 20.0

            Container {
                background: Color.create("#EE18181A")
                topPadding: 6.0
                bottomPadding: 6.0
                leftPadding: 12.0
                rightPadding: 12.0
                layout: StackLayout {
                    orientation: LayoutOrientation.LeftToRight
                }

                // Prev Button
                Container {
                    visible: (currentIndex > 0)
                    background: Color.create("#333336")
                    leftPadding: 10.0
                    rightPadding: 10.0
                    topPadding: 4.0
                    bottomPadding: 4.0
                    rightMargin: 8.0
                    verticalAlignment: VerticalAlignment.Center

                    Label {
                        text: "◀ Prev"
                        textStyle.fontSize: FontSize.XSmall
                        textStyle.fontWeight: FontWeight.Bold
                        textStyle.color: Color.White
                    }

                    gestureHandlers: [
                        TapHandler {
                            onTapped: {
                                prevImage();
                            }
                        }
                    ]
                }

                // Page Indicator Counter
                Label {
                    text: (currentIndex + 1) + " / " + imageList.length
                    textStyle.fontSize: FontSize.Small
                    textStyle.fontWeight: FontWeight.Bold
                    textStyle.color: Color.create("#FF4500")
                    verticalAlignment: VerticalAlignment.Center
                    leftMargin: 4.0
                    rightMargin: 4.0
                }

                // Next Button
                Container {
                    visible: (currentIndex < (imageList.length - 1))
                    background: Color.create("#333336")
                    leftPadding: 10.0
                    rightPadding: 10.0
                    topPadding: 4.0
                    bottomPadding: 4.0
                    leftMargin: 8.0
                    verticalAlignment: VerticalAlignment.Center

                    Label {
                        text: "Next ▶"
                        textStyle.fontSize: FontSize.XSmall
                        textStyle.fontWeight: FontWeight.Bold
                        textStyle.color: Color.White
                    }

                    gestureHandlers: [
                        TapHandler {
                            onTapped: {
                                nextImage();
                            }
                        }
                    ]
                }
            }
        }
    }
}
