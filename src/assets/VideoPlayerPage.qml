import bb.cascades 1.2
import bb.multimedia 1.0

Page {
    id: videoPlayerPage
    actionBarAutoHideBehavior: ActionBarAutoHideBehavior.HideOnScroll

    property string videoUrl: ""
    property string videoTitle: ""
    property string subredditName: ""
    property bool isPlaying: true
    property bool isMuted: false
    property bool isLooping: true
    property bool controlsVisible: true

    titleBar: TitleBar {
        title: (subredditName ? ("r/" + subredditName + " - ") : "") + "Video"
        scrollBehavior: TitleBarScrollBehavior.NonSticky
    }

    onCreationCompleted: {
        if (videoUrl.length > 0) {
            player.sourceUrl = videoUrl;
            player.play();
        }
    }

    onVideoUrlChanged: {
        if (videoUrl.length > 0) {
            player.sourceUrl = videoUrl;
            player.play();
        }
    }

    // BlackBerry Q10 Physical QWERTY Shortcuts
    keyListeners: [
        KeyListener {
            onKeyPressed: {
                if (_reddit.isInputFocused) return;

                if (event.key == 32 || event.key == 107 || event.key == 75) { // Space or 'K' -> Play/Pause
                    togglePlayPause();
                } else if (event.key == 109 || event.key == 77) { // 'M' -> Mute/Unmute
                    toggleMute();
                } else if (event.key == 106 || event.key == 74) { // 'J' -> Seek backward 5s
                    var newPos = player.position - 5000;
                    if (newPos < 0) newPos = 0;
                    player.seek(newPos);
                } else if (event.key == 108 || event.key == 76) { // 'L' -> Seek forward 5s
                    var newPosFwd = player.position + 5000;
                    if (newPosFwd > player.duration) newPosFwd = player.duration;
                    player.seek(newPosFwd);
                } else if (event.key == 114 || event.key == 82) { // 'R' -> Replay
                    player.seek(0);
                    player.play();
                }
            }
        }
    ]

    function togglePlayPause() {
        if (player.mediaState == MediaState.Started) {
            player.pause();
            isPlaying = false;
        } else {
            player.play();
            isPlaying = true;
        }
    }

    function toggleMute() {
        isMuted = !isMuted;
        player.volume = isMuted ? 0.0 : 1.0;
    }

    function toggleLoop() {
        isLooping = !isLooping;
        player.repeatMode = isLooping ? RepeatMode.Track : RepeatMode.None;
    }

    function formatTime(ms) {
        if (!ms || ms < 0) return "0:00";
        var totalSec = Math.floor(ms / 1000);
        var min = Math.floor(totalSec / 60);
        var sec = totalSec % 60;
        return min + ":" + (sec < 10 ? "0" : "") + sec;
    }

    Container {
        layout: DockLayout {}
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
        background: Color.create("#000000") // Pure AMOLED Black

        // Hardware-Accelerated Video Surface
        ForeignWindowControl {
            id: videoSurface
            windowId: "redditVideoSurface"
            updatedProperties: WindowProperty.Size | WindowProperty.Position | WindowProperty.Visible
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
        }

        // Tap area to toggle HUD controls
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill

            gestureHandlers: [
                TapHandler {
                    onTapped: {
                        controlsVisible = !controlsVisible;
                    }
                }
            ]
        }

        // Buffering / Loading Indicator
        Container {
            visible: (player.mediaState == MediaState.Preparing || player.bufferStatus == BufferStatus.Buffering)
            horizontalAlignment: HorizontalAlignment.Center
            verticalAlignment: VerticalAlignment.Center
            background: Color.create("#CC000000")
            leftPadding: 16.0
            rightPadding: 16.0
            topPadding: 12.0
            bottomPadding: 12.0

            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight
            }

            ActivityIndicator {
                running: true
                preferredWidth: 32.0
                preferredHeight: 32.0
                verticalAlignment: VerticalAlignment.Center
            }

            Label {
                text: "Buffering Video..."
                textStyle.fontSize: FontSize.Small
                textStyle.color: Color.White
                verticalAlignment: VerticalAlignment.Center
                leftMargin: 8.0
            }
        }

        // Overlay Controls HUD (Top Title & Bottom Player Bar)
        Container {
            visible: controlsVisible
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill

            layout: DockLayout {}

            // Top Title Bar
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                verticalAlignment: VerticalAlignment.Top
                background: Color.create("#CC0A0A0C")
                topPadding: 8.0
                bottomPadding: 8.0
                leftPadding: 12.0
                rightPadding: 12.0

                Label {
                    text: videoTitle ? videoTitle : "Reddit Video"
                    textStyle.fontSize: FontSize.Small
                    textStyle.fontWeight: FontWeight.Bold
                    textStyle.color: Color.White
                    multiline: true
                }
            }

            // Center Play/Pause Floating Indicator
            ImageView {
                horizontalAlignment: HorizontalAlignment.Center
                verticalAlignment: VerticalAlignment.Center
                preferredWidth: 64.0
                preferredHeight: 64.0
                imageSource: isPlaying ? "asset:///icons/ic_pause.png" : "asset:///icons/ic_play.png"

                gestureHandlers: [
                    TapHandler {
                        onTapped: {
                            togglePlayPause();
                        }
                    }
                ]
            }

            // Bottom Controller Bar
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                verticalAlignment: VerticalAlignment.Bottom
                background: Color.create("#EE0A0A0C")
                topPadding: 8.0
                bottomPadding: 8.0
                leftPadding: 12.0
                rightPadding: 12.0

                layout: StackLayout {
                    orientation: LayoutOrientation.TopToBottom
                }

                // Progress Slider
                Slider {
                    id: positionSlider
                    horizontalAlignment: HorizontalAlignment.Fill
                    fromValue: 0.0
                    toValue: (player.duration && player.duration > 0) ? player.duration : 100.0
                    value: player.position ? player.position : 0.0

                    onTouch: {
                        if (event.isUp()) {
                            player.seek(positionSlider.value);
                        }
                    }
                }

                // Controls Row
                Container {
                    layout: StackLayout {
                        orientation: LayoutOrientation.LeftToRight
                    }
                    horizontalAlignment: HorizontalAlignment.Fill
                    verticalAlignment: VerticalAlignment.Center

                    // Play/Pause Button Pill
                    Container {
                        background: Color.create("#222225")
                        leftPadding: 12.0
                        rightPadding: 12.0
                        topPadding: 5.0
                        bottomPadding: 5.0
                        rightMargin: 8.0
                        verticalAlignment: VerticalAlignment.Center

                        Label {
                            text: isPlaying ? "Pause" : "Play"
                            textStyle.fontSize: FontSize.XSmall
                            textStyle.fontWeight: FontWeight.Bold
                            textStyle.color: Color.create("#FF4500")
                        }

                        gestureHandlers: [
                            TapHandler {
                                onTapped: {
                                    togglePlayPause();
                                }
                            }
                        ]
                    }

                    // Time Display
                    Label {
                        text: formatTime(player.position) + " / " + formatTime(player.duration)
                        textStyle.fontSize: FontSize.XXSmall
                        textStyle.color: Color.create("#CCCCCC")
                        verticalAlignment: VerticalAlignment.Center
                        layoutProperties: StackLayoutProperties {
                            spaceQuota: 1.0
                        }
                    }

                    // Mute / Unmute Button
                    Container {
                        background: isMuted ? Color.create("#FF4500") : Color.create("#222225")
                        leftPadding: 10.0
                        rightPadding: 10.0
                        topPadding: 5.0
                        bottomPadding: 5.0
                        rightMargin: 6.0
                        verticalAlignment: VerticalAlignment.Center

                        Label {
                            text: isMuted ? "Unmute" : "Mute"
                            textStyle.fontSize: FontSize.XXSmall
                            textStyle.color: Color.White
                        }

                        gestureHandlers: [
                            TapHandler {
                                onTapped: {
                                    toggleMute();
                                }
                            }
                        ]
                    }

                    // Loop Toggle Button
                    Container {
                        background: isLooping ? Color.create("#008844") : Color.create("#222225")
                        leftPadding: 10.0
                        rightPadding: 10.0
                        topPadding: 5.0
                        bottomPadding: 5.0
                        verticalAlignment: VerticalAlignment.Center

                        Label {
                            text: isLooping ? "Loop: On" : "Loop: Off"
                            textStyle.fontSize: FontSize.XXSmall
                            textStyle.color: Color.White
                        }

                        gestureHandlers: [
                            TapHandler {
                                onTapped: {
                                    toggleLoop();
                                }
                            }
                        ]
                    }
                }
            }
        }
    }

    attachedObjects: [
        MediaPlayer {
            id: player
            videoOutput: VideoOutput.PrimaryDisplay
            windowId: videoSurface.windowId
            repeatMode: RepeatMode.Track

            onMediaStateChanged: {
                if (mediaState == MediaState.Started) {
                    isPlaying = true;
                } else if (mediaState == MediaState.Paused || mediaState == MediaState.Stopped) {
                    isPlaying = false;
                }
            }
        }
    ]
}
