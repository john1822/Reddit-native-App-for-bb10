#ifndef REDDITSERVICE_H
#define REDDITSERVICE_H

#include <QObject>
#include "IRedditApiAdapter.h"
#include "RedditListing.h"
#include "RedditPost.h"
#include "RedditComment.h"
#include "RedditSubreddit.h"
#include "RedditAuthSession.h"
#include <QString>
#include <QVariantMap>

namespace Reddit {

class NetworkManager;
class HttpClient;

class RedditService : public QObject
{
    Q_OBJECT
    Q_PROPERTY(RedditAuthSession *authSession READ authSession CONSTANT)
    Q_PROPERTY(bool isLoggedIn READ isLoggedIn NOTIFY loggedInChanged)

public:
    explicit RedditService(IRedditApiAdapter *adapter, QObject *parent = 0);
    virtual ~RedditService();

    // Core Reddit operations - UI entry points
    void loadHome();
    void loadHome(int limit);
    void loadPopular();
    void loadPopular(int limit);
    void loadSortedFeed(const QString &sort, const QString &timeFilter = QString(), const QString &after = QString(), int limit = 25);
    void loadSubreddit(const QString &name);
    void loadSubreddit(const QString &name, int limit);
    void loadSortedSubreddit(const QString &name, const QString &sort, const QString &timeFilter = QString(), const QString &after = QString(), int limit = 25);
    void loadSubredditAbout(const QString &name);
    void loadUserAbout(const QString &username);
    void loadUserSubmitted(const QString &username, int limit = 25);
    void loadPost(const QString &id);
    void loadComments(const QString &id);
    void loadComments(const QString &id, int limit);
    void loadComments(const QString &id, const QString &sort, int limit = 50);
    void search(const QString &query);
    void search(const QString &query, const QString &after, int limit = 25);
    void search(const QString &query, const QString &subreddit, const QString &sort, const QString &timeFilter, const QString &after = QString(), int limit = 25);
    void loadMe();
    void loadMySubscribedSubreddits(int limit = 100);
    void loadNotifications(const QString &filter = "inbox", const QString &after = QString(), int limit = 25);
    void markMessageRead(const QString &id);
    void markAllMessagesRead();
    void loadChatMessages(const QString &after = QString(), int limit = 25);
    void sendChatMessage(const QString &to, const QString &subject, const QString &text);
    void vote(const QString &id, int direction);
    void savePost(const QString &id);
    void unsavePost(const QString &id);

    // Authentication
    void login();
    void logout();

    // Accessor
    RedditAuthSession *authSession() const;
    bool isLoggedIn() const;
    IRedditApiAdapter *adapter() const { return m_adapter; }
    NetworkManager *network() const;
    HttpClient *httpClient() const;

signals:
    void homeLoaded(Reddit::RedditListing *listing);
    void subredditLoaded(Reddit::RedditListing *listing);
    void subredditAboutLoaded(const QVariantMap &aboutData);
    void userAboutLoaded(const QVariantMap &userData);
    void userSubmittedLoaded(Reddit::RedditListing *listing);
    void postLoaded(Reddit::RedditPost *post);
    void commentsLoaded(Reddit::RedditListing *listing);
    void searchResults(Reddit::RedditListing *listing);
    void searchLoaded(Reddit::RedditListing *listing);
    void meLoaded(const QVariantMap &meData);
    void mySubredditsLoaded(Reddit::RedditListing *listing);
    void notificationsLoaded(Reddit::RedditListing *listing);
    void chatMessagesLoaded(Reddit::RedditListing *listing);
    void messageSent(bool success, const QString &status);
    void authenticationRequired();
    void loginSuccessful();
    void loginFailed(QString error);
    void loggedInChanged(bool loggedIn);
    void error(QString message);

private slots:
    void onHomeLoaded(Reddit::RedditListing *listing);
    void onSubredditLoaded(Reddit::RedditListing *listing);
    void onSubredditAboutLoaded(const QVariantMap &aboutData);
    void onUserAboutLoaded(const QVariantMap &userData);
    void onUserSubmittedLoaded(Reddit::RedditListing *listing);
    void onPostLoaded(Reddit::RedditPost *post);
    void onCommentsLoaded(Reddit::RedditListing *listing);
    void onSearchLoaded(Reddit::RedditListing *listing);
    void onMeLoaded(const QVariantMap &meData);
    void onMySubredditsLoaded(Reddit::RedditListing *listing);
    void onNotificationsLoaded(Reddit::RedditListing *listing);
    void onChatMessagesLoaded(Reddit::RedditListing *listing);
    void onMessageSent(bool success, const QString &status);
    void onErrorOccurred(const QString &error);
    void onAuthenticationRequired();

private:
    IRedditApiAdapter *m_adapter;
    RedditAuthSession *m_session;
};

} // namespace Reddit

#endif // REDDITSERVICE_H