#include "RedditController.h"
#include "RedditPost.h"
#include "RedditComment.h"
#include "RedditListing.h"
#include "RedditUser.h"
#include "RedditSubreddit.h"
#include "Encoding.h"
#include "HttpClient.h"
#include <QUrl>
#include <QDateTime>
#include <QSettings>
#include <QTimer>
#include <QDebug>

using namespace Reddit;

static const char* REDDIT_DEFAULT_CLIENT_ID = "ohXpoqrZYub1kg";

RedditController::RedditController(RedditService *service, PlatformIntegration *platform, QObject *parent)
    : QObject(parent)
    , m_service(service)
    , m_platform(platform)
    , m_feedModel(new bb::cascades::ArrayDataModel(this))
    , m_subredditModel(new bb::cascades::ArrayDataModel(this))
    , m_searchModel(new bb::cascades::ArrayDataModel(this))
    , m_commentsModel(new bb::cascades::ArrayDataModel(this))
    , m_savedPostsModel(new bb::cascades::ArrayDataModel(this))
    , m_userPostsModel(new bb::cascades::ArrayDataModel(this))
    , m_recentPostsModel(new bb::cascades::ArrayDataModel(this))
    , m_mySubredditsModel(new bb::cascades::ArrayDataModel(this))
    , m_notificationsModel(new bb::cascades::ArrayDataModel(this))
    , m_chatMessagesModel(new bb::cascades::ArrayDataModel(this))
    , m_isLoggedIn(false)
    , m_loggedInUsername("")
    , m_customClientId("")
    , m_unreadNotificationsCount(0)
    , m_currentNotificationFilter("inbox")
    , m_isSendingChatMessage(false)
    , m_notificationPollTimer(new QTimer(this))
    , m_chatPollTimer(new QTimer(this))
    , m_isLoading(false)
    , m_isLoadingMore(false)
    , m_statusMessage("")
    , m_currentSubreddit("gadgets")
    , m_feedSort("hot")
    , m_feedTimeFilter("")
    , m_subSort("hot")
    , m_subTimeFilter("")
    , m_commentSort("confidence")
    , m_viewMode("card")
    , m_dataSaver(false)
    , m_filterNSFW(false)
    , m_filterSpoilers(true)
    , m_accentColor("#FF4500")
    , m_themeMode("amoled")
    , m_searchQuery("")
    , m_searchSubreddit("")
    , m_searchSort("relevance")
    , m_searchTimeFilter("all")
    , m_feedAfterToken("")
    , m_subAfterToken("")
    , m_searchAfterToken("")
    , m_coverTitle("Reddit for BlackBerry 10")
    , m_coverSubreddit("r/gadgets")
    , m_coverScore("")
    , m_coverComments("")
    , m_isInputFocused(false)
{
    if (m_service) {
        connect(m_service, SIGNAL(homeLoaded(Reddit::RedditListing*)), this, SLOT(onHomeLoaded(Reddit::RedditListing*)));
        connect(m_service, SIGNAL(subredditLoaded(Reddit::RedditListing*)), this, SLOT(onSubredditLoaded(Reddit::RedditListing*)));
        connect(m_service, SIGNAL(subredditAboutLoaded(QVariantMap)), this, SLOT(onSubredditAboutLoaded(QVariantMap)));
        connect(m_service, SIGNAL(userAboutLoaded(QVariantMap)), this, SLOT(onUserAboutLoaded(QVariantMap)));
        connect(m_service, SIGNAL(userSubmittedLoaded(Reddit::RedditListing*)), this, SLOT(onUserSubmittedLoaded(Reddit::RedditListing*)));
        connect(m_service, SIGNAL(postLoaded(Reddit::RedditPost*)), this, SLOT(onPostLoaded(Reddit::RedditPost*)));
        connect(m_service, SIGNAL(commentsLoaded(Reddit::RedditListing*)), this, SLOT(onCommentsLoaded(Reddit::RedditListing*)));
        connect(m_service, SIGNAL(searchLoaded(Reddit::RedditListing*)), this, SLOT(onSearchResults(Reddit::RedditListing*)));
        connect(m_service, SIGNAL(meLoaded(QVariantMap)), this, SLOT(onMeLoaded(QVariantMap)));
        connect(m_service, SIGNAL(mySubredditsLoaded(Reddit::RedditListing*)), this, SLOT(onMySubredditsLoaded(Reddit::RedditListing*)));
        connect(m_service, SIGNAL(notificationsLoaded(Reddit::RedditListing*)), this, SLOT(onNotificationsLoaded(Reddit::RedditListing*)));
        connect(m_service, SIGNAL(chatMessagesLoaded(Reddit::RedditListing*)), this, SLOT(onChatMessagesLoaded(Reddit::RedditListing*)));
        connect(m_service, SIGNAL(messageSent(bool,QString)), this, SLOT(onChatMessageSent(bool,QString)));
        connect(m_service, SIGNAL(error(QString)), this, SLOT(onError(QString)));

        if (m_service->httpClient()) {
            connect(m_service->httpClient(), SIGNAL(userTokenAcquired(QString,QString,int,QString)),
                    this, SLOT(onUserTokenAcquired(QString,QString,int,QString)));
            connect(m_service->httpClient(), SIGNAL(userTokenFailed(QString)),
                    this, SLOT(onUserTokenFailed(QString)));
            connect(m_service->httpClient(), SIGNAL(userTokenRefreshed(QString,int)),
                    this, SLOT(onUserTokenRefreshed(QString,int)));
        }
    }

    connect(m_notificationPollTimer, SIGNAL(timeout()), this, SLOT(onNotificationPollTimeout()));
    m_notificationPollTimer->setInterval(45000);
    m_notificationPollTimer->start();

    connect(m_chatPollTimer, SIGNAL(timeout()), this, SLOT(onChatPollTimeout()));
    m_chatPollTimer->setInterval(6000);

    QSettings settings("BB10Dev", "BB10RedditClient");
    m_viewMode = settings.value("view_mode", "card").toString();
    m_dataSaver = settings.value("data_saver", false).toBool();
    m_customClientId = settings.value("custom_client_id", "").toString();

    loadThemeSettings();
    loadSessionFromDisk();
    loadSavedPosts();
    loadHistory();
    loadFilterSettings();
    refreshStorageInfo();
}

RedditController::~RedditController()
{
}

void RedditController::setInputFocused(bool focused)
{
    if (m_isInputFocused != focused) {
        m_isInputFocused = focused;
        emit inputFocusedChanged();
    }
}

void RedditController::setLoading(bool loading, const QString &status)
{
    m_isLoading = loading;
    m_statusMessage = status;
    emit loadingChanged(m_isLoading);
    emit statusChanged(m_statusMessage);
}

void RedditController::loadHomeFeed()
{
    setFeedSort("hot", QString());
}

void RedditController::loadPopularFeed()
{
    m_feedSort = "popular";
    emit feedSortChanged(m_feedSort);
    m_feedAfterToken = "";
    emit paginationChanged();
    setLoading(true, "Fetching Popular posts...");
    if (m_service) {
        m_service->loadPopular(25);
    }
}

