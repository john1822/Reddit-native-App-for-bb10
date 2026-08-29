#include "RedditMediaAdapter.h"
#include <bb/cascades/ImageView>
#include <bb/cascades/Image>

using namespace Reddit;

RedditMediaAdapter::RedditMediaAdapter(QObject *parent)
    : QObject(parent)
{
}

RedditMediaAdapter::~RedditMediaAdapter()
{
}

RedditMedia *RedditMediaAdapter::adapt(const QMap<QString, QVariant> &mediaData)
{
    RedditMedia *media = 0;

    // Determine media type
    if (isGallery(mediaData)) {
        QString galleryUrl = "";
        if (mediaData.contains("images")) {
            QMap<QString, QVariant> firstImage = mediaData["images"].toMap();
            if (firstImage.contains("source")) {
                QMap<QString, QVariant> source = firstImage["source"].toMap();
                galleryUrl = source["url"].toString();
            }
        }
        QMap<QString, QVariant> map;
        map["type"] = "gallery";
        map["url"] = galleryUrl;
        media = new RedditMedia(map, this);
        
        emit mediaProcessed(media);
        return media;
    }

    if (isVideo(mediaData)) {
        QMap<QString, QVariant> map;
        map["type"] = "unsupported";
        map["url"] = "";
        map["description"] = "Video format not supported on BB10";
        media = new RedditMedia(map, this);
        
        emit unsupportedMedia("video");
        return media;
    }

    if (isExternalUrl(mediaData)) {
        QString url = "";
        if (mediaData.contains("url")) {
            url = mediaData["url"].toString();
        }
        QMap<QString, QVariant> map;
        map["type"] = "external url";
        map["url"] = url;
        media = new RedditMedia(map, this);
        
        emit mediaProcessed(media);
        return media;
    }

    // Default to image or unsupported
    if (isImage(mediaData)) {
        QString imageUrl = "";
        if (mediaData.contains("source")) {
            QMap<QString, QVariant> source = mediaData["source"].toMap();
            imageUrl = source["url"].toString();
        } else if (mediaData.contains("url")) {
            imageUrl = mediaData["url"].toString();
        }

        QMap<QString, QVariant> map;
        map["type"] = "image";
        map["url"] = imageUrl;
        map["description"] = "Reddit image";
        media = new RedditMedia(map, this);
        
        emit mediaProcessed(media);
        return media;
    }

    // Unsupported format
    QMap<QString, QVariant> map;
    map["type"] = "unsupported";
    map["url"] = "";
    map["description"] = "Unsupported media format";
    media = new RedditMedia(map, this);
    
    emit unsupportedMedia("unknown");
    return media;
}

RedditMedia *RedditMediaAdapter::fromPostMedia(const QMap<QString, QVariant> &postData)
{
    // Extract media from a post's data
    if (!postData.contains("media")) {
        QMap<QString, QVariant> map;
        map["type"] = "none";
        map["url"] = "";
        RedditMedia *noMedia = new RedditMedia(map, this);
        return noMedia;
    }

    QMap<QString, QVariant> mediaData = postData["media"].toMap();
    return adapt(mediaData);
}

bool RedditMediaAdapter::isImage(const QMap<QString, QVariant> &data)
{
    if (data.contains("type")) {
        QString type = data["type"].toString();
        return type == "image" || type == "png" || type == "jpg" || type == "jpeg" || type == "gif";
    }
    
    return data.contains("source") || data.contains("url");
}

bool RedditMediaAdapter::isGallery(const QMap<QString, QVariant> &data)
{
    if (data.contains("type")) {
        return data["type"].toString() == "gallery";
    }
    return false;
}

bool RedditMediaAdapter::isVideo(const QMap<QString, QVariant> &data)
{
    if (data.contains("type")) {
        return data["type"].toString() == "video";
    }
    return data.contains("is_video") && data["is_video"].toBool();
}

bool RedditMediaAdapter::isExternalUrl(const QMap<QString, QVariant> &data)
{
    if (data.contains("url")) {
        QString url = data["url"].toString();
        return !url.isEmpty() && !url.contains("reddit.com");
    }
    return false;
}