#include "RedditController.h"
#include "RedditPost.h"
#include "RedditComment.h"
#include "RedditListing.h"
#include <QDateTime>
#include <QSettings>
#include <QDebug>

using namespace Reddit;

RedditController::RedditController(RedditService *service, PlatformIntegration *platform, QObject *parent)
    : QObject(parent)
    , m_service(service)
    , m_platform(platform)
    , m_feedModel(new bb::cascades::ArrayDataModel(this))
    , m_subredditModel(new bb::cascades::ArrayDataModel(this))
    , m_searchModel(new bb::cascades::ArrayDataModel(this))
    , m_commentsModel(new bb::cascades::ArrayDataModel(this))
    , m_savedPostsModel(new bb::cascades::ArrayDataModel(this))
    , m_isLoading(false)
    , m_isLoadingMore(false)
    , m_statusMessage("")
    , m_currentSubreddit("gadgets")
    , m_feedSort("hot")
    , m_feedTimeFilter("")
    , m_subSort("hot")
    , m_subTimeFilter("")
    , m_viewMode("card")
    , m_dataSaver(false)
    , m_searchQuery("")
    , m_feedAfterToken("")
    , m_subAfterToken("")
    , m_searchAfterToken("")
    , m_coverTitle("Reddit for BlackBerry 10")
    , m_coverSubreddit("r/gadgets")
    , m_coverScore("0")
    , m_coverComments("0")
{
    if (m_service) {
        connect(m_service, SIGNAL(homeLoaded(Reddit::RedditListing*)), this, SLOT(onHomeLoaded(Reddit::RedditListing*)));
        connect(m_service, SIGNAL(subredditLoaded(Reddit::RedditListing*)), this, SLOT(onSubredditLoaded(Reddit::RedditListing*)));
        connect(m_service, SIGNAL(subredditAboutLoaded(QVariantMap)), this, SLOT(onSubredditAboutLoaded(QVariantMap)));
        connect(m_service, SIGNAL(postLoaded(Reddit::RedditPost*)), this, SLOT(onPostLoaded(Reddit::RedditPost*)));
        connect(m_service, SIGNAL(commentsLoaded(Reddit::RedditListing*)), this, SLOT(onCommentsLoaded(Reddit::RedditListing*)));
        connect(m_service, SIGNAL(searchLoaded(Reddit::RedditListing*)), this, SLOT(onSearchResults(Reddit::RedditListing*)));
        connect(m_service, SIGNAL(error(QString)), this, SLOT(onError(QString)));
    }

    QSettings settings("BB10Dev", "BB10RedditClient");
    m_viewMode = settings.value("view_mode", "card").toString();
    m_dataSaver = settings.value("data_saver", false).toBool();

    loadSavedPosts();
}

RedditController::~RedditController()
{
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
    QString clean = subreddit.trimmed();
    if (clean.startsWith("r/")) {
        clean = clean.mid(2);
    }
    if (clean.isEmpty()) {
        clean = "gadgets";
    }
    m_currentSubreddit = clean;
    emit currentSubredditChanged(m_currentSubreddit);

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
        m_service->loadComments(postId, 50);
    }
}

void RedditController::search(const QString &query)
{
    if (query.trimmed().isEmpty()) return;

    m_searchQuery = query.trimmed();
    m_searchAfterToken = "";
    emit paginationChanged();

    setLoading(true, QString("Searching for \"%1\"...").arg(m_searchQuery));
    if (m_service) {
        m_service->search(m_searchQuery, QString(), 25);
    }
}

void RedditController::loadMoreSearch()
{
    if (m_isLoading || m_isLoadingMore || m_searchAfterToken.isEmpty() || m_searchQuery.isEmpty()) return;

    m_isLoadingMore = true;
    emit loadingMoreChanged(true);
    setLoading(true, "Loading more results...");

    if (m_service) {
        m_service->search(m_searchQuery, m_searchAfterToken, 25);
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
    map["url"] = post->url();
    map["permalink"] = "https://www.reddit.com" + post->permalink();
    map["thumbnail"] = post->thumbnail();
    map["previewImage"] = post->previewImage();
    map["hasThumbnail"] = !post->thumbnail().isEmpty() || !post->previewImage().isEmpty();
    map["hasPreviewImage"] = !post->previewImage().isEmpty();
    map["isImagePost"] = !post->previewImage().isEmpty() || !post->thumbnail().isEmpty();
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

    bool hasSpoiler = post->selfText().contains(">!") || post->isNSFW();
    map["hasSpoiler"] = hasSpoiler;
    map["showSpoiler"] = !hasSpoiler;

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
    map["score"] = comment->score();
    map["scoreString"] = QString::number(comment->score());
    map["depth"] = comment->depth();
    map["indent"] = comment->depth() * 14.0;
    map["depthColor"] = getDepthColor(comment->depth());
    map["createdAgo"] = formatTimeAgo(comment->createdAt());
    map["isCollapsed"] = false;

    bool hasSpoiler = comment->body().contains(">!");
    map["hasSpoiler"] = hasSpoiler;
    map["showSpoiler"] = !hasSpoiler;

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
            if (p) {
                if (i == 0 && !m_isLoadingMore) {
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
            if (p) {
                if (i == 0 && !m_isLoadingMore) {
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
            if (p) {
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
