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

public:
    explicit HttpClient(QObject *parent = 0);
    virtual ~HttpClient();

    bool isRunning() const { return m_running; }

    void get(const QString &url);
    void post(const QString &url, const QByteArray &data);

signals:
    void requestCompleted(QNetworkReply *reply);
    void requestError(const QString &error);
    void runningChanged(bool running);

public slots:
    void onReplyFinished();
    void onAuthReplyFinished();

private:
    void ensureAuthenticated();
    void executeGet(const QString &url);
    void executePost(const QString &url, const QByteArray &data);
    void processQueuedRequests();

    bool m_running;
    bool m_authenticating;
    QString m_accessToken;
    QDateTime m_tokenExpiry;
    QNetworkAccessManager *m_nam;
    QQueue<QueuedRequest> m_queuedRequests;
};

} // namespace Reddit

#endif // HTTPCLIENT_H