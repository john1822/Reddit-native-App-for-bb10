#ifndef IREDDITAPIADAPTER_H
#define IREDDITAPIADAPTER_H

#include <QObject>
#include <QVariant>
#include <QString>
#include <QVariantMap>

namespace Reddit {

class RedditListing;
class RedditPost;
class NetworkManager;

class IRedditApiAdapter : public QObject
{
    Q_OBJECT
public:
    explicit IRedditApiAdapter(QObject *parent = 0) : QObject(parent) {}
    virtual ~IRedditApiAdapter() {}

    // Feed loading
    virtual void loadHome(int limit = 25) = 0;
    virtual void loadPopular(int limit = 25) = 0;
    virtual void loadSortedFeed(const QString &sort, const QString &timeFilter = QString(), const QString &after = QString(), int limit = 25) = 0;
    virtual void loadSubreddit(const QString &name, int limit = 25) = 0;
    virtual void loadSortedSubreddit(const QString &name, const QString &sort, const QString &timeFilter = QString(), const QString &after = QString(), int limit = 25) = 0;
    virtual void loadSubredditAbout(const QString &name) = 0;
    virtual void loadUserAbout(const QString &username) = 0;
    virtual void loadUserSubmitted(const QString &username, int limit = 25) = 0;
    virtual void loadPost(const QString &id) = 0;
    virtual void loadComments(const QString &id, const QString &sort = QString(), int limit = 50) = 0;

    // Post actions
    virtual void vote(const QString &id, int direction) = 0; // -1 = down, 1 = up
    virtual void savePost(const QString &id) = 0;
    virtual void unsavePost(const QString &id) = 0;

    // Authentication
    virtual void login() = 0;
    virtual void logout() = 0;

    // Search
    virtual void search(const QString &query) = 0;
    virtual void search(const QString &query, const QString &after, int limit = 25) = 0;
    virtual void search(const QString &query, const QString &subreddit, const QString &sort, const QString &timeFilter, const QString &after = QString(), int limit = 25) = 0;

    static IRedditApiAdapter *create(NetworkManager *network, QObject *parent = 0);

signals:
    void homeLoaded(Reddit::RedditListing *listing);
    void subredditLoaded(Reddit::RedditListing *listing);
    void subredditAboutLoaded(const QVariantMap &aboutData);
    void userAboutLoaded(const QVariantMap &userData);
    void userSubmittedLoaded(Reddit::RedditListing *listing);
    void postLoaded(Reddit::RedditPost *post);
    void commentsLoaded(Reddit::RedditListing *listing);
    void searchLoaded(Reddit::RedditListing *listing);
    void errorOccurred(const QString &error);
    void authenticationRequired();
};

} // namespace Reddit

#endif // IREDDITAPIADAPTER_H