void RedditController::setFeedSort(const QString &sort, const QString &timeFilter)
{
    m_feedSort = sort;
    m_feedTimeFilter = timeFilter;
    emit feedSortChanged(m_feedSort);
    m_feedAfterToken = "";
    emit paginationChanged();

    setLoading(true, QString("Fetching %1 posts...").arg(sort));
    if (m_service) {
        m_service->loadSortedFeed(sort, timeFilter, QString(), 25);
    }
}

void RedditController::loadMoreFeed()
{
    if (m_isLoading || m_isLoadingMore || m_feedAfterToken.isEmpty()) return;

    m_isLoadingMore = true;
    emit loadingMoreChanged(true);
    setLoading(true, "Loading more posts...");

    if (m_service) {
        if (m_feedSort == "popular") {
            m_service->loadSortedSubreddit("popular", "hot", QString(), m_feedAfterToken, 25);
        } else {
            m_service->loadSortedFeed(m_feedSort, m_feedTimeFilter, m_feedAfterToken, 25);
        }
    }
}

void RedditController::loadSubreddit(const QString &subreddit)
{
    QString clean = subreddit;
    if (clean.startsWith("r/")) {
        clean = clean.mid(2);
    }
    m_currentSubreddit = clean;
    emit currentSubredditChanged(m_currentSubreddit);

    addSubredditToHistory(clean);

    loadCurrentSubredditAbout();
    setSubredditSort("hot", QString());
}

void RedditController::loadCurrentSubredditAbout()
{
    if (m_service && !m_currentSubreddit.isEmpty()) {
        m_service->loadSubredditAbout(m_currentSubreddit);
    }
}

void RedditController::onSubredditAboutLoaded(const QVariantMap &aboutData)
{
    m_currentSubredditAbout = aboutData;
    emit subredditAboutChanged();
}

void RedditController::setSubredditSort(const QString &sort, const QString &timeFilter)
{
    m_subSort = sort;
    m_subTimeFilter = timeFilter;
    emit subSortChanged(m_subSort);
    m_subAfterToken = "";
    emit paginationChanged();

    setLoading(true, QString("Loading r/%1 (%2)...").arg(m_currentSubreddit).arg(sort));
    if (m_service) {
        m_service->loadSortedSubreddit(m_currentSubreddit, sort, timeFilter, QString(), 25);
    }
}

void RedditController::loadMoreSubreddit()
{
    if (m_isLoading || m_isLoadingMore || m_subAfterToken.isEmpty()) return;

    m_isLoadingMore = true;
    emit loadingMoreChanged(true);
    setLoading(true, "Loading more subreddit posts...");

    if (m_service) {
        m_service->loadSortedSubreddit(m_currentSubreddit, m_subSort, m_subTimeFilter, m_subAfterToken, 25);
    }
}

void RedditController::loadPost(const QString &postId)
{
    setLoading(true, "Loading comments...");
    m_commentsModel->clear();
    QVariantMap headerPost = m_activePost;
    headerPost["isPostHeader"] = true;
    m_commentsModel->append(headerPost);

    if (m_service) {
        m_service->loadComments(postId, m_commentSort, 50);
    }
}

void RedditController::loadCommentsWithSort(const QString &sort)
{
    m_commentSort = sort;
    emit commentSortChanged(m_commentSort);

    QString postId = m_activePost.value("id").toString();
    if (!postId.isEmpty()) {
        loadPost(postId);
    }
}

void RedditController::loadUserProfile(const QString &username)
{
    QString cleanUser = username.trimmed();
    if (cleanUser.startsWith("u/")) cleanUser = cleanUser.mid(2);
    if (cleanUser.isEmpty()) return;

    m_currentUser = cleanUser;
    m_currentUserProfile.clear();
    m_currentUserProfile["username"] = cleanUser;
    m_userPostsModel->clear();
    emit userProfileChanged();

    setLoading(true, QString("Loading u/%1...").arg(cleanUser));
    if (m_service) {
        m_service->loadUserAbout(cleanUser);
        m_service->loadUserSubmitted(cleanUser, 25);
    }
}

void RedditController::search(const QString &query)
{
    searchWithFilters(query, m_searchSubreddit, m_searchSort, m_searchTimeFilter);
}

void RedditController::searchWithFilters(const QString &query, const QString &subreddit, const QString &sort, const QString &timeFilter)
{
    if (query.trimmed().isEmpty()) return;

    m_searchQuery = query.trimmed();
    m_searchSubreddit = subreddit.trimmed();
    m_searchSort = sort.isEmpty() ? "relevance" : sort;
    m_searchTimeFilter = timeFilter.isEmpty() ? "all" : timeFilter;
    m_searchAfterToken = "";
    emit searchParamsChanged();
    emit paginationChanged();

    QString scopeDesc = m_searchSubreddit.isEmpty() ? "Reddit" : ("r/" + m_searchSubreddit);
    setLoading(true, QString("Searching %1 for \"%2\"...").arg(scopeDesc).arg(m_searchQuery));
    if (m_service) {
        m_service->search(m_searchQuery, m_searchSubreddit, m_searchSort, m_searchTimeFilter, QString(), 25);
    }
}

void RedditController::searchInCurrentSubreddit(const QString &query)
{
    searchWithFilters(query, m_currentSubreddit, "relevance", "all");
}

void RedditController::setSearchSubreddit(const QString &sub)
{
    if (m_searchSubreddit != sub) {
        m_searchSubreddit = sub;
        emit searchParamsChanged();
        if (!m_searchQuery.isEmpty()) {
            searchWithFilters(m_searchQuery, m_searchSubreddit, m_searchSort, m_searchTimeFilter);
        }
    }
}

void RedditController::setSearchSort(const QString &sort)
{
    if (m_searchSort != sort) {
        m_searchSort = sort;
        emit searchParamsChanged();
        if (!m_searchQuery.isEmpty()) {
            searchWithFilters(m_searchQuery, m_searchSubreddit, m_searchSort, m_searchTimeFilter);
        }
    }
}

void RedditController::setSearchTimeFilter(const QString &time)
{
    if (m_searchTimeFilter != time) {
        m_searchTimeFilter = time;
        emit searchParamsChanged();
        if (!m_searchQuery.isEmpty()) {
            searchWithFilters(m_searchQuery, m_searchSubreddit, m_searchSort, m_searchTimeFilter);
        }
    }
}

void RedditController::loadMoreSearch()
{
    if (m_isLoading || m_isLoadingMore || m_searchAfterToken.isEmpty() || m_searchQuery.isEmpty()) return;

    m_isLoadingMore = true;
    emit loadingMoreChanged(true);
    setLoading(true, "Loading more results...");

    if (m_service) {
        m_service->search(m_searchQuery, m_searchSubreddit, m_searchSort, m_searchTimeFilter, m_searchAfterToken, 25);
    }
}

void RedditController::toggleViewMode()
{
    if (m_viewMode == "card") {
        setViewMode("compact");
    } else {
        setViewMode("card");
    }
}

