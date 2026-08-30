#include "WebImageView.h"
#include <QCryptographicHash>
#include <QDir>
#include <QFile>
#include <QNetworkRequest>

QNetworkAccessManager *WebImageView::s_nam = 0;
QString WebImageView::s_cacheDir = "";

WebImageView::WebImageView(bb::cascades::Container *parent)
    : bb::cascades::ImageView(parent)
    , m_loading(false)
    , m_reply(0)
{
    if (!s_nam) {
        s_nam = new QNetworkAccessManager();
        s_cacheDir = "data/imgcache";
        QDir().mkpath(s_cacheDir);
    }
}

WebImageView::~WebImageView()
{
    if (m_reply) {
        m_reply->disconnect(this);
        m_reply->abort();
        m_reply->deleteLater();
        m_reply = 0;
    }
}

QUrl WebImageView::url() const
{
    return m_url;
}

void WebImageView::setUrl(const QUrl &url)
{
    if (m_url == url) return;

    if (m_reply) {
        m_reply->disconnect(this);
        m_reply->abort();
        m_reply->deleteLater();
        m_reply = 0;
    }

    m_url = url;
    emit urlChanged(m_url);

    QString urlStr = m_url.toString().trimmed();
    if (urlStr.isEmpty()) {
        resetImage();
        resetImageSource();
        m_loading = false;
        emit loadingChanged(false);
        return;
    }

    if (urlStr.startsWith("asset:///") || urlStr.startsWith("file:///")) {
        setImageSource(m_url);
        m_loading = false;
        emit loadingChanged(false);
        return;
    }

    // Hash URL for disk cache
    QByteArray hash = QCryptographicHash::hash(urlStr.toUtf8(), QCryptographicHash::Md5).toHex();
    QString ext = ".jpg";
    if (urlStr.contains(".png", Qt::CaseInsensitive)) ext = ".png";
    else if (urlStr.contains(".gif", Qt::CaseInsensitive)) ext = ".gif";

    QString filePath = s_cacheDir + "/" + QString(hash) + ext;
    QDir dir;
    QString absPath = dir.absoluteFilePath(filePath);

    if (QFile::exists(absPath) && QFile(absPath).size() > 0) {
        setImageSource(QUrl("file://" + absPath));
        m_loading = false;
        emit loadingChanged(false);
        return;
    }

    // Need to download
    m_loading = true;
    emit loadingChanged(true);

    QNetworkRequest request(m_url);
    request.setRawHeader("User-Agent", "BlackBerry10:com.BB10Dev.BB10RedditClient:v1.4.0 (by /u/bb10dev)");
    m_reply = s_nam->get(request);
    connect(m_reply, SIGNAL(finished()), this, SLOT(onReplyFinished()));
    connect(m_reply, SIGNAL(sslErrors(QList<QSslError>)), m_reply, SLOT(ignoreSslErrors()));
}

bool WebImageView::isLoading() const
{
    return m_loading;
}

void WebImageView::onReplyFinished()
{
    QNetworkReply *reply = qobject_cast<QNetworkReply*>(sender());
    if (!reply) return;

    reply->disconnect(this);
    m_loading = false;
    emit loadingChanged(false);

    if (reply->error() == QNetworkReply::NoError) {
        QByteArray data = reply->readAll();
        if (data.size() > 0) {
            QString urlStr = m_url.toString().trimmed();
            QByteArray hash = QCryptographicHash::hash(urlStr.toUtf8(), QCryptographicHash::Md5).toHex();
            QString ext = ".jpg";
            if (urlStr.contains(".png", Qt::CaseInsensitive)) ext = ".png";
            else if (urlStr.contains(".gif", Qt::CaseInsensitive)) ext = ".gif";

            QString filePath = s_cacheDir + "/" + QString(hash) + ext;
            QDir dir;
            QString absPath = dir.absoluteFilePath(filePath);

            QFile f(absPath);
            if (f.open(QIODevice::WriteOnly)) {
                f.write(data);
                f.close();
                setImageSource(QUrl("file://" + absPath));
            }
        }
    }

    if (m_reply == reply) {
        m_reply = 0;
    }
    reply->deleteLater();
}
