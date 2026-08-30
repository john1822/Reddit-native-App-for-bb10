#include "HttpClient.h"
#include "JsonParser.h"
#include <QUrl>
#include <QSslConfiguration>
#include <QSslError>
#include <QDebug>

using namespace Reddit;

static const char* REDDIT_DEFAULT_CLIENT_ID = "ohXpoqrZYub1kg";
static const char* REDDIT_CLIENT_AUTH_HEADER = "Basic b2hYcG9xclpZdWIxa2c6"; // ohXpoqrZYub1kg:
static const char* REDDIT_USER_AGENT = "Reddit/Version 2024.04.0/Build 1391236/Android 9";

HttpClient::HttpClient(QObject *parent)
    : QObject(parent)
    , m_running(false)
    , m_authenticating(false)
    , m_accessToken("")
    , m_userAccessToken("")
    , m_userRefreshToken("")
    , m_userClientId(REDDIT_DEFAULT_CLIENT_ID)
    , m_refreshingUserToken(false)
    , m_nam(new QNetworkAccessManager(this))
{
}

HttpClient::~HttpClient()
{
}

void HttpClient::setUserAuth(const QString &accessToken, const QString &refreshToken, int expiresIn, const QString &clientId)
{
    m_userAccessToken = accessToken;
    m_userRefreshToken = refreshToken;
    m_userClientId = clientId.isEmpty() ? QString(REDDIT_DEFAULT_CLIENT_ID) : clientId;
    m_userTokenExpiry = QDateTime::currentDateTimeUtc().addSecs(expiresIn > 0 ? (expiresIn - 300) : 3600);

    qDebug() << "[HttpClient] User session configured. Access token valid until:" << m_userTokenExpiry.toString();
    emit userAuthChanged();
}

void HttpClient::clearUserAuth()
{
    m_userAccessToken = "";
    m_userRefreshToken = "";
    m_userTokenExpiry = QDateTime();
    qDebug() << "[HttpClient] User session cleared. Reverting to anonymous client.";
    emit userAuthChanged();
}

void HttpClient::exchangeAuthCode(const QString &code, const QString &clientId, const QString &redirectUri, const QString &clientSecret)
{
    m_running = true;
    emit runningChanged(true);

    QString activeClientId = clientId.trimmed().isEmpty() ? QString(REDDIT_DEFAULT_CLIENT_ID) : clientId.trimmed();
    m_userClientId = activeClientId;

    QString credentials = QString("%1:%2").arg(activeClientId).arg(clientSecret.trimmed());
    QString authHeaderValue = QString("Basic %1").arg(QString::fromUtf8(credentials.toUtf8().toBase64()));

    qDebug() << "[HttpClient] Exchanging OAuth authorization code with client_id:" << activeClientId;

    QNetworkRequest request;
    request.setUrl(QUrl("https://www.reddit.com/api/v1/access_token"));
    request.setRawHeader("Authorization", authHeaderValue.toUtf8());
    request.setRawHeader("User-Agent", REDDIT_USER_AGENT);
    request.setHeader(QNetworkRequest::ContentTypeHeader, "application/x-www-form-urlencoded");

    QString rUri = redirectUri.trimmed().isEmpty() ? "http://127.0.0.1:8080/callback" : redirectUri.trimmed();
    QString bodyStr = QString("grant_type=authorization_code&code=%1&redirect_uri=%2")
                      .arg(QString::fromUtf8(QUrl::toPercentEncoding(code.trimmed())))
                      .arg(QString::fromUtf8(QUrl::toPercentEncoding(rUri)));

    QNetworkReply *reply = m_nam->post(request, bodyStr.toUtf8());
    connect(reply, SIGNAL(finished()), this, SLOT(onUserTokenExchangeFinished()));
    connect(reply, SIGNAL(sslErrors(QList<QSslError>)), reply, SLOT(ignoreSslErrors()));
}