void RedditController::setViewMode(const QString &mode)
{
    if (m_viewMode != mode) {
        m_viewMode = mode;
        QSettings settings("BB10Dev", "BB10RedditClient");
        settings.setValue("view_mode", m_viewMode);
        emit viewModeChanged(m_viewMode);
    }
}

void RedditController::toggleDataSaver()
{
    setDataSaver(!m_dataSaver);
}

void RedditController::setDataSaver(bool enabled)
{
    if (m_dataSaver != enabled) {
        m_dataSaver = enabled;
        QSettings settings("BB10Dev", "BB10RedditClient");
        settings.setValue("data_saver", m_dataSaver);
        emit dataSaverChanged(m_dataSaver);
    }
}

int RedditController::getNextRootCommentIndex(int currentIndex) const
{
    int start = currentIndex + 1;
    if (start < 1) start = 1;
    for (int i = start; i < m_commentsModel->size(); ++i) {
        QVariant var = m_commentsModel->value(i);
        if (var.canConvert<QVariantMap>()) {
            QVariantMap map = var.toMap();
            if (map.value("depth", 0).toInt() == 0 && !map.value("isPostHeader", false).toBool()) {
                return i;
            }
        }
    }
    return -1;
}

int RedditController::getPreviousRootCommentIndex(int currentIndex) const
{
    int start = currentIndex - 1;
    if (start >= m_commentsModel->size()) start = m_commentsModel->size() - 1;
    for (int i = start; i >= 1; --i) {
        QVariant var = m_commentsModel->value(i);
        if (var.canConvert<QVariantMap>()) {
            QVariantMap map = var.toMap();
            if (map.value("depth", 0).toInt() == 0 && !map.value("isPostHeader", false).toBool()) {
                return i;
            }
        }
    }
    return -1;
}

void RedditController::toggleSpoiler(int index)
{
    if (index <= 0 || index >= m_commentsModel->size()) return;
    QVariant var = m_commentsModel->value(index);
    if (var.canConvert<QVariantMap>()) {
        QVariantMap map = var.toMap();
        bool showSpoiler = map.value("showSpoiler", false).toBool();
        map["showSpoiler"] = !showSpoiler;
        m_commentsModel->replace(index, map);
    }
}

void RedditController::togglePostSpoiler()
{
    bool showSpoiler = m_activePost.value("showSpoiler", false).toBool();
    m_activePost["showSpoiler"] = !showSpoiler;
    emit activePostChanged();

    // Update item 0 in commentsModel as well
    if (m_commentsModel->size() > 0) {
        QVariantMap headerPost = m_activePost;
        headerPost["isPostHeader"] = true;
        m_commentsModel->replace(0, headerPost);
    }
}

void RedditController::setActivePostFromMap(const QVariantMap &postMap)
{
    m_activePost = postMap;
    emit activePostChanged();

    addPostToHistory(postMap);

    m_commentsModel->clear();
    QVariantMap headerPost = m_activePost;
    headerPost["isPostHeader"] = true;
    m_commentsModel->append(headerPost);

    QString postId = postMap.value("id").toString();
    if (!postId.isEmpty()) {
        loadPost(postId);
    }
}

void RedditController::openBrowser(const QString &url)
{
    if (m_platform && !url.isEmpty()) {
        m_platform->openExternalUrl(url);
    }
}

void RedditController::shareUrl(const QString &url, const QString &title)
{
    if (m_platform && !url.isEmpty()) {
        m_platform->share(title + "\n" + url, title, url);
    }
}

void RedditController::toggleComment(int index)
{
    if (index <= 0 || index >= m_commentsModel->size()) return;

    QVariant var = m_commentsModel->value(index);
    if (var.canConvert<QVariantMap>()) {
        QVariantMap map = var.toMap();
        bool isCollapsed = map.value("isCollapsed", false).toBool();
        map["isCollapsed"] = !isCollapsed;
        m_commentsModel->replace(index, map);
    }
}

bool RedditController::isActivePostSaved() const
{
    QString id = m_activePost.value("id").toString();
    return isPostSaved(id);
}

bool RedditController::isPostSaved(const QString &postId) const
{
    if (postId.isEmpty()) return false;
    return m_savedPostIds.contains(postId);
}

void RedditController::toggleSavePost(const QVariantMap &postMap)
{
    QString id = postMap.value("id").toString();
    if (id.isEmpty()) return;

    if (m_savedPostIds.contains(id)) {
        removeSavedPost(id);
    } else {
        m_savedPostIds.append(id);
        m_savedPostsModel->insert(0, postMap);
        savePostsToDisk();
        emit activePostChanged();
        emit savedPostsChanged();
    }
}

void RedditController::removeSavedPost(const QString &postId)
{
    if (postId.isEmpty() || !m_savedPostIds.contains(postId)) return;

    m_savedPostIds.removeAll(postId);
    for (int i = 0; i < m_savedPostsModel->size(); ++i) {
        QVariant var = m_savedPostsModel->value(i);
        if (var.toMap().value("id").toString() == postId) {
            m_savedPostsModel->removeAt(i);
            break;
        }
    }
    savePostsToDisk();
    emit activePostChanged();
    emit savedPostsChanged();
}

void RedditController::loadSavedPosts()
{
    m_savedPostsModel->clear();
    m_savedPostIds.clear();

    QSettings settings("BB10Dev", "BB10RedditClient");
    if (settings.contains("saved_posts")) {
        QVariant val = settings.value("saved_posts");
        if (val.canConvert<QVariantList>()) {
            QVariantList list = val.toList();
            for (int i = 0; i < list.size(); ++i) {
                QVariant itemVar = list.at(i);
                if (itemVar.canConvert<QVariantMap>()) {
                    QVariantMap map = itemVar.toMap();
                    QString id = map.value("id").toString();
                    if (!id.isEmpty()) {
                        m_savedPostIds.append(id);
                        m_savedPostsModel->append(map);
                    }
                }
            }
        }
    }
}

void RedditController::savePostsToDisk()
{
    QSettings settings("BB10Dev", "BB10RedditClient");
    QVariantList list;
    for (int i = 0; i < m_savedPostsModel->size(); ++i) {
        list.append(m_savedPostsModel->value(i));
    }
    settings.setValue("saved_posts", list);
}

void RedditController::loadHistory()
{
    QSettings settings("BB10Dev", "BB10RedditClient");
    m_recentSubreddits = settings.value("recent_subreddits").toStringList();
    emit recentSubredditsChanged();

    QVariantList postsList = settings.value("recent_posts").toList();
    m_recentPostsModel->clear();
    for (int i = 0; i < postsList.size(); ++i) {
        m_recentPostsModel->append(postsList.at(i).toMap());
    }
    emit recentPostsChanged();
}

void RedditController::saveHistoryToDisk()
{
    QSettings settings("BB10Dev", "BB10RedditClient");
    settings.setValue("recent_subreddits", m_recentSubreddits);

    QVariantList list;
    for (int i = 0; i < m_recentPostsModel->size(); ++i) {
        list.append(m_recentPostsModel->value(i));
    }
    settings.setValue("recent_posts", list);
}

