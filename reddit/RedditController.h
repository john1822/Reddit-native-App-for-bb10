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
    Q_PROPERTY(QVariantMap currentSubredditAbout READ currentSubredditAbout NOTIFY subredditAboutChanged)

    // Phase 6: Active Frame Cover Properties
    Q_PROPERTY(QString coverTitle READ coverTitle NOTIFY coverDataChanged)
    Q_PROPERTY(QString coverSubreddit READ coverSubreddit NOTIFY coverDataChanged)
    Q_PROPERTY(QString coverScore READ coverScore NOTIFY coverDataChanged)
    Q_PROPERTY(QString coverComments READ coverComments NOTIFY coverDataChanged)

public:
    explicit RedditController(RedditService *service, PlatformIntegration *platform, QObject *parent = 0);
    virtual ~RedditController();

    bb::cascades::ArrayDataModel *feedModel() const { return m_feedModel; }
    bb::cascades::ArrayDataModel *subredditModel() const { return m_subredditModel; }
    bb::cascades::ArrayDataModel *searchModel() const { return m_searchModel; }
    bb::cascades::ArrayDataModel *commentsModel() const { return m_commentsModel; }
    bb::cascades::ArrayDataModel *savedPostsModel() const { return m_savedPostsModel; }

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
    QVariantMap currentSubredditAbout() const { return m_currentSubredditAbout; }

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
    Q_INVOKABLE void search(const QString &query);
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

signals:
    void loadingChanged(bool loading);
    void loadingMoreChanged(bool loadingMore);
    void statusChanged(const QString &status);
    void currentSubredditChanged(const QString &subreddit);
    void feedSortChanged(const QString &sort);
    void subSortChanged(const QString &sort);
    void viewModeChanged(const QString &mode);
    void dataSaverChanged(bool enabled);
    void paginationChanged();
    void activePostChanged();
    void postDetailsReady();
    void savedPostsChanged();
    void coverDataChanged();
    void subredditAboutChanged();

public slots:
    void onHomeLoaded(Reddit::RedditListing *listing);
    void onSubredditLoaded(Reddit::RedditListing *listing);
    void onSubredditAboutLoaded(const QVariantMap &aboutData);
    void onPostLoaded(Reddit::RedditPost *post);
    void onCommentsLoaded(Reddit::RedditListing *listing);
    void onSearchResults(Reddit::RedditListing *listing);
    void onError(const QString &error);

private:
    void setLoading(bool loading, const QString &status = QString());
    QVariantMap postToMap(Reddit::RedditPost *post);
    QVariantMap commentToMap(Reddit::RedditComment *comment);
    QString formatTimeAgo(const QDateTime &dt);
    QString getDepthColor(int depth);
    void savePostsToDisk();

    RedditService *m_service;
    PlatformIntegration *m_platform;
    bb::cascades::ArrayDataModel *m_feedModel;
    bb::cascades::ArrayDataModel *m_subredditModel;
    bb::cascades::ArrayDataModel *m_searchModel;
    bb::cascades::ArrayDataModel *m_commentsModel;
    bb::cascades::ArrayDataModel *m_savedPostsModel;

    bool m_isLoading;
    bool m_isLoadingMore;
    QString m_statusMessage;
    QString m_currentSubreddit;
    QString m_feedSort;
    QString m_feedTimeFilter;
    QString m_subSort;
    QString m_subTimeFilter;
    QString m_viewMode; // "compact" or "card"
    bool m_dataSaver;
    QString m_searchQuery;
    QString m_feedAfterToken;
    QString m_subAfterToken;
    QString m_searchAfterToken;
    QVariantMap m_activePost;
    QStringList m_savedPostIds;
    QVariantMap m_currentSubredditAbout;

    QString m_coverTitle;
    QString m_coverSubreddit;
    QString m_coverScore;
    QString m_coverComments;
};

} // namespace Reddit

#endif // REDDITCONTROLLER_H