void HttpClient::loginWithPassword(const QString &username, const QString &password, const QString &clientId, const QString &clientSecret)
{
    m_running = true;
    emit runningChanged(true);

    QString activeClientId = clientId.trimmed().isEmpty() ? QString(REDDIT_DEFAULT_CLIENT_ID) : clientId.trimmed();
    m_userClientId = activeClientId;

    QString credentials = QString("%1:%2").arg(activeClientId).arg(clientSecret.trimmed());
    QString authHeaderValue = QString("Basic %1").arg(QString::fromUtf8(credentials.toUtf8().toBase64()));

    qDebug() << "[HttpClient] Logging in via password flow for user:" << username;

    QNetworkRequest request;
    request.setUrl(QUrl("https://www.reddit.com/api/v1/access_token"));
    request.setRawHeader("Authorization", authHeaderValue.toUtf8());
    request.setRawHeader("User-Agent", REDDIT_USER_AGENT);
    request.setHeader(QNetworkRequest::ContentTypeHeader, "application/x-www-form-urlencoded");

    QString bodyStr = QString("grant_type=password&username=%1&password=%2")
                      .arg(QString::fromUtf8(QUrl::toPercentEncoding(username.trimmed())))
                      .arg(QString::fromUtf8(QUrl::toPercentEncoding(password)));

    QNetworkReply *reply = m_nam->post(request, bodyStr.toUtf8());
    connect(reply, SIGNAL(finished()), this, SLOT(onUserTokenExchangeFinished()));
    connect(reply, SIGNAL(sslErrors(QList<QSslError>)), reply, SLOT(ignoreSslErrors()));
}

void HttpClient::onUserTokenExchangeFinished()
{
    QNetworkReply *reply = qobject_cast<QNetworkReply*>(sender());
    m_running = false;
    emit runningChanged(false);

    if (reply) {
        if (reply->error() == QNetworkReply::NoError) {
            QByteArray data = reply->readAll();
            QVariant parsed = JsonParser::parse(data);
            if (parsed.canConvert<QVariantMap>()) {
                QVariantMap map = parsed.toMap();
                if (map.contains("access_token")) {
                    QString accToken = map["access_token"].toString();
                    QString refToken = map.value("refresh_token", "").toString();
                    int expiresIn = map.value("expires_in", 3600).toInt();
                    QString scope = map.value("scope", "").toString();

                    setUserAuth(accToken, refToken, expiresIn, m_userClientId);
                    qDebug() << "[HttpClient] Successfully acquired User OAuth Token!";
                    emit userTokenAcquired(accToken, refToken, expiresIn, scope);
                    processQueuedRequests();
                    reply->deleteLater();
                    return;
                } else if (map.contains("error")) {
                    QString err = map.value("error").toString();
                    qWarning() << "[HttpClient] OAuth Exchange Error:" << err;
                    emit userTokenFailed("OAuth Error: " + err);
                }
            }
        } else {
            qWarning() << "[HttpClient] OAuth Token exchange failed:" << reply->errorString();
            emit userTokenFailed(reply->errorString());
        }
        reply->deleteLater();
    }
}

void HttpClient::refreshUserToken()
{
    if (m_userRefreshToken.isEmpty() || m_refreshingUserToken) return;

    m_refreshingUserToken = true;
    m_running = true;
    emit runningChanged(true);

    qDebug() << "[HttpClient] Refreshing user access token...";

    QString activeClientId = m_userClientId.isEmpty() ? QString(REDDIT_DEFAULT_CLIENT_ID) : m_userClientId;
    QString authHeaderValue = QString("Basic %1").arg(QString::fromUtf8(QString("%1:").arg(activeClientId).toUtf8().toBase64()));

    QNetworkRequest request;
    request.setUrl(QUrl("https://www.reddit.com/api/v1/access_token"));
    request.setRawHeader("Authorization", authHeaderValue.toUtf8());
    request.setRawHeader("User-Agent", REDDIT_USER_AGENT);
    request.setHeader(QNetworkRequest::ContentTypeHeader, "application/x-www-form-urlencoded");

    QString bodyStr = QString("grant_type=refresh_token&refresh_token=%1")
                      .arg(QString::fromUtf8(QUrl::toPercentEncoding(m_userRefreshToken)));

    QNetworkReply *reply = m_nam->post(request, bodyStr.toUtf8());
    connect(reply, SIGNAL(finished()), this, SLOT(onUserTokenRefreshFinished()));
    connect(reply, SIGNAL(sslErrors(QList<QSslError>)), reply, SLOT(ignoreSslErrors()));
}

void HttpClient::onUserTokenRefreshFinished()
{
    QNetworkReply *reply = qobject_cast<QNetworkReply*>(sender());
    m_refreshingUserToken = false;
    m_running = false;
    emit runningChanged(false);

    if (reply) {
        if (reply->error() == QNetworkReply::NoError) {
            QByteArray data = reply->readAll();
            QVariant parsed = JsonParser::parse(data);
            if (parsed.canConvert<QVariantMap>()) {
                QVariantMap map = parsed.toMap();
                if (map.contains("access_token")) {
                    QString accToken = map["access_token"].toString();
                    int expiresIn = map.value("expires_in", 3600).toInt();
                    m_userAccessToken = accToken;
                    m_userTokenExpiry = QDateTime::currentDateTimeUtc().addSecs(expiresIn - 300);

                    qDebug() << "[HttpClient] User OAuth Token Refreshed successfully!";
                    emit userTokenRefreshed(accToken, expiresIn);
                    processQueuedRequests();
                    reply->deleteLater();
                    return;
                }
            }
        }
        qWarning() << "[HttpClient] User token refresh failed:" << reply->errorString();
        reply->deleteLater();
    }
}