void RedditController::addSubredditToHistory(const QString &subreddit)
{
    QString clean = subreddit.trimmed();
    if (clean.startsWith("r/")) clean = clean.mid(2);
    if (clean.isEmpty()) return;

    m_recentSubreddits.removeAll(clean);
    m_recentSubreddits.prepend(clean);
    while (m_recentSubreddits.size() > 20) {
        m_recentSubreddits.removeLast();
    }
    saveHistoryToDisk();
    emit recentSubredditsChanged();
}

void RedditController::addPostToHistory(const QVariantMap &postMap)
{
    QString postId = postMap.value("id").toString();
    if (postId.isEmpty()) return;

    for (int i = 0; i < m_recentPostsModel->size(); ++i) {
        QVariantMap item = m_recentPostsModel->value(i).toMap();
        if (item.value("id").toString() == postId) {
            m_recentPostsModel->removeAt(i);
            break;
        }
    }

    QVariantMap historyItem = postMap;
    historyItem["viewedAgo"] = "just now";
    m_recentPostsModel->insert(0, historyItem);

    while (m_recentPostsModel->size() > 40) {
        m_recentPostsModel->removeAt(m_recentPostsModel->size() - 1);
    }

    saveHistoryToDisk();
    emit recentPostsChanged();
}

void RedditController::clearRecentSubreddits()
{
    m_recentSubreddits.clear();
    saveHistoryToDisk();
    emit recentSubredditsChanged();
}

void RedditController::clearRecentPosts()
{
    m_recentPostsModel->clear();
    saveHistoryToDisk();
    emit recentPostsChanged();
}

void RedditController::removeRecentSubreddit(const QString &sub)
{
    QString clean = sub;
    if (clean.startsWith("r/")) clean = clean.mid(2);
    m_recentSubreddits.removeAll(clean);
    saveHistoryToDisk();
    emit recentSubredditsChanged();
}

void RedditController::removeRecentPost(const QString &postId)
{
    for (int i = 0; i < m_recentPostsModel->size(); ++i) {
        QVariantMap item = m_recentPostsModel->value(i).toMap();
        if (item.value("id").toString() == postId) {
            m_recentPostsModel->removeAt(i);
            break;
        }
    }
    saveHistoryToDisk();
    emit recentPostsChanged();
}

void RedditController::loadFilterSettings()
{
    QSettings settings("BB10Dev", "BB10RedditClient");
    m_filterNSFW = settings.value("filter_nsfw", false).toBool();
    m_filterSpoilers = settings.value("filter_spoilers", true).toBool();
    m_blacklistedKeywords = settings.value("blacklisted_keywords").toStringList();
    m_blacklistedSubreddits = settings.value("blacklisted_subreddits").toStringList();
    emit filterSettingsChanged();
}

void RedditController::saveFilterSettingsToDisk()
{
    QSettings settings("BB10Dev", "BB10RedditClient");
    settings.setValue("filter_nsfw", m_filterNSFW);
    settings.setValue("filter_spoilers", m_filterSpoilers);
    settings.setValue("blacklisted_keywords", m_blacklistedKeywords);
    settings.setValue("blacklisted_subreddits", m_blacklistedSubreddits);
}

void RedditController::reapplyContentFilters()
{
    // Real-time immediate removal of filtered posts from visible feeds
    for (int i = m_feedModel->size() - 1; i >= 0; --i) {
        QVariant itemVar = m_feedModel->value(i);
        if (itemVar.canConvert<QVariantMap>() && isPostMapBlocked(itemVar.toMap())) {
            m_feedModel->removeAt(i);
        }
    }
    for (int i = m_subredditModel->size() - 1; i >= 0; --i) {
        QVariant itemVar = m_subredditModel->value(i);
        if (itemVar.canConvert<QVariantMap>() && isPostMapBlocked(itemVar.toMap())) {
            m_subredditModel->removeAt(i);
        }
    }
    for (int i = m_searchModel->size() - 1; i >= 0; --i) {
        QVariant itemVar = m_searchModel->value(i);
        if (itemVar.canConvert<QVariantMap>() && isPostMapBlocked(itemVar.toMap())) {
            m_searchModel->removeAt(i);
        }
    }
}

void RedditController::setFilterNSFW(bool enabled)
{
    if (m_filterNSFW != enabled) {
        m_filterNSFW = enabled;
        saveFilterSettingsToDisk();
        emit filterSettingsChanged();
        if (enabled) {
            reapplyContentFilters();
        }
    }
}

void RedditController::setFilterSpoilers(bool enabled)
{
    if (m_filterSpoilers != enabled) {
        m_filterSpoilers = enabled;
        saveFilterSettingsToDisk();
        emit filterSettingsChanged();
    }
}

void RedditController::addBlacklistedKeyword(const QString &keyword)
{
    QString clean = keyword.trimmed();
    if (clean.isEmpty()) return;

    for (int i = 0; i < m_blacklistedKeywords.size(); ++i) {
        if (m_blacklistedKeywords.at(i).compare(clean, Qt::CaseInsensitive) == 0) {
            return;
        }
    }
    m_blacklistedKeywords.append(clean);
    saveFilterSettingsToDisk();
    emit filterSettingsChanged();
    reapplyContentFilters();
}

void RedditController::removeBlacklistedKeyword(const QString &keyword)
{
    for (int i = 0; i < m_blacklistedKeywords.size(); ++i) {
        if (m_blacklistedKeywords.at(i).compare(keyword, Qt::CaseInsensitive) == 0) {
            m_blacklistedKeywords.removeAt(i);
            break;
        }
    }
    saveFilterSettingsToDisk();
    emit filterSettingsChanged();
}

void RedditController::addBlacklistedSubreddit(const QString &subreddit)
{
    QString clean = subreddit.trimmed();
    if (clean.startsWith("r/")) clean = clean.mid(2);
    if (clean.isEmpty()) return;

    for (int i = 0; i < m_blacklistedSubreddits.size(); ++i) {
        if (m_blacklistedSubreddits.at(i).compare(clean, Qt::CaseInsensitive) == 0) {
            return;
        }
    }
    m_blacklistedSubreddits.append(clean);
    saveFilterSettingsToDisk();
    emit filterSettingsChanged();
    reapplyContentFilters();
}

void RedditController::removeBlacklistedSubreddit(const QString &subreddit)
{
    QString clean = subreddit.trimmed();
    if (clean.startsWith("r/")) clean = clean.mid(2);

    for (int i = 0; i < m_blacklistedSubreddits.size(); ++i) {
        if (m_blacklistedSubreddits.at(i).compare(clean, Qt::CaseInsensitive) == 0) {
            m_blacklistedSubreddits.removeAt(i);
            break;
        }
    }
    saveFilterSettingsToDisk();
    emit filterSettingsChanged();
}

void RedditController::clearBlacklist()
{
    m_blacklistedKeywords.clear();
    m_blacklistedSubreddits.clear();
    saveFilterSettingsToDisk();
    emit filterSettingsChanged();
}

