#ifndef NETWORKMANAGER_H
#define NETWORKMANAGER_H

#include <QObject>
#include "HttpClient.h"
#include "NetworkError.h"
#include <QString>
#include <QNetworkReply>

namespace Reddit {

class NetworkManager : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool running READ isRunning NOTIFY runningChanged)

public:
    explicit NetworkManager(QObject *parent = 0);
    virtual ~NetworkManager();

    bool isRunning() const { return m_httpClient ? m_httpClient->isRunning() : false; }
    Reddit::HttpClient *httpClient() const { return m_httpClient; }

    void get(const QString &url);
    void post(const QString &url, const QByteArray &data);

signals:
    void requestCompleted(QNetworkReply *reply);
    void requestError(const Reddit::NetworkError &error, const QString &errorString);
    void runningChanged(bool running);

public slots:
    void onHttpRequestCompleted(QNetworkReply *reply);
    void onHttpError(const QString &errorString);

private:
    Reddit::HttpClient *m_httpClient;
    bool m_running;
};

} // namespace Reddit

#endif // NETWORKMANAGER_H