void HttpClient::ensureAuthenticated()
{
    // If we have a user session with refresh token, refresh user session
    if (!m_userRefreshToken.isEmpty() && (!m_userTokenExpiry.isValid() || QDateTime::currentDateTimeUtc() >= m_userTokenExpiry)) {
        refreshUserToken();
        return;
    }

    // Otherwise, ensure anonymous client token is active
    if (m_authenticating) return;

    m_authenticating = true;
    m_running = true;
    emit runningChanged(true);

    qDebug() << "[HttpClient] Requesting anonymous OAuth access token...";

    QNetworkRequest request;
    request.setUrl(QUrl("https://www.reddit.com/api/v1/access_token"));
    request.setRawHeader("Authorization", REDDIT_CLIENT_AUTH_HEADER);
    request.setRawHeader("User-Agent", REDDIT_USER_AGENT);
    request.setHeader(QNetworkRequest::ContentTypeHeader, "application/x-www-form-urlencoded");

    QByteArray body = "grant_type=https://oauth.reddit.com/grants/installed_client&device_id=b2a543e0-6644-482c-8822-494b29bb8b00";

    QNetworkReply *reply = m_nam->post(request, body);
    connect(reply, SIGNAL(finished()), this, SLOT(onAuthReplyFinished()));
    connect(reply, SIGNAL(sslErrors(QList<QSslError>)), reply, SLOT(ignoreSslErrors()));
}

void HttpClient::onAuthReplyFinished()
{
    QNetworkReply *reply = qobject_cast<QNetworkReply*>(sender());
    m_authenticating = false;

    if (reply) {
        if (reply->error() == QNetworkReply::NoError) {
            QByteArray data = reply->readAll();
            QVariant parsed = JsonParser::parse(data);
            if (parsed.canConvert<QVariantMap>()) {
                QVariantMap map = parsed.toMap();
                if (map.contains("access_token")) {
                    m_accessToken = map["access_token"].toString();
                    int expiresIn = map.value("expires_in", 86400).toInt();
                    m_tokenExpiry = QDateTime::currentDateTimeUtc().addSecs(expiresIn - 300);
                    qDebug() << "[HttpClient] Successfully acquired Reddit OAuth access token. Valid for:" << expiresIn << "seconds";
                    processQueuedRequests();
                    reply->deleteLater();
                    return;
                }
            }
        }
        qWarning() << "[HttpClient] Failed to acquire OAuth token:" << reply->errorString();
        emit requestError("Authentication failed: " + reply->errorString());
        reply->deleteLater();
    }

    m_running = false;
    emit runningChanged(false);
}

QString HttpClient::activeToken() const
{
    // Prioritize user token if valid
    if (!m_userAccessToken.isEmpty() && m_userTokenExpiry.isValid() && QDateTime::currentDateTimeUtc() < m_userTokenExpiry) {
        return m_userAccessToken;
    }
    return m_accessToken;
}

void HttpClient::processQueuedRequests()
{
    while (!m_queuedRequests.isEmpty()) {
        QueuedRequest req = m_queuedRequests.dequeue();
        if (req.method == QueuedRequest::MethodGet) {
            executeGet(req.url);
        } else {
            executePost(req.url, req.data);
        }
    }
}

void HttpClient::get(const QString &url)
{
    QString token = activeToken();
    if (token.isEmpty()) {
        QueuedRequest req;
        req.method = QueuedRequest::MethodGet;
        req.url = url;
        m_queuedRequests.enqueue(req);
        ensureAuthenticated();
        return;
    }

    executeGet(url);
}