bool RedditController::isPostBlocked(RedditPost *post) const
{
    if (!post) return true;

    // 1. NSFW Filter
    if (m_filterNSFW && post->isNSFW()) {
        return true;
    }

    // 2. Subreddit Blacklist
    QString sub = post->subreddit().toLower();
    QString subDisplay = post->subredditDisplayName().toLower();
    if (subDisplay.startsWith("r/")) subDisplay = subDisplay.mid(2);

    for (int i = 0; i < m_blacklistedSubreddits.size(); ++i) {
        QString bSub = m_blacklistedSubreddits.at(i).toLower();
        if (bSub == sub || bSub == subDisplay) {
            return true;
        }
    }

    // 3. Keyword Blacklist
    QString title = post->title();
    for (int i = 0; i < m_blacklistedKeywords.size(); ++i) {
        QString kw = m_blacklistedKeywords.at(i);
        if (!kw.isEmpty() && title.contains(kw, Qt::CaseInsensitive)) {
            return true;
        }
    }

    return false;
}

bool RedditController::isPostMapBlocked(const QVariantMap &post) const
{
    // 1. NSFW Filter
    if (m_filterNSFW && post.value("isNSFW", false).toBool()) {
        return true;
    }

    // 2. Subreddit Blacklist
    QString sub = post.value("subreddit", "").toString().toLower();
    if (sub.startsWith("r/")) sub = sub.mid(2);

    for (int i = 0; i < m_blacklistedSubreddits.size(); ++i) {
        QString bSub = m_blacklistedSubreddits.at(i).toLower();
        if (bSub == sub) {
            return true;
        }
    }

    // 3. Keyword Blacklist
    QString title = post.value("title", "").toString();
    for (int i = 0; i < m_blacklistedKeywords.size(); ++i) {
        QString kw = m_blacklistedKeywords.at(i);
        if (!kw.isEmpty() && title.contains(kw, Qt::CaseInsensitive)) {
            return true;
        }
    }

    return false;
}

QString RedditController::formatBytes(qint64 bytes) const
{
    if (bytes < 1024) {
        return QString("%1 B").arg(bytes);
    } else if (bytes < 1024 * 1024) {
        return QString("%1 KB").arg(QString::number(bytes / 1024.0, 'f', 1));
    } else if (bytes < 1024 * 1024 * 1024) {
        return QString("%1 MB").arg(QString::number(bytes / (1024.0 * 1024.0), 'f', 1));
    } else {
        return QString("%1 GB").arg(QString::number(bytes / (1024.0 * 1024.0 * 1024.0), 'f', 2));
    }
}

void RedditController::refreshStorageInfo()
{
    // 1. Calculate Image Cache Size
    qint64 imgCacheBytes = 0;
    int imgCount = 0;
    QDir cacheDir("data/imgcache");
    if (cacheDir.exists()) {
        QFileInfoList files = cacheDir.entryInfoList(QDir::Files | QDir::NoDotAndDotDot);
        imgCount = files.size();
        for (int i = 0; i < files.size(); ++i) {
            imgCacheBytes += files.at(i).size();
        }
    }
    m_imageCacheSize = QString("%1 (%2 files)").arg(formatBytes(imgCacheBytes)).arg(imgCount);

    // 2. Saved Posts Data Size
    qint64 savedBytes = 0;
    int savedCount = m_savedPostsModel ? m_savedPostsModel->size() : 0;
    savedBytes = savedCount * 1024;
    m_savedDataSize = QString("%1 (%2 saved)").arg(formatBytes(savedBytes)).arg(savedCount);

    // 3. Browsing History Data Size
    qint64 historyBytes = 0;
    int historyCount = m_recentPostsModel ? m_recentPostsModel->size() : 0;
    historyBytes = historyCount * 1024;
    m_historyDataSize = QString("%1 (%2 visited)").arg(formatBytes(historyBytes)).arg(historyCount);

    // 4. Total Storage Footprint
    qint64 totalBytes = imgCacheBytes + savedBytes + historyBytes;
    m_totalStorageSize = formatBytes(totalBytes);

    emit storageInfoChanged();
}

void RedditController::clearImageCache()
{
    QDir cacheDir("data/imgcache");
    if (cacheDir.exists()) {
        QFileInfoList files = cacheDir.entryInfoList(QDir::Files | QDir::NoDotAndDotDot);
        for (int i = 0; i < files.size(); ++i) {
            QFile::remove(files.at(i).absoluteFilePath());
        }
    }
    refreshStorageInfo();
}

void RedditController::clearAllCache()
{
    clearImageCache();
    clearRecentPosts();
    clearRecentSubreddits();
    refreshStorageInfo();
}

void RedditController::loadThemeSettings()
{
    QSettings settings("BB10Dev", "BB10RedditClient");
    m_accentColor = settings.value("accent_color", "#FF4500").toString();
    m_themeMode = settings.value("theme_mode", "amoled").toString();
    emit themeChanged();
}

void RedditController::saveThemeSettingsToDisk()
{
    QSettings settings("BB10Dev", "BB10RedditClient");
    settings.setValue("accent_color", m_accentColor);
    settings.setValue("theme_mode", m_themeMode);
}

void RedditController::setAccentColor(const QString &color)
{
    if (m_accentColor != color && !color.isEmpty()) {
        m_accentColor = color;
        saveThemeSettingsToDisk();
        emit themeChanged();
    }
}

void RedditController::setThemeMode(const QString &mode)
{
    if (m_themeMode != mode && !mode.isEmpty()) {
        m_themeMode = mode;
        saveThemeSettingsToDisk();
        emit themeChanged();
    }
}

void RedditController::resetTheme()
{
    m_accentColor = "#FF4500";
    m_themeMode = "amoled";
    saveThemeSettingsToDisk();
    emit themeChanged();
}

QString RedditController::getDepthColor(int depth)
{
    switch (depth % 6) {
        case 0: return "#3399FF"; // Electric Blue
        case 1: return "#00CC66"; // Emerald Green
        case 2: return "#FF9900"; // Warm Orange
        case 3: return "#CC66FF"; // Bright Purple
        case 4: return "#FF3366"; // Coral Pink
        case 5: return "#00CCCC"; // Vivid Cyan
        default: return "#888888";
    }
}

QString RedditController::formatTimeAgo(const QDateTime &dt)
{
    if (!dt.isValid()) return "";

    qint64 secs = dt.secsTo(QDateTime::currentDateTimeUtc());
    if (secs < 60) return "just now";
    if (secs < 3600) return QString("%1m ago").arg(secs / 60);
    if (secs < 86400) return QString("%1h ago").arg(secs / 3600);
    if (secs < 2592000) return QString("%1d ago").arg(secs / 86400);
    return dt.toString("MMM d");
}

