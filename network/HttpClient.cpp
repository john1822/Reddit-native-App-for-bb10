#include "HttpClient.h"
#include "JsonParser.h"
#include <QUrl>
#include <QSslConfiguration>
#include <QSslError>
#include <QDebug>

using namespace Reddit;

static const char* REDDIT_CLIENT_AUTH_HEADER = "Basic b2hYcG9xclpZdWIxa2c6"; // ohXpoqrZYub1kg:
static const char* REDDIT_USER_AGENT = "Reddit/Version 2024.04.0/Build 1391236/Android 9";

HttpClient::HttpClient(QObject *parent)
    : QObject(parent)
    , m_running(false)
    , m_authenticating(false)
    , m_accessToken("")
    , m_nam(new QNetworkAccessManager(this))
{
}

HttpClient::~HttpClient()
{
}

void HttpClient::ensureAuthenticated()
{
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
    if (m_accessToken.isEmpty() || !m_tokenExpiry.isValid() || QDateTime::currentDateTimeUtc() >= m_tokenExpiry) {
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
    if (!m_accessToken.isEmpty()) {
        request.setRawHeader("Authorization", QString("Bearer %1").arg(m_accessToken).toUtf8());
    }

    qDebug() << "[HttpClient] GET" << url;

    QNetworkReply *reply = m_nam->get(request);
    connect(reply, SIGNAL(finished()), this, SLOT(onReplyFinished()));
    connect(reply, SIGNAL(sslErrors(QList<QSslError>)), reply, SLOT(ignoreSslErrors()));
}

void HttpClient::post(const QString &url, const QByteArray &data)
{
    if (m_accessToken.isEmpty() || !m_tokenExpiry.isValid() || QDateTime::currentDateTimeUtc() >= m_tokenExpiry) {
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

void HttpClient::executePost(const QString &url, const QByteArray &data)
{
    m_running = true;
    emit runningChanged(true);

    QNetworkRequest request;
    request.setUrl(QUrl(url));
    request.setHeader(QNetworkRequest::ContentTypeHeader, "application/json");
    request.setRawHeader("User-Agent", REDDIT_USER_AGENT);
    request.setRawHeader("Accept", "application/json");
    if (!m_accessToken.isEmpty()) {
        request.setRawHeader("Authorization", QString("Bearer %1").arg(m_accessToken).toUtf8());
    }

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

        if (reply->error() == QNetworkReply::NoError) {
            emit requestCompleted(reply);
        } else {
            qWarning() << "[HttpClient] Request error:" << reply->errorString() << "URL:" << reply->url().toString();
            emit requestError(reply->errorString());
            reply->deleteLater();
        }
    }

    if (m_queuedRequests.isEmpty()) {
        m_running = false;
        emit runningChanged(false);
    }
}