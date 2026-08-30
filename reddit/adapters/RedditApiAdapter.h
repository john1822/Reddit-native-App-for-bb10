#ifndef REDDITAPIADAPTER_H
#define REDDITAPIADAPTER_H

#include "IRedditApiAdapter.h"
#include "NetworkManager.h"
#include "NetworkError.h"
#include <QPointer>
#include <QNetworkReply>

namespace Reddit {

class RedditApiAdapter : public IRedditApiAdapter
{
    Q_OBJECT
public:
    explicit RedditApiAdapter(NetworkManager *network, QObject *parent = 0);
    virtual ~RedditApiAdapter();

    virtual void loadHome(int limit = 25);
    virtual void loadPopular(int limit = 25);
    virtual void loadSortedFeed(const QString &sort, const QString &timeFilter = QString(), const QString &after = QString(), int limit = 25);
    virtual void loadSubreddit(const QString &name, int limit = 25);
    virtual void loadSortedSubreddit(const QString &name, const QString &sort, const QString &timeFilter = QString(), const QString &after = QString(), int limit = 25);
    virtual void loadSubredditAbout(const QString &name);
    virtual void loadUserAbout(const QString &username);
    virtual void loadUserSubmitted(const QString &username, int limit = 25);
    virtual void loadPost(const QString &id);
    virtual void loadComments(const QString &id, const QString &sort = QString(), int limit = 50);

    virtual void vote(const QString &id, int direction);
    virtual void savePost(const QString &id);
    virtual void unsavePost(const QString &id);

    virtual void login();
    virtual void logout();

    virtual void search(const QString &query);
    virtual void search(const QString &query, const QString &after, int limit = 25);
    virtual void search(const QString &query, const QString &subreddit, const QString &sort, const QString &timeFilter, const QString &after = QString(), int limit = 25);

    virtual void loadMe();
    virtual void loadMySubscribedSubreddits(int limit = 100);

    virtual void loadNotifications(const QString &filter = "inbox", const QString &after = QString(), int limit = 25);
    virtual void markMessageRead(const QString &id);
    virtual void markAllMessagesRead();
    virtual void loadChatMessages(const QString &after = QString(), int limit = 25);
    virtual void sendChatMessage(const QString &to, const QString &subject, const QString &text);
    virtual NetworkManager *network() const;

public slots:
    void onNetworkRequestCompleted(QNetworkReply *reply);
    void onNetworkRequestError(const Reddit::NetworkError &error, const QString &errorString);

private:
    RedditListing *parseListing(const QVariantMap &listingData);
    void parseCommentsRecursive(const QVariantMap &commentData, int depth, RedditListing *listing);

    QPointer<NetworkManager> m_network;
};

} // namespace Reddit

#endif // REDDITAPIADAPTER_H