QVariantMap RedditController::postToMap(RedditPost *post)
{
    QVariantMap map;
    if (!post) return map;

    map["id"] = post->id();
    map["title"] = post->title();
    map["author"] = post->author();
    map["authorRaw"] = post->author();
    map["subreddit"] = post->subredditDisplayName();
    map["subredditRaw"] = post->subreddit();
    map["score"] = post->score();

    if (post->score() >= 1000) {
        map["scoreString"] = QString("%1k").arg(QString::number(post->score() / 1000.0, 'f', 1));
    } else {
        map["scoreString"] = QString::number(post->score());
    }

    map["commentCount"] = post->commentCount();
    map["commentCountString"] = QString::number(post->commentCount());
    map["createdAgo"] = formatTimeAgo(post->createdAt());
    map["selftext"] = post->selfText();
    map["selftextHtml"] = Encoding::markdownToHtml(post->selfText());
    map["url"] = post->url();
    map["permalink"] = "https://www.reddit.com" + post->permalink();
    map["thumbnail"] = post->thumbnail();
    map["previewImage"] = post->previewImage();
    map["hasThumbnail"] = !post->thumbnail().isEmpty() || !post->previewImage().isEmpty();
    map["hasPreviewImage"] = !post->previewImage().isEmpty();
    QString pUrl = post->url().toLower();
    bool isImg = !post->previewImage().isEmpty() || !post->thumbnail().isEmpty() || pUrl.endsWith(".jpg") || pUrl.endsWith(".jpeg") || pUrl.endsWith(".png") || pUrl.endsWith(".webp") || pUrl.contains("i.redd.it") || pUrl.contains("preview.redd.it") || pUrl.contains("imgur.com") || post->domain().contains("i.redd.it");
    map["isImagePost"] = isImg;
    map["flair"] = post->flair();
    map["hasFlair"] = !post->flair().isEmpty();
    map["flairColor"] = !post->flairColor().isEmpty() ? post->flairColor() : "#222222";
    map["domain"] = post->domain();
    map["hasDomain"] = !post->domain().isEmpty();
    map["isStickied"] = post->isStickied();
    map["isNSFW"] = post->isNSFW();
    map["isVideoPost"] = post->isVideo() || !post->videoUrl().isEmpty();
    map["videoUrl"] = post->videoUrl();
    map["hasVideo"] = !post->videoUrl().isEmpty();
    map["isGallery"] = post->isGallery();
    map["galleryImages"] = post->galleryImages();
    map["galleryCount"] = post->galleryCount();

    bool hasSpoiler = post->selfText().contains(">!") || post->isNSFW();
    map["hasSpoiler"] = hasSpoiler;
    map["showSpoiler"] = !hasSpoiler || !m_filterSpoilers;

    return map;
}

QVariantMap RedditController::commentToMap(RedditComment *comment)
{
    QVariantMap map;
    if (!comment) return map;

    map["id"] = comment->id();
    map["author"] = comment->author();
    map["authorRaw"] = comment->author();

    QString opAuthor = m_activePost.value("authorRaw").toString();
    bool isOp = (!opAuthor.isEmpty() && comment->author() == opAuthor);
    map["isOp"] = isOp;
    map["isMod"] = comment->isMod();

    map["body"] = comment->body();
    map["bodyHtml"] = Encoding::markdownToHtml(comment->body());
    map["score"] = comment->score();
    map["scoreString"] = QString::number(comment->score());
    map["depth"] = comment->depth();
    map["indent"] = comment->depth() * 14.0;
    map["depthColor"] = getDepthColor(comment->depth());
    map["createdAgo"] = formatTimeAgo(comment->createdAt());
    map["isCollapsed"] = false;

    bool hasSpoiler = comment->body().contains(">!");
    map["hasSpoiler"] = hasSpoiler;
    map["showSpoiler"] = !hasSpoiler || !m_filterSpoilers;

    return map;
}

void RedditController::onHomeLoaded(RedditListing *listing)
{
    setLoading(false);
    if (!m_isLoadingMore) {
        m_feedModel->clear();
    }
    m_isLoadingMore = false;
    emit loadingMoreChanged(false);

    if (listing) {
        m_feedAfterToken = listing->after();
        emit paginationChanged();

        for (int i = 0; i < listing->size(); ++i) {
            RedditPost *p = qobject_cast<RedditPost*>(listing->items().at(i).value<QObject*>());
            if (p && !isPostBlocked(p)) {
                if (m_feedModel->size() == 0 && !m_isLoadingMore) {
                    m_coverTitle = p->title();
                    m_coverSubreddit = p->subredditDisplayName();
                    m_coverScore = (p->score() >= 1000) ? QString("%1k").arg(QString::number(p->score() / 1000.0, 'f', 1)) : QString::number(p->score());
                    m_coverComments = QString::number(p->commentCount());
                    emit coverDataChanged();
                }
                m_feedModel->append(postToMap(p));
            }
        }
    }
}

void RedditController::onSubredditLoaded(RedditListing *listing)
{
    setLoading(false);
    if (!m_isLoadingMore) {
        m_subredditModel->clear();
    }
    m_isLoadingMore = false;
    emit loadingMoreChanged(false);

    if (listing) {
        m_subAfterToken = listing->after();
        emit paginationChanged();

        for (int i = 0; i < listing->size(); ++i) {
            RedditPost *p = qobject_cast<RedditPost*>(listing->items().at(i).value<QObject*>());
            if (p && !isPostBlocked(p)) {
                if (m_subredditModel->size() == 0 && !m_isLoadingMore) {
                    m_coverTitle = p->title();
                    m_coverSubreddit = p->subredditDisplayName();
                    m_coverScore = (p->score() >= 1000) ? QString("%1k").arg(QString::number(p->score() / 1000.0, 'f', 1)) : QString::number(p->score());
                    m_coverComments = QString::number(p->commentCount());
                    emit coverDataChanged();
                }
                m_subredditModel->append(postToMap(p));
            }
        }
    }
}

void RedditController::onUserAboutLoaded(const QVariantMap &userData)
{
    setLoading(false);
    RedditUser user(userData, this);

    m_currentUserProfile["username"] = user.username();
    m_currentUserProfile["id"] = user.id();
    m_currentUserProfile["linkKarma"] = user.linkKarma();
    m_currentUserProfile["linkKarmaString"] = QString::number(user.linkKarma());
    m_currentUserProfile["commentKarma"] = user.commentKarma();
    m_currentUserProfile["commentKarmaString"] = QString::number(user.commentKarma());
    m_currentUserProfile["totalKarma"] = user.totalKarma();
    m_currentUserProfile["totalKarmaString"] = QString::number(user.totalKarma());
    m_currentUserProfile["accountAge"] = formatTimeAgo(user.createdAt());
    m_currentUserProfile["createdDate"] = user.createdAt().isValid() ? user.createdAt().toString("MMM d, yyyy") : "";
    m_currentUserProfile["iconUrl"] = user.iconUrl();
    m_currentUserProfile["hasIcon"] = !user.iconUrl().isEmpty();
    m_currentUserProfile["bannerUrl"] = user.bannerUrl();
    m_currentUserProfile["hasBanner"] = !user.bannerUrl().isEmpty();
    m_currentUserProfile["isGold"] = user.isGold();
    m_currentUserProfile["isMod"] = user.isMod();
    m_currentUserProfile["isVerified"] = user.isVerified();
    m_currentUserProfile["bio"] = user.bio();
    m_currentUserProfile["hasBio"] = !user.bio().isEmpty();
    m_currentUserProfile["displayName"] = user.displayName();

    emit userProfileChanged();
}

