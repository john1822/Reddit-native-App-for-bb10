#ifndef REDDITCONTROLLER_H
#define REDDITCONTROLLER_H

#include <QObject>
#include <QString>
#include <QStringList>
#include <QVariant>
#include <QVariantMap>
#include <QVariantList>
#include <QDateTime>
#include <bb/cascades/ArrayDataModel>
#include "RedditService.h"
#include "PlatformIntegration.h"

namespace Reddit {

class RedditController : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bb::cascades::ArrayDataModel* feedModel READ feedModel CONSTANT)
    Q_PROPERTY(bb::cascades::ArrayDataModel* subredditModel READ subredditModel CONSTANT)
    Q_PROPERTY(bb::cascades::ArrayDataModel* searchModel READ searchModel CONSTANT)
    Q_PROPERTY(bb::cascades::ArrayDataModel* commentsModel READ commentsModel CONSTANT)
    Q_PROPERTY(bb::cascades::ArrayDataModel* savedPostsModel READ savedPostsModel CONSTANT)
    Q_PROPERTY(bb::cascades::ArrayDataModel* userPostsModel READ userPostsModel CONSTANT)
    Q_PROPERTY(bb::cascades::ArrayDataModel* recentPostsModel READ recentPostsModel CONSTANT)
    Q_PROPERTY(QStringList recentSubreddits READ recentSubreddits NOTIFY recentSubredditsChanged)
    Q_PROPERTY(bool filterNSFW READ filterNSFW WRITE setFilterNSFW NOTIFY filterSettingsChanged)
    Q_PROPERTY(bool filterSpoilers READ filterSpoilers WRITE setFilterSpoilers NOTIFY filterSettingsChanged)
    Q_PROPERTY(QStringList blacklistedKeywords READ blacklistedKeywords NOTIFY filterSettingsChanged)
    Q_PROPERTY(QStringList blacklistedSubreddits READ blacklistedSubreddits NOTIFY filterSettingsChanged)
    Q_PROPERTY(bool isLoading READ isLoading NOTIFY loadingChanged)
    Q_PROPERTY(bool isLoadingMore READ isLoadingMore NOTIFY loadingMoreChanged)
    Q_PROPERTY(QString statusMessage READ statusMessage NOTIFY statusChanged)
    Q_PROPERTY(QString currentSubreddit READ currentSubreddit NOTIFY currentSubredditChanged)
    Q_PROPERTY(QString currentFeedSort READ currentFeedSort NOTIFY feedSortChanged)
    Q_PROPERTY(QString currentSubSort READ currentSubSort NOTIFY subSortChanged)
    Q_PROPERTY(QString viewMode READ viewMode NOTIFY viewModeChanged)
    Q_PROPERTY(bool dataSaver READ dataSaver WRITE setDataSaver NOTIFY dataSaverChanged)
    Q_PROPERTY(bool hasMoreFeed READ hasMoreFeed NOTIFY paginationChanged)
    Q_PROPERTY(bool hasMoreSubreddit READ hasMoreSubreddit NOTIFY paginationChanged)
    Q_PROPERTY(bool hasMoreSearch READ hasMoreSearch NOTIFY paginationChanged)
    Q_PROPERTY(QVariantMap activePost READ activePost NOTIFY activePostChanged)
    Q_PROPERTY(bool isActivePostSaved READ isActivePostSaved NOTIFY activePostChanged)
    Q_PROPERTY(QString commentSort READ commentSort NOTIFY commentSortChanged)
    Q_PROPERTY(QVariantMap currentSubredditAbout READ currentSubredditAbout NOTIFY subredditAboutChanged)
    Q_PROPERTY(QVariantMap currentUserProfile READ currentUserProfile NOTIFY userProfileChanged)
    Q_PROPERTY(QString currentUser READ currentUser NOTIFY userProfileChanged)
    Q_PROPERTY(QString searchQuery READ searchQuery NOTIFY searchParamsChanged)
    Q_PROPERTY(QString searchSubreddit READ searchSubreddit WRITE setSearchSubreddit NOTIFY searchParamsChanged)
    Q_PROPERTY(QString searchSort READ searchSort WRITE setSearchSort NOTIFY searchParamsChanged)
    Q_PROPERTY(QString searchTimeFilter READ searchTimeFilter WRITE setSearchTimeFilter NOTIFY searchParamsChanged)

    // Phase 6: Active Frame Cover Properties
    Q_PROPERTY(QString coverTitle READ coverTitle NOTIFY coverDataChanged)
    Q_PROPERTY(QString coverSubreddit READ coverSubreddit NOTIFY coverDataChanged)
    Q_PROPERTY(QString coverScore READ coverScore NOTIFY coverDataChanged)
    Q_PROPERTY(QString coverComments READ coverComments NOTIFY coverDataChanged)

    // Feature 9: In-App Cache Manager & Storage Cleaner
    Q_PROPERTY(QString imageCacheSize READ imageCacheSize NOTIFY storageInfoChanged)
    Q_PROPERTY(QString savedDataSize READ savedDataSize NOTIFY storageInfoChanged)
    Q_PROPERTY(QString historyDataSize READ historyDataSize NOTIFY storageInfoChanged)
    Q_PROPERTY(QString totalStorageSize READ totalStorageSize NOTIFY storageInfoChanged)

    // Feature 10: Dynamic Theme & Accent Customization System
    Q_PROPERTY(QString accentColor READ accentColor WRITE setAccentColor NOTIFY themeChanged)
    Q_PROPERTY(QString themeMode READ themeMode WRITE setThemeMode NOTIFY themeChanged)
    Q_PROPERTY(QString backgroundColor READ backgroundColor NOTIFY themeChanged)
    Q_PROPERTY(QString surfaceColor READ surfaceColor NOTIFY themeChanged)
    Q_PROPERTY(QString cardBackgroundColor READ cardBackgroundColor NOTIFY themeChanged)
    Q_PROPERTY(bool isInputFocused READ isInputFocused WRITE setInputFocused NOTIFY inputFocusedChanged)

    // Feature 11: Reddit OAuth 2.0 User Authentication
    Q_PROPERTY(bool isLoggedIn READ isLoggedIn NOTIFY loggedInChanged)
    Q_PROPERTY(QString loggedInUsername READ loggedInUsername NOTIFY loggedInChanged)
    Q_PROPERTY(QVariantMap loggedInUser READ loggedInUser NOTIFY loggedInChanged)
    Q_PROPERTY(bb::cascades::ArrayDataModel* mySubredditsModel READ mySubredditsModel CONSTANT)
    Q_PROPERTY(QString customClientId READ customClientId WRITE setCustomClientId NOTIFY customClientIdChanged)

    // Real-Time Notifications & Live Chat Hubs
    Q_PROPERTY(bb::cascades::ArrayDataModel* notificationsModel READ notificationsModel CONSTANT)
    Q_PROPERTY(bb::cascades::ArrayDataModel* chatMessagesModel READ chatMessagesModel CONSTANT)
    Q_PROPERTY(int unreadNotificationsCount READ unreadNotificationsCount NOTIFY notificationsChanged)
    Q_PROPERTY(QString currentNotificationFilter READ currentNotificationFilter NOTIFY notificationFilterChanged)
    Q_PROPERTY(bool isSendingChatMessage READ isSendingChatMessage NOTIFY sendingChatMessageChanged)

