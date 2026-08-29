TARGET = BB10RedditClient
TEMPLATE = app

QT += core gui network declarative

CONFIG += c++11 blackberry cascades

INCLUDEPATH += . \
    compatibility \
    network \
    platform \
    reddit \
    reddit/Models \
    reddit/Repository \
    reddit/adapters \
    reddit/adapters/media \
    reddit/auth \
    storage \
    ui \
    ui/components \
    ui/components/comments \
    ui/components/feeds \
    ui/components/post \
    ui/components/web

SOURCES += \
    src/main.cpp \
    compatibility/Encoding.cpp \
    compatibility/JsonParser.cpp \
    compatibility/UrlBuilder.cpp \
    network/HttpClient.cpp \
    network/NetworkError.cpp \
    network/NetworkManager.cpp \
    platform/PlatformIntegration.cpp \
    reddit/RedditService.cpp \
    reddit/RedditController.cpp \
    reddit/Models/RedditAuthSession.cpp \
    reddit/Models/RedditComment.cpp \
    reddit/Models/RedditListing.cpp \
    reddit/Models/RedditMedia.cpp \
    reddit/Models/RedditPost.cpp \
    reddit/Models/RedditSubreddit.cpp \
    reddit/Models/RedditUser.cpp \
    reddit/Repository/RedditRepository.cpp \
    reddit/adapters/RedditApiAdapter.cpp \
    reddit/adapters/media/RedditMediaAdapter.cpp \
    reddit/auth/RedditAuthAdapter.cpp \
    storage/CacheStore.cpp \
    storage/SessionStore.cpp \
    storage/SettingsStore.cpp \
    ui/components/comments/CommentTree.cpp \
    ui/components/feeds/FeedListingComponent.cpp \
    ui/components/feeds/HomeFeedComponent.cpp \
    ui/components/feeds/SubredditFeedComponent.cpp \
    ui/components/post/PostPage.cpp \
    ui/components/web/LightweightWebComponent.cpp \
    ui/components/WebImageView.cpp

HEADERS += \
    compatibility/Encoding.h \
    compatibility/JsonParser.h \
    compatibility/UrlBuilder.h \
    network/HttpClient.h \
    network/NetworkError.h \
    network/NetworkManager.h \
    platform/PlatformIntegration.h \
    reddit/RedditService.h \
    reddit/RedditController.h \
    reddit/Models/RedditAuthSession.h \
    reddit/Models/RedditComment.h \
    reddit/Models/RedditListing.h \
    reddit/Models/RedditMedia.h \
    reddit/Models/RedditPost.h \
    reddit/Models/RedditSubreddit.h \
    reddit/Models/RedditUser.h \
    reddit/Repository/RedditRepository.h \
    reddit/adapters/IRedditApiAdapter.h \
    reddit/adapters/RedditApiAdapter.h \
    reddit/adapters/media/RedditMediaAdapter.h \
    reddit/auth/RedditAuthAdapter.h \
    storage/CacheStore.h \
    storage/SessionStore.h \
    storage/SettingsStore.h \
    ui/components/comments/CommentTree.h \
    ui/components/feeds/FeedListingComponent.h \
    ui/components/feeds/HomeFeedComponent.h \
    ui/components/feeds/SubredditFeedComponent.h \
    ui/components/post/PostPage.h \
    ui/components/web/LightweightWebComponent.h \
    ui/components/WebImageView.h

LIBS += -lbbcascades -lbbsystem -lbbplatform -lbbmultimedia -lQtDeclarative -lQtScript -lQtNetwork -lQtGui -lQtCore -lbb -lbbdata