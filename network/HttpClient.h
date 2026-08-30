#ifndef HTTPCLIENT_H
#define HTTPCLIENT_H

#include <QObject>
#include <QNetworkAccessManager>
#include <QNetworkRequest>
#include <QNetworkReply>
#include <QString>
#include <QQueue>
#include <QDateTime>

namespace Reddit {

struct QueuedRequest {
    enum Method { MethodGet, MethodPost };
    Method method;
    QString url;
    QByteArray data;
};

class HttpClient : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool running READ isRunning NOTIFY runningChanged)
    Q_PROPERTY(bool isUserAuthenticated READ isUserAuthenticated NOTIFY userAuthChanged)

public:
    explicit HttpClient(QObject *parent = 0);
    virtual ~HttpClient();

    bool isRunning() const { return m_running; }
    bool isUserAuthenticated() const { return !m_userAccessToken.isEmpty() && m_userTokenExpiry.isValid() && QDateTime::currentDateTimeUtc() < m_userTokenExpiry; }

    void get(const QString &url);
    void post(const QString &url, const QByteArray &data);
    void postForm(const QString &url, const QByteArray &formData);

    // User OAuth Operations
    void setUserAuth(const QString &accessToken, const QString &refreshToken, int expiresIn, const QString &clientId);
    void clearUserAuth();
    void exchangeAuthCode(const QString &code, const QString &clientId, const QString &redirectUri, const QString &clientSecret = "");
    void loginWithPassword(const QString &username, const QString &password, const QString &clientId, const QString &clientSecret = "");
    void refreshUserToken();

    QString userAccessToken() const { return m_userAccessToken; }
    QString userRefreshToken() const { return m_userRefreshToken; }

signals:
    void requestCompleted(QNetworkReply *reply);
    void requestError(const QString &error);
    void runningChanged(bool running);
    void userAuthChanged();
    void userTokenAcquired(const QString &accessToken, const QString &refreshToken, int expiresIn, const QString &scope);
    void userTokenFailed(const QString &error);
    void userTokenRefreshed(const QString &accessToken, int expiresIn);

public slots:
    void onReplyFinished();
    void onAuthReplyFinished();
    void onUserTokenExchangeFinished();
    void onUserTokenRefreshFinished();

private:
    void ensureAuthenticated();
    void executeGet(const QString &url);
    void executePost(const QString &url, const QByteArray &data);
    void processQueuedRequests();
    QString activeToken() const;

    bool m_running;
    bool m_authenticating;
    QString m_accessToken;
    QDateTime m_tokenExpiry;

    // User Authenticated OAuth State
    QString m_userAccessToken;
    QString m_userRefreshToken;
    QDateTime m_userTokenExpiry;
    QString m_userClientId;
    bool m_refreshingUserToken;

    QNetworkAccessManager *m_nam;
    QQueue<QueuedRequest> m_queuedRequests;
};

} // namespace Reddit

#endif // HTTPCLIENT_H