public:
    explicit RedditController(RedditService *service, PlatformIntegration *platform, QObject *parent = 0);
    virtual ~RedditController();

    bool isLoggedIn() const { return m_isLoggedIn; }
    QString loggedInUsername() const { return m_loggedInUsername; }
    QVariantMap loggedInUser() const { return m_loggedInUser; }
    bb::cascades::ArrayDataModel *mySubredditsModel() const { return m_mySubredditsModel; }
    bb::cascades::ArrayDataModel *notificationsModel() const { return m_notificationsModel; }
    bb::cascades::ArrayDataModel *chatMessagesModel() const { return m_chatMessagesModel; }
    int unreadNotificationsCount() const { return m_unreadNotificationsCount; }
    QString currentNotificationFilter() const { return m_currentNotificationFilter; }
    bool isSendingChatMessage() const { return m_isSendingChatMessage; }
    QString customClientId() const { return m_customClientId; }
    void setCustomClientId(const QString &clientId);

    bb::cascades::ArrayDataModel *feedModel() const { return m_feedModel; }
    bb::cascades::ArrayDataModel *subredditModel() const { return m_subredditModel; }
    bb::cascades::ArrayDataModel *searchModel() const { return m_searchModel; }
    bb::cascades::ArrayDataModel *commentsModel() const { return m_commentsModel; }
    bb::cascades::ArrayDataModel *savedPostsModel() const { return m_savedPostsModel; }
    bb::cascades::ArrayDataModel *userPostsModel() const { return m_userPostsModel; }
    bb::cascades::ArrayDataModel *recentPostsModel() const { return m_recentPostsModel; }
    QStringList recentSubreddits() const { return m_recentSubreddits; }
    bool filterNSFW() const { return m_filterNSFW; }
    bool filterSpoilers() const { return m_filterSpoilers; }
    QStringList blacklistedKeywords() const { return m_blacklistedKeywords; }
    QStringList blacklistedSubreddits() const { return m_blacklistedSubreddits; }
    QString imageCacheSize() const { return m_imageCacheSize; }
    QString savedDataSize() const { return m_savedDataSize; }
    QString historyDataSize() const { return m_historyDataSize; }
    QString totalStorageSize() const { return m_totalStorageSize; }
    QString accentColor() const { return m_accentColor; }
    QString themeMode() const { return m_themeMode; }
    QString backgroundColor() const { return (m_themeMode == "slate") ? "#121214" : "#000000"; }
    QString surfaceColor() const { return (m_themeMode == "slate") ? "#1E1E22" : "#111111"; }
    QString cardBackgroundColor() const { return (m_themeMode == "slate") ? "#25252A" : "#18181A"; }
    bool isInputFocused() const { return m_isInputFocused; }
    Q_INVOKABLE void setInputFocused(bool focused);

    bool isLoading() const { return m_isLoading; }
    bool isLoadingMore() const { return m_isLoadingMore; }
    QString statusMessage() const { return m_statusMessage; }
    QString currentSubreddit() const { return m_currentSubreddit; }
    QString currentFeedSort() const { return m_feedSort; }
    QString currentSubSort() const { return m_subSort; }
    QString viewMode() const { return m_viewMode; }
    bool dataSaver() const { return m_dataSaver; }
    bool hasMoreFeed() const { return !m_feedAfterToken.isEmpty(); }
    bool hasMoreSubreddit() const { return !m_subAfterToken.isEmpty(); }
    bool hasMoreSearch() const { return !m_searchAfterToken.isEmpty(); }
    QVariantMap activePost() const { return m_activePost; }
    bool isActivePostSaved() const;
    QString commentSort() const { return m_commentSort; }
    QVariantMap currentSubredditAbout() const { return m_currentSubredditAbout; }
    QVariantMap currentUserProfile() const { return m_currentUserProfile; }
    QString currentUser() const { return m_currentUser; }
    QString searchQuery() const { return m_searchQuery; }
    QString searchSubreddit() const { return m_searchSubreddit; }
    QString searchSort() const { return m_searchSort; }
    QString searchTimeFilter() const { return m_searchTimeFilter; }

    QString coverTitle() const { return m_coverTitle; }
    QString coverSubreddit() const { return m_coverSubreddit; }
    QString coverScore() const { return m_coverScore; }
    QString coverComments() const { return m_coverComments; }

    Q_INVOKABLE void loadHomeFeed();
    Q_INVOKABLE void loadPopularFeed();
    Q_INVOKABLE void setFeedSort(const QString &sort, const QString &timeFilter = QString());
    Q_INVOKABLE void loadSubreddit(const QString &subreddit);
    Q_INVOKABLE void setSubredditSort(const QString &sort, const QString &timeFilter = QString());
    Q_INVOKABLE void loadCurrentSubredditAbout();
    Q_INVOKABLE void loadMoreFeed();
    Q_INVOKABLE void loadMoreSubreddit();
    Q_INVOKABLE void loadMoreSearch();
    Q_INVOKABLE void loadPost(const QString &postId);
    Q_INVOKABLE void loadCommentsWithSort(const QString &sort);
    Q_INVOKABLE void loadUserProfile(const QString &username);
    Q_INVOKABLE void search(const QString &query);
    Q_INVOKABLE void searchWithFilters(const QString &query, const QString &subreddit, const QString &sort, const QString &timeFilter);
    Q_INVOKABLE void searchInCurrentSubreddit(const QString &query);
    Q_INVOKABLE void setSearchSubreddit(const QString &sub);
    Q_INVOKABLE void setSearchSort(const QString &sort);
    Q_INVOKABLE void setSearchTimeFilter(const QString &time);
    Q_INVOKABLE void setActivePostFromMap(const QVariantMap &postMap);
    Q_INVOKABLE void openBrowser(const QString &url);
    Q_INVOKABLE void shareUrl(const QString &url, const QString &title);
    Q_INVOKABLE void toggleComment(int index);

    // Phase 4: View Mode Switcher (Card vs Compact)
    Q_INVOKABLE void toggleViewMode();
    Q_INVOKABLE void setViewMode(const QString &mode);

    // Phase 7: Data Saver Mode
    Q_INVOKABLE void toggleDataSaver();
    Q_INVOKABLE void setDataSaver(bool enabled);

    // Phase 5: Deep Discussion Navigation & Spoilers
    Q_INVOKABLE int getNextRootCommentIndex(int currentIndex) const;
    Q_INVOKABLE int getPreviousRootCommentIndex(int currentIndex) const;
    Q_INVOKABLE void toggleSpoiler(int index);
    Q_INVOKABLE void togglePostSpoiler();

    // Phase 3: Offline Saved Posts / Bookmarks
    Q_INVOKABLE bool isPostSaved(const QString &postId) const;
    Q_INVOKABLE void toggleSavePost(const QVariantMap &postMap);
    Q_INVOKABLE void loadSavedPosts();
    Q_INVOKABLE void removeSavedPost(const QString &postId);

    // Browsing History & Recently Visited Subreddits
    Q_INVOKABLE void clearRecentSubreddits();
    Q_INVOKABLE void clearRecentPosts();
    Q_INVOKABLE void removeRecentSubreddit(const QString &sub);
    Q_INVOKABLE void removeRecentPost(const QString &postId);

    // Feature 8: Content Filter & Subreddit/Keyword Blacklist
    Q_INVOKABLE void setFilterNSFW(bool enabled);
    Q_INVOKABLE void setFilterSpoilers(bool enabled);
    Q_INVOKABLE void addBlacklistedKeyword(const QString &keyword);
    Q_INVOKABLE void removeBlacklistedKeyword(const QString &keyword);
    Q_INVOKABLE void addBlacklistedSubreddit(const QString &subreddit);
    Q_INVOKABLE void removeBlacklistedSubreddit(const QString &subreddit);
    Q_INVOKABLE void clearBlacklist();

    // Feature 9: In-App Cache Manager & Storage Cleaner
    Q_INVOKABLE void clearImageCache();
    Q_INVOKABLE void clearAllCache();
    Q_INVOKABLE void refreshStorageInfo();

    // Feature 10: Dynamic Theme & Accent Customization System
    Q_INVOKABLE void setAccentColor(const QString &color);
    Q_INVOKABLE void setThemeMode(const QString &mode);
    Q_INVOKABLE void resetTheme();

    // Feature 11: Reddit OAuth 2.0 User Authentication
    Q_INVOKABLE QString getOAuthAuthorizationUrl(const QString &customClientId = "") const;
    Q_INVOKABLE void exchangeOAuthCode(const QString &code, const QString &customClientId = "", const QString &redirectUri = "", const QString &clientSecret = "");
    Q_INVOKABLE void loginWithPassword(const QString &username, const QString &password, const QString &customClientId = "", const QString &customClientSecret = "");
    Q_INVOKABLE void loginWithDirectToken(const QString &accessToken, const QString &refreshToken = "", const QString &username = "");
    Q_INVOKABLE void logout();
    Q_INVOKABLE void loadMyAccount();
    Q_INVOKABLE void loadMySubreddits();
    Q_INVOKABLE void refreshSession();

    // Real-Time Notifications Hub
    Q_INVOKABLE void loadNotifications(const QString &filter = "inbox");
    Q_INVOKABLE void markNotificationRead(const QString &id);
    Q_INVOKABLE void markAllNotificationsRead();

    // Live Chat & Direct Messages Hub
    Q_INVOKABLE void loadChatMessages();
    Q_INVOKABLE void sendChatMessage(const QString &to, const QString &subject, const QString &text);
    Q_INVOKABLE void startChatPoll();
    Q_INVOKABLE void stopChatPoll();

