#ifndef REDDITMEDIAADAPTER_H
#define REDDITMEDIAADAPTER_H

#include <QObject>
#include <QString>
#include <QMap>
#include <QVariant>
#include "RedditMedia.h"

namespace Reddit {

class RedditMediaAdapter : public QObject
{
    Q_OBJECT
public:
    explicit RedditMediaAdapter(QObject *parent = 0);
    virtual ~RedditMediaAdapter();

    // Determine media type and construct appropriate media object
    RedditMedia *adapt(const QMap<QString, QVariant> &mediaData);

    // Get displayable media for a post
    RedditMedia *fromPostMedia(const QMap<QString, QVariant> &postData);

signals:
    void mediaProcessed(Reddit::RedditMedia *media);
    void unsupportedMedia(const QString &mediaType);
    void errorOccurred(const QString &error);

private:
    bool isImage(const QMap<QString, QVariant> &data);
    bool isGallery(const QMap<QString, QVariant> &data);
    bool isVideo(const QMap<QString, QVariant> &data);
    bool isExternalUrl(const QMap<QString, QVariant> &data);
};

} // namespace Reddit

#endif // REDDITMEDIAADAPTER_H