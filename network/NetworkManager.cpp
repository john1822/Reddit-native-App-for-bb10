#include "NetworkManager.h"

using namespace Reddit;

NetworkManager::NetworkManager(QObject *parent)
    : QObject(parent)
    , m_httpClient(new Reddit::HttpClient(this))
    , m_running(false)
{
    connect(m_httpClient, SIGNAL(requestCompleted(QNetworkReply*)),
            this, SLOT(onHttpRequestCompleted(QNetworkReply*)));
    connect(m_httpClient, SIGNAL(requestError(QString)),
            this, SLOT(onHttpError(QString)));
    connect(m_httpClient, SIGNAL(runningChanged(bool)),
            this, SIGNAL(runningChanged(bool)));
}

NetworkManager::~NetworkManager()
{
}

void NetworkManager::get(const QString &url)
{
    m_running = true;
    emit runningChanged(true);
    m_httpClient->get(url);
}

void NetworkManager::post(const QString &url, const QByteArray &data)
{
    m_running = true;
    emit runningChanged(true);
    m_httpClient->post(url, data);
}

void NetworkManager::onHttpRequestCompleted(QNetworkReply *reply)
{
    m_running = false;
    emit runningChanged(false);

    if (reply && reply->error() == QNetworkReply::NoError) {
        emit requestCompleted(reply);
    } else {
        Reddit::NetworkError error = Reddit::NetworkError::unknown();
        emit requestError(error, reply ? reply->errorString() : "Unknown error");
    }
}

void NetworkManager::onHttpError(const QString &errorString)
{
    m_running = false;
    emit runningChanged(false);

    Reddit::NetworkError error = Reddit::NetworkError::unknown();
    emit requestError(error, errorString);
}