signals:
    void loadingChanged(bool loading);
    void loadingMoreChanged(bool loadingMore);
    void statusChanged(const QString &status);
    void currentSubredditChanged(const QString &subreddit);
    void feedSortChanged(const QString &sort);
    void subSortChanged(const QString &sort);
    void commentSortChanged(const QString &sort);
    void searchParamsChanged();
    void userProfileChanged();
    void recentSubredditsChanged();
    void recentPostsChanged();
    void filterSettingsChanged();
    void storageInfoChanged();
    void themeChanged();
    void viewModeChanged(const QString &mode);
    void dataSaverChanged(bool enabled);
    void paginationChanged();
    void activePostChanged();
    void postDetailsReady();
    void savedPostsChanged();
    void coverDataChanged();
    void subredditAboutChanged();
    void loggedInChanged();
    void customClientIdChanged();
    void inputFocusedChanged();
    void oauthLoginSucceeded(const QString &username);
    void oauthLoginFailed(const QString &error);
    void notificationsChanged();
    void notificationFilterChanged();
    void chatMessagesChanged();
    void sendingChatMessageChanged();
    void chatMessageSent(bool success, const QString &status);

public slots:
    void onHomeLoaded(Reddit::RedditListing *listing);
    void onSubredditLoaded(Reddit::RedditListing *listing);
    void onSubredditAboutLoaded(const QVariantMap &aboutData);
    void onUserAboutLoaded(const QVariantMap &userData);
    void onUserSubmittedLoaded(Reddit::RedditListing *listing);
    void onPostLoaded(Reddit::RedditPost *post);
    void onCommentsLoaded(Reddit::RedditListing *listing);
    void onSearchResults(Reddit::RedditListing *listing);
    void onMeLoaded(const QVariantMap &meData);
    void onMySubredditsLoaded(Reddit::RedditListing *listing);
    void onNotificationsLoaded(Reddit::RedditListing *listing);
    void onChatMessagesLoaded(Reddit::RedditListing *listing);
    void onChatMessageSent(bool success, const QString &status);
    void onNotificationPollTimeout();
    void onChatPollTimeout();
    void onUserTokenAcquired(const QString &accessToken, const QString &refreshToken, int expiresIn, const QString &scope);
    void onUserTokenFailed(const QString &error);
    void onUserTokenRefreshed(const QString &accessToken, int expiresIn);
    void onError(const QString &error);