void HttpClient::executeGet(const QString &url)
{
    m_running = true;
    emit runningChanged(true);

    QNetworkRequest request;
    request.setUrl(QUrl(url));
    request.setRawHeader("User-Agent", REDDIT_USER_AGENT);
    request.setRawHeader("Accept", "application/json");
    
    QString token = activeToken();
    if (!token.isEmpty()) {
        request.setRawHeader("Authorization", QString("Bearer %1").arg(token).toUtf8());
    }

    qDebug() << "[HttpClient] GET" << url << (token == m_userAccessToken && !m_userAccessToken.isEmpty() ? "(Authenticated User)" : "(Anonymous)");

    QNetworkReply *reply = m_nam->get(request);
    connect(reply, SIGNAL(finished()), this, SLOT(onReplyFinished()));
    connect(reply, SIGNAL(sslErrors(QList<QSslError>)), reply, SLOT(ignoreSslErrors()));
}

void HttpClient::post(const QString &url, const QByteArray &data)
{
    QString token = activeToken();
    if (token.isEmpty()) {
        QueuedRequest req;
        req.method = QueuedRequest::MethodPost;
        req.url = url;
        req.data = data;
        m_queuedRequests.enqueue(req);
        ensureAuthenticated();
        return;
    }

    executePost(url, data);
}

void HttpClient::postForm(const QString &url, const QByteArray &formData)
{
    m_running = true;
    emit runningChanged(true);

    QNetworkRequest request;
    request.setUrl(QUrl(url));
    request.setHeader(QNetworkRequest::ContentTypeHeader, "application/x-www-form-urlencoded");
    request.setRawHeader("User-Agent", REDDIT_USER_AGENT);
    request.setRawHeader("Accept", "application/json");

    QString token = activeToken();
    if (!token.isEmpty()) {
        request.setRawHeader("Authorization", QString("Bearer %1").arg(token).toUtf8());
    }

    qDebug() << "[HttpClient] POST form" << url;

    QNetworkReply *reply = m_nam->post(request, formData);
    connect(reply, SIGNAL(finished()), this, SLOT(onReplyFinished()));
    connect(reply, SIGNAL(sslErrors(QList<QSslError>)), reply, SLOT(ignoreSslErrors()));
}

void HttpClient::executePost(const QString &url, const QByteArray &data)
{
    m_running = true;
    emit runningChanged(true);

    QNetworkRequest request;
    request.setUrl(QUrl(url));
    request.setHeader(QNetworkRequest::ContentTypeHeader, "application/json");
    request.setRawHeader("User-Agent", REDDIT_USER_AGENT);
    request.setRawHeader("Accept", "application/json");

    QString token = activeToken();
    if (!token.isEmpty()) {
        request.setRawHeader("Authorization", QString("Bearer %1").arg(token).toUtf8());
    }

    qDebug() << "[HttpClient] POST" << url;

    QNetworkReply *reply = m_nam->post(request, data);
    connect(reply, SIGNAL(finished()), this, SLOT(onReplyFinished()));
    connect(reply, SIGNAL(sslErrors(QList<QSslError>)), reply, SLOT(ignoreSslErrors()));
}

void HttpClient::onReplyFinished()
{
    QNetworkReply *reply = qobject_cast<QNetworkReply*>(sender());
    if (reply) {
        // Check for redirects
        QVariant redirectVar = reply->attribute(QNetworkRequest::RedirectionTargetAttribute);
        if (redirectVar.isValid()) {
            QUrl redirectUrl = reply->url().resolved(redirectVar.toUrl());
            qDebug() << "[HttpClient] Following redirect to:" << redirectUrl.toString();
            reply->deleteLater();
            executeGet(redirectUrl.toString());
            return;
        }

        int statusCode = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();

        if (reply->error() == QNetworkReply::NoError) {
            emit requestCompleted(reply);
        } else if (statusCode == 401 || reply->error() == QNetworkReply::AuthenticationRequiredError) {
            qWarning() << "[HttpClient] 401 Unauthorized on" << reply->url().toString() << "- refreshing user token or falling back to anonymous client";
            QString failedUrl = reply->url().toString();
            reply->deleteLater();

            if (!m_userRefreshToken.isEmpty() && !m_refreshingUserToken) {
                refreshUserToken();
            } else {
                // Temporarily revert to anonymous token and re-execute
                m_userAccessToken = "";
                m_userTokenExpiry = QDateTime();
                if (m_accessToken.isEmpty()) {
                    ensureAuthenticated();
                } else {
                    executeGet(failedUrl);
                }
            }
            return;
        } else {
            qWarning() << "[HttpClient] Request error:" << reply->errorString() << "Status:" << statusCode << "URL:" << reply->url().toString();
            emit requestError(reply->errorString());
            reply->deleteLater();
        }
    }

    if (m_queuedRequests.isEmpty()) {
        m_running = false;
        emit runningChanged(false);
    }
}