void RedditController::onUserSubmittedLoaded(RedditListing *listing)
{
    setLoading(false);
    m_userPostsModel->clear();

    if (listing) {
        for (int i = 0; i < listing->size(); ++i) {
            RedditPost *p = qobject_cast<RedditPost*>(listing->items().at(i).value<QObject*>());
            if (p) {
                m_userPostsModel->append(postToMap(p));
            }
        }
    }
}

void RedditController::onPostLoaded(RedditPost *post)
{
    if (post) {
        m_activePost = postToMap(post);
        emit activePostChanged();
    }
}

void RedditController::onCommentsLoaded(RedditListing *listing)
{
    m_commentsModel->clear();
    QVariantMap headerPost = m_activePost;
    headerPost["isPostHeader"] = true;
    m_commentsModel->append(headerPost);

    if (listing) {
        for (int i = 0; i < listing->size(); ++i) {
            RedditComment *c = qobject_cast<RedditComment*>(listing->items().at(i).value<QObject*>());
            if (c) {
                m_commentsModel->append(commentToMap(c));
            }
        }
    }
    setLoading(false);
    emit postDetailsReady();
}

void RedditController::onSearchResults(RedditListing *listing)
{
    setLoading(false);
    if (!m_isLoadingMore) {
        m_searchModel->clear();
    }
    m_isLoadingMore = false;
    emit loadingMoreChanged(false);

    if (listing) {
        m_searchAfterToken = listing->after();
        emit paginationChanged();

        for (int i = 0; i < listing->size(); ++i) {
            RedditPost *p = qobject_cast<RedditPost*>(listing->items().at(i).value<QObject*>());
            if (p && !isPostBlocked(p)) {
                m_searchModel->append(postToMap(p));
            }
        }
    }
}

void RedditController::onError(const QString &error)
{
    setLoading(false, "Error: " + error);
    m_isLoadingMore = false;
    emit loadingMoreChanged(false);
    qWarning() << "[RedditController] Error:" << error;
}

void RedditController::setCustomClientId(const QString &clientId)
{
    QString clean = clientId.trimmed();
    if (m_customClientId != clean) {
        m_customClientId = clean;
        QSettings settings("BB10Dev", "BB10RedditClient");
        settings.setValue("custom_client_id", m_customClientId);
        emit customClientIdChanged();
    }
}

QString RedditController::getOAuthAuthorizationUrl(const QString &customClientId) const
{
    QString activeId = customClientId.trimmed().isEmpty() ? (m_customClientId.trimmed().isEmpty() ? QString(REDDIT_DEFAULT_CLIENT_ID) : m_customClientId.trimmed()) : customClientId.trimmed();
    QString redirectUri = "http://127.0.0.1:8080/callback";
    QString scopes = "identity,read,mysubreddits,vote,submit,save,history";

    return QString("https://www.reddit.com/api/v1/authorize.compact?client_id=%1&response_type=code&state=bb10_reddit_session&redirect_uri=%2&duration=permanent&scope=%3")
           .arg(activeId)
           .arg(QString::fromUtf8(QUrl::toPercentEncoding(redirectUri)))
           .arg(QString::fromUtf8(QUrl::toPercentEncoding(scopes)));
}

void RedditController::exchangeOAuthCode(const QString &code, const QString &customClientId, const QString &redirectUri, const QString &clientSecret)
{
    QString cleanCode = code.trimmed();
    if (cleanCode.isEmpty()) {
        emit oauthLoginFailed("Authorization code cannot be empty.");
        return;
    }

    setLoading(true, "Authenticating with Reddit...");

    QString activeId = customClientId.trimmed().isEmpty() ? (m_customClientId.trimmed().isEmpty() ? QString(REDDIT_DEFAULT_CLIENT_ID) : m_customClientId.trimmed()) : customClientId.trimmed();
    QString activeRedirectUri = redirectUri.trimmed().isEmpty() ? "http://127.0.0.1:8080/callback" : redirectUri.trimmed();

    if (m_service && m_service->httpClient()) {
        m_service->httpClient()->exchangeAuthCode(cleanCode, activeId, activeRedirectUri, clientSecret);
    }
}

void RedditController::loginWithPassword(const QString &username, const QString &password, const QString &customClientId, const QString &customClientSecret)
{
    if (username.trimmed().isEmpty() || password.isEmpty()) {
        emit oauthLoginFailed("Username and password cannot be empty.");
        return;
    }

    setLoading(true, "Logging in with credentials...");

    QString activeId = customClientId.trimmed().isEmpty() ? (m_customClientId.trimmed().isEmpty() ? QString(REDDIT_DEFAULT_CLIENT_ID) : m_customClientId.trimmed()) : customClientId.trimmed();

    if (m_service && m_service->httpClient()) {
        m_service->httpClient()->loginWithPassword(username, password, activeId, customClientSecret);
    }
}

void RedditController::loginWithDirectToken(const QString &accessToken, const QString &refreshToken, const QString &username)
{
    QString cleanToken = accessToken.trimmed();
    if (cleanToken.isEmpty()) {
        emit oauthLoginFailed("Access token cannot be empty.");
        return;
    }

    if (m_service && m_service->httpClient()) {
        m_service->httpClient()->setUserAuth(cleanToken, refreshToken.trimmed(), 86400, m_customClientId);
        m_isLoggedIn = true;
        m_loggedInUsername = username.trimmed().isEmpty() ? "AuthenticatedUser" : username.trimmed();
        saveSessionToDisk();
        emit loggedInChanged();
        loadMyAccount();
        loadMySubreddits();
        emit oauthLoginSucceeded(m_loggedInUsername);
    }
}

void RedditController::onUserTokenAcquired(const QString &accessToken, const QString &refreshToken, int expiresIn, const QString &scope)
{
    Q_UNUSED(scope);
    m_isLoggedIn = true;
    saveSessionToDisk();
    emit loggedInChanged();

    loadMyAccount();
    loadMySubreddits();
}

void RedditController::onUserTokenFailed(const QString &error)
{
    setLoading(false);
    emit oauthLoginFailed(error);
}

void RedditController::onUserTokenRefreshed(const QString &accessToken, int expiresIn)
{
    Q_UNUSED(accessToken);
    Q_UNUSED(expiresIn);
    saveSessionToDisk();
}

void RedditController::loadMyAccount()
{
    if (m_service) {
        m_service->loadMe();
    }
}

void RedditController::onMeLoaded(const QVariantMap &meData)
{
    m_loggedInUser = meData;
    m_loggedInUsername = meData.value("name").toString();
    saveSessionToDisk();
    emit loggedInChanged();
    setLoading(false);
    emit oauthLoginSucceeded(m_loggedInUsername);

    // Refresh home feed with authenticated account view
    loadHomeFeed();
}

void RedditController::loadMySubreddits()
{
    if (m_service) {
        m_service->loadMySubscribedSubreddits(100);
    }
}