private:
    void setLoading(bool loading, const QString &status = QString());
    QVariantMap postToMap(Reddit::RedditPost *post);
    QVariantMap commentToMap(Reddit::RedditComment *comment);
    QString formatTimeAgo(const QDateTime &dt);
    QString getDepthColor(int depth);
    void savePostsToDisk();
    void addPostToHistory(const QVariantMap &postMap);
    void addSubredditToHistory(const QString &subreddit);
    void saveHistoryToDisk();
    void loadHistory();
    void loadSessionFromDisk();
    void saveSessionToDisk();
    bool isPostBlocked(Reddit::RedditPost *post) const;
    bool isPostMapBlocked(const QVariantMap &post) const;
    void reapplyContentFilters();
    void saveFilterSettingsToDisk();
    void loadFilterSettings();
    QString formatBytes(qint64 bytes) const;
    void loadThemeSettings();
    void saveThemeSettingsToDisk();

    RedditService *m_service;
    PlatformIntegration *m_platform;
    bb::cascades::ArrayDataModel *m_feedModel;
    bb::cascades::ArrayDataModel *m_subredditModel;
    bb::cascades::ArrayDataModel *m_searchModel;
    bb::cascades::ArrayDataModel *m_commentsModel;
    bb::cascades::ArrayDataModel *m_savedPostsModel;
    bb::cascades::ArrayDataModel *m_userPostsModel;
    bb::cascades::ArrayDataModel *m_recentPostsModel;
    bb::cascades::ArrayDataModel *m_mySubredditsModel;
    bb::cascades::ArrayDataModel *m_notificationsModel;
    bb::cascades::ArrayDataModel *m_chatMessagesModel;

    bool m_isLoggedIn;
    QString m_loggedInUsername;
    QVariantMap m_loggedInUser;
    QString m_customClientId;
    int m_unreadNotificationsCount;
    QString m_currentNotificationFilter;
    bool m_isSendingChatMessage;
    QTimer *m_notificationPollTimer;
    QTimer *m_chatPollTimer;

    bool m_isLoading;
    bool m_isLoadingMore;
    QString m_statusMessage;
    QString m_currentSubreddit;
    QString m_feedSort;
    QString m_feedTimeFilter;
    QString m_subSort;
    QString m_subTimeFilter;
    QString m_commentSort;
    QString m_viewMode; // "compact" or "card"
    bool m_dataSaver;
    bool m_filterNSFW;
    bool m_filterSpoilers;
    QStringList m_blacklistedKeywords;
    QStringList m_blacklistedSubreddits;
    QString m_imageCacheSize;
    QString m_savedDataSize;
    QString m_historyDataSize;
    QString m_totalStorageSize;
    QString m_accentColor;
    QString m_themeMode;
    QString m_searchQuery;
    QString m_searchSubreddit;
    QString m_searchSort;
    QString m_searchTimeFilter;
    QString m_feedAfterToken;
    QString m_subAfterToken;
    QString m_searchAfterToken;
    QVariantMap m_activePost;
    QStringList m_savedPostIds;
    QStringList m_recentSubreddits;
    QVariantMap m_currentSubredditAbout;
    QVariantMap m_currentUserProfile;
    QString m_currentUser;

    QString m_coverTitle;
    QString m_coverSubreddit;
    QString m_coverScore;
    QString m_coverComments;
    bool m_isInputFocused;
};

} // namespace Reddit

#endif // REDDITCONTROLLER_H
