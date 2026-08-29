#ifndef WEBIMAGEVIEW_H
#define WEBIMAGEVIEW_H

#include <bb/cascades/ImageView>
#include <QUrl>
#include <QNetworkAccessManager>
#include <QNetworkReply>

class WebImageView : public bb::cascades::ImageView
{
    Q_OBJECT
    Q_PROPERTY(QUrl url READ url WRITE setUrl NOTIFY urlChanged)
    Q_PROPERTY(bool isLoading READ isLoading NOTIFY loadingChanged)

public:
    explicit WebImageView(bb::cascades::Container *parent = 0);
    virtual ~WebImageView();

    QUrl url() const;
    void setUrl(const QUrl &url);
    bool isLoading() const;

signals:
    void urlChanged(const QUrl &url);
    void loadingChanged(bool isLoading);

private slots:
    void onReplyFinished();

private:
    QUrl m_url;
    bool m_loading;
    QNetworkReply *m_reply;
    static QNetworkAccessManager *s_nam;
    static QString s_cacheDir;
};

#endif // WEBIMAGEVIEW_H
