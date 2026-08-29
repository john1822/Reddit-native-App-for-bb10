import bb.cascades 1.2
import WebImageView 1.0

Page {
    id: imageViewerPage
    property string imageUrl: ""
    property string imageTitle: ""

    titleBar: TitleBar {
        title: imageTitle.length > 0 ? imageTitle : "Image Preview"
        scrollBehavior: TitleBarScrollBehavior.Sticky
    }

    actions: [
        ActionItem {
            title: "Open Full Res"
            imageSource: "asset:///icons/ic_open_link.png"
            ActionBar.placement: ActionBarPlacement.OnBar
            onTriggered: {
                _reddit.openBrowser(imageUrl);
            }
        },
        ActionItem {
            title: "Share Image"
            imageSource: "asset:///icons/ic_share.png"
            ActionBar.placement: ActionBarPlacement.InOverflow
            onTriggered: {
                _reddit.shareUrl(imageUrl, imageTitle);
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
    }
}
