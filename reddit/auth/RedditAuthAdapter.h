#ifndef REDDITAUTHADAPTER_H
#define REDDITAUTHADAPTER_H

#include <QObject>
#include "IRedditApiAdapter.h"
#include "RedditAuthSession.h"
#include <QString>

namespace Reddit {

class RedditAuthAdapter : public QObject
{
    Q_OBJECT
public:
    explicit RedditAuthAdapter(IRedditApiAdapter *apiAdapter, QObject *parent = 0);
    virtual ~RedditAuthAdapter();

    // Authentication operations
    void login();
    void logout();
    bool isAuthenticated() const;
    RedditAuthSession *session() const;

    // Refresh token
    void refreshToken();

signals:
    void authenticationSucceeded(RedditAuthSession *session);
    void authenticationFailed(QString error);
    void sessionExpired();
    void tokenRefreshed(RedditAuthSession *session);
    void loginRequired();

private:
    IRedditApiAdapter *m_apiAdapter;
    RedditAuthSession *m_session;
};

} // namespace Reddit

#endif // REDDITAUTHADAPTER_H