void RedditController::onMySubredditsLoaded(RedditListing *listing)
{
    m_mySubredditsModel->clear();
    if (listing) {
        for (int i = 0; i < listing->size(); ++i) {
            RedditSubreddit *sub = qobject_cast<RedditSubreddit*>(listing->items().at(i).value<QObject*>());
            if (sub) {
                QVariantMap subMap;
                subMap["displayName"] = sub->displayName();
                subMap["title"] = sub->title();
                subMap["url"] = "/r/" + sub->displayName();
                subMap["subscribers"] = sub->subscriberCount();
                subMap["isNsfw"] = sub->over18();
                subMap["description"] = sub->description();
                subMap["iconUrl"] = sub->iconUrl();
                m_mySubredditsModel->append(subMap);
            }
        }
    }
}

void RedditController::logout()
{
    m_isLoggedIn = false;
    m_loggedInUsername = "";
    m_loggedInUser.clear();
    m_mySubredditsModel->clear();

    if (m_service && m_service->httpClient()) {
        m_service->httpClient()->clearUserAuth();
    }

    saveSessionToDisk();
    emit loggedInChanged();

    // Reload home feed in anonymous mode
    loadHomeFeed();
}

void RedditController::refreshSession()
{
    if (m_isLoggedIn && m_service && m_service->httpClient()) {
        m_service->httpClient()->refreshUserToken();
        loadMyAccount();
        loadMySubreddits();
    }
}

void RedditController::loadSessionFromDisk()
{
    QSettings settings("BB10Dev", "BB10RedditClient");
    QString accToken = settings.value("oauth_access_token", "").toString();
    QString refToken = settings.value("oauth_refresh_token", "").toString();
    int expiresIn = settings.value("oauth_expires_in", 3600).toInt();
    QString clientId = settings.value("oauth_client_id", "").toString();
    QString username = settings.value("oauth_username", "").toString();
    QVariantMap userMap = settings.value("oauth_user_data").toMap();

    if (!accToken.isEmpty() && m_service && m_service->httpClient()) {
        m_service->httpClient()->setUserAuth(accToken, refToken, expiresIn, clientId);
        m_isLoggedIn = true;
        m_loggedInUsername = username;
        m_loggedInUser = userMap;
        emit loggedInChanged();

        loadMyAccount();
        loadMySubreddits();
    }
}

void RedditController::saveSessionToDisk()
{
    QSettings settings("BB10Dev", "BB10RedditClient");
    if (m_isLoggedIn && m_service && m_service->httpClient()) {
        settings.setValue("oauth_access_token", m_service->httpClient()->userAccessToken());
        settings.setValue("oauth_refresh_token", m_service->httpClient()->userRefreshToken());
        settings.setValue("oauth_username", m_loggedInUsername);
        settings.setValue("oauth_user_data", m_loggedInUser);
        settings.setValue("oauth_client_id", m_customClientId);
    } else {
        settings.remove("oauth_access_token");
        settings.remove("oauth_refresh_token");
        settings.remove("oauth_username");
        settings.remove("oauth_user_data");
    }
}

void RedditController::loadNotifications(const QString &filter)
{
    m_currentNotificationFilter = filter.trimmed().isEmpty() ? "inbox" : filter.trimmed();
    emit notificationFilterChanged();
    setLoading(true, "Fetching notifications (" + m_currentNotificationFilter + ")...");
    if (m_service) {
        m_service->loadNotifications(m_currentNotificationFilter, QString(), 25);
    }
}

void RedditController::markNotificationRead(const QString &id)
{
    if (m_service) {
        m_service->markMessageRead(id);
    }
    for (int i = 0; i < m_notificationsModel->size(); ++i) {
        QVariantMap item = m_notificationsModel->value(i).toMap();
        if (item.value("id").toString() == id || item.value("name").toString() == id) {
            item["new"] = false;
            item["isNew"] = false;
            m_notificationsModel->replace(i, item);
            break;
        }
    }
    if (m_unreadNotificationsCount > 0) {
        m_unreadNotificationsCount--;
        emit notificationsChanged();
    }
}

void RedditController::markAllNotificationsRead()
{
    if (m_service) {
        m_service->markAllMessagesRead();
    }
    for (int i = 0; i < m_notificationsModel->size(); ++i) {
        QVariantMap item = m_notificationsModel->value(i).toMap();
        item["new"] = false;
        item["isNew"] = false;
        m_notificationsModel->replace(i, item);
    }
    m_unreadNotificationsCount = 0;
    emit notificationsChanged();
}

void RedditController::loadChatMessages()
{
    setLoading(true, "Fetching chat messages...");
    if (m_service) {
        m_service->loadChatMessages(QString(), 25);
    }
}

void RedditController::sendChatMessage(const QString &to, const QString &subject, const QString &text)
{
    if (to.trimmed().isEmpty() || text.trimmed().isEmpty()) {
        emit chatMessageSent(false, "Recipient and message cannot be empty.");
        return;
    }
    m_isSendingChatMessage = true;
    emit sendingChatMessageChanged();
    if (m_service) {
        m_service->sendChatMessage(to, subject, text);
    }
}

void RedditController::startChatPoll()
{
    if (m_chatPollTimer && !m_chatPollTimer->isActive()) {
        m_chatPollTimer->start();
    }
    loadChatMessages();
}

void RedditController::stopChatPoll()
{
    if (m_chatPollTimer && m_chatPollTimer->isActive()) {
        m_chatPollTimer->stop();
    }
}

void RedditController::onNotificationPollTimeout()
{
    if (m_isLoggedIn && m_service) {
        m_service->loadNotifications("unread", QString(), 10);
    }
}

void RedditController::onChatPollTimeout()
{
    if (m_isLoggedIn && m_service) {
        m_service->loadChatMessages(QString(), 25);
    }
}

void RedditController::onNotificationsLoaded(RedditListing *listing)
{
    setLoading(false);
    if (!listing) return;

    if (m_currentNotificationFilter == "unread") {
        m_unreadNotificationsCount = listing->size();
        emit notificationsChanged();
        listing->deleteLater();
        return;
    }

    m_notificationsModel->clear();
    int unreadCount = 0;
    for (int i = 0; i < listing->size(); ++i) {
        QVariant var = listing->items().at(i);
        RedditComment *msg = qobject_cast<RedditComment*>(var.value<QObject*>());
        if (msg) {
            QVariantMap item = commentToMap(msg);
            if (item.value("new").toBool() || item.value("isNew").toBool()) {
                unreadCount++;
            }
            m_notificationsModel->append(item);
        }
    }
    m_unreadNotificationsCount = unreadCount;
    emit notificationsChanged();
    listing->deleteLater();
}

void RedditController::onChatMessagesLoaded(RedditListing *listing)
{
    setLoading(false);
    if (!listing) return;

    m_chatMessagesModel->clear();
    for (int i = 0; i < listing->size(); ++i) {
        QVariant var = listing->items().at(i);
        RedditComment *msg = qobject_cast<RedditComment*>(var.value<QObject*>());
        if (msg) {
            QVariantMap item = commentToMap(msg);
            m_chatMessagesModel->append(item);
        }
    }
    emit chatMessagesChanged();
    listing->deleteLater();
}

void RedditController::onChatMessageSent(bool success, const QString &status)
{
    m_isSendingChatMessage = false;
    emit sendingChatMessageChanged();
    emit chatMessageSent(success, status);
    if (success) {
        loadChatMessages();
    }
}
