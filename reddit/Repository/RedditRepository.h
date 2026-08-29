#ifndef REDDITREPOSITORY_H
#define REDDITREPOSITORY_H

#include <QObject>
#include "RedditPost.h"
#include "RedditComment.h"
#include "RedditSubreddit.h"
#include "RedditUser.h"
#include "RedditListing.h"
#include "RedditMedia.h"
#include "RedditAuthSession.h"
#include "IRedditApiAdapter.h"
#include "RedditService.h"
#include <QString>
#include <QMap>

namespace Reddit {

class RedditRepository : public QObject
{
    Q_OBJECT
public:
    explicit RedditRepository(IRedditApiAdapter *apiAdapter, RedditService *service, QObject *parent = 0);
    virtual ~RedditRepository();

    // Model accessors
    RedditAuthSession *authSession() const;
    RedditPost *post(const QString &id) const;
    RedditComment *comment(const QString &id) const;
    RedditSubreddit *subreddit(const QString &name) const;
    RedditUser *user() const;

    // Data loading mediated through Service
    void loadHome();
    void loadSubreddit(const QString &name);
    void loadPost(const QString &id);
    void loadComments(const QString &id);
    void search(const QString &query);

    // Authentication mediated through AuthAdapter
    void login();
    void logout();

public slots:
    void onServiceHomeLoaded(Reddit::RedditListing *listing);
    void onServiceSubredditLoaded(Reddit::RedditListing *listing);
    void onServicePostLoaded(Reddit::RedditPost *post);
    void onServiceCommentsLoaded(Reddit::RedditListing *listing);
    void onServiceSearchLoaded(Reddit::RedditListing *listing);
    void onServiceAuthenticationRequired();
    void onServiceError(QString error);

signals:
    void homeLoaded(RedditListing *listing);
    void subredditLoaded(RedditListing *listing);
    void postLoaded(RedditPost *post);
    void commentsLoaded(RedditListing *listing);
    void searchResults(RedditListing *listing);
    void authenticationRequired();
    void errorOccurred(QString error);

private:
    IRedditApiAdapter *m_apiAdapter;
    RedditService *m_service;
    RedditAuthSession *m_authSession;
};

} // namespace Reddit

#endif // REDDITREPOSITORY_H