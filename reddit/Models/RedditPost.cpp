#include "RedditPost.h"
#include <QUrl>
#include <QVariantList>

using namespace Reddit;

RedditPost::RedditPost(const QMap<QString, QVariant> &data, QObject *parent)
    : QObject(parent)
    , m_score(0)
    , m_upvotes(0)
    , m_downvotes(0)
    , m_commentCount(0)
    , m_isVideo(false)
    , m_isNSFW(false)
    , m_isSaved(false)
    , m_isLocked(false)
    , m_isStickied(false)
    , m_isArchived(false)
    , m_userVote(0)
{
    if (data.contains("id")) m_id = data["id"].toString();
    if (data.contains("name")) m_name = data["name"].toString();
    if (data.contains("title")) m_title = data["title"].toString();
    if (data.contains("author")) m_author = data["author"].toString();
    if (data.contains("subreddit")) m_subreddit = data["subreddit"].toString();
    if (data.contains("subreddit_name_prefixed")) m_subredditDisplayName = data["subreddit_name_prefixed"].toString();
    else if (!m_subreddit.isEmpty()) m_subredditDisplayName = "r/" + m_subreddit;
    
    if (data.contains("score")) m_score = data["score"].toInt();
    if (data.contains("ups")) m_upvotes = data["ups"].toInt();
    else if (data.contains("upvotes")) m_upvotes = data["upvotes"].toInt();
    
    if (data.contains("downs")) m_downvotes = data["downs"].toInt();
    else if (data.contains("downvotes")) m_downvotes = data["downvotes"].toInt();
    
    if (data.contains("num_comments")) m_commentCount = data["num_comments"].toInt();
    else if (data.contains("comment_count")) m_commentCount = data["comment_count"].toInt();
    
    if (data.contains("created_utc")) {
        qint64 utcSeconds = data["created_utc"].toLongLong();
        m_createdAt = QDateTime::fromTime_t(static_cast<uint>(utcSeconds)).toUTC();
    }
    if (data.contains("url")) m_url = data["url"].toString();
    if (data.contains("permalink")) m_permalink = data["permalink"].toString();
    
    if (data.contains("domain")) {
        m_domain = data["domain"].toString();
    } else if (!m_url.isEmpty()) {
        QUrl parsedUrl(m_url);
        m_domain = parsedUrl.host();
    }

    if (data.contains("link_flair_text") && !data["link_flair_text"].isNull()) {
        m_flair = data["link_flair_text"].toString();
    }
    if (data.contains("link_flair_background_color") && !data["link_flair_background_color"].isNull()) {
        m_flairColor = data["link_flair_background_color"].toString();
    }
    
    if (data.contains("selftext")) m_selfText = data["selftext"].toString();
    else if (data.contains("self_text")) m_selfText = data["self_text"].toString();
    
    if (data.contains("thumbnail")) {
        QString thumb = data["thumbnail"].toString();
        if (thumb.startsWith("http://") || thumb.startsWith("https://")) {
            m_thumbnail = thumb;
        }
    }

    // High resolution preview extraction
    if (data.contains("preview") && data["preview"].canConvert<QVariantMap>()) {
        QVariantMap prev = data["preview"].toMap();
        if (prev.contains("images") && prev["images"].canConvert<QVariantList>()) {
            QVariantList imgs = prev["images"].toList();
            if (imgs.size() > 0 && imgs.at(0).canConvert<QVariantMap>()) {
                QVariantMap img0 = imgs.at(0).toMap();
                if (img0.contains("source") && img0["source"].canConvert<QVariantMap>()) {
                    QVariantMap src = img0["source"].toMap();
                    QString srcUrl = src.value("url").toString();
                    srcUrl.replace("&amp;", "&");
                    if (!srcUrl.isEmpty()) {
                        m_previewImage = srcUrl;
                    }
                }
            }
        }
    }

    // Fallbacks for direct image links
    if (m_previewImage.isEmpty()) {
        QString lowerUrl = m_url.toLower();
        if (lowerUrl.endsWith(".jpg") || lowerUrl.endsWith(".jpeg") || lowerUrl.endsWith(".png") || lowerUrl.endsWith(".gif") || lowerUrl.endsWith(".webp") || lowerUrl.contains("i.redd.it") || lowerUrl.contains("preview.redd.it") || lowerUrl.contains("imgur.com")) {
            m_previewImage = m_url;
        } else if (!m_galleryImages.isEmpty()) {
            m_previewImage = m_galleryImages.at(0);
        } else if (!m_thumbnail.isEmpty() && m_thumbnail.startsWith("http")) {
            m_previewImage = m_thumbnail;
        }
    }

    if (m_thumbnail.isEmpty() && !m_previewImage.isEmpty()) {
        m_thumbnail = m_previewImage;
    }

    if (data.contains("media_type")) m_mediaType = data["media_type"].toString();
    if (data.contains("is_video")) m_isVideo = data["is_video"].toBool();

    // Video Stream Extraction
    // 1. Check data["media"]["reddit_video"]["fallback_url"]
    if (data.contains("media") && data["media"].canConvert<QVariantMap>()) {
        QVariantMap mediaMap = data["media"].toMap();
        if (mediaMap.contains("reddit_video") && mediaMap["reddit_video"].canConvert<QVariantMap>()) {
            QVariantMap vidMap = mediaMap["reddit_video"].toMap();
            QString fb = vidMap.value("fallback_url").toString();
            fb.replace("&amp;", "&");
            if (!fb.isEmpty()) {
                m_videoUrl = fb;
                m_isVideo = true;
            }
        }
    }

    // 2. Check data["secure_media"]["reddit_video"]["fallback_url"]
    if (m_videoUrl.isEmpty() && data.contains("secure_media") && data["secure_media"].canConvert<QVariantMap>()) {
        QVariantMap secMedia = data["secure_media"].toMap();
        if (secMedia.contains("reddit_video") && secMedia["reddit_video"].canConvert<QVariantMap>()) {
            QVariantMap vidMap = secMedia["reddit_video"].toMap();
            QString fb = vidMap.value("fallback_url").toString();
            fb.replace("&amp;", "&");
            if (!fb.isEmpty()) {
                m_videoUrl = fb;
                m_isVideo = true;
            }
        }
    }

    // 3. Check data["preview"]["reddit_video_preview"]["fallback_url"]
    if (m_videoUrl.isEmpty() && data.contains("preview") && data["preview"].canConvert<QVariantMap>()) {
        QVariantMap prev = data["preview"].toMap();
        if (prev.contains("reddit_video_preview") && prev["reddit_video_preview"].canConvert<QVariantMap>()) {
            QVariantMap vidMap = prev["reddit_video_preview"].toMap();
            QString fb = vidMap.value("fallback_url").toString();
            fb.replace("&amp;", "&");
            if (!fb.isEmpty()) {
                m_videoUrl = fb;
                m_isVideo = true;
            }
        }
    }

    // 4. Direct video URL fallbacks (e.g. .mp4, .gifv, .webm)
    if (m_videoUrl.isEmpty()) {
        QString lowerUrl = m_url.toLower();
        if (lowerUrl.endsWith(".mp4") || lowerUrl.endsWith(".m3u8") || lowerUrl.endsWith(".webm")) {
            m_videoUrl = m_url;
            m_isVideo = true;
        } else if (lowerUrl.endsWith(".gifv")) {
            QString mp4Url = m_url;
            mp4Url.chop(5); // remove .gifv
            mp4Url.append(".mp4");
            m_videoUrl = mp4Url;
            m_isVideo = true;
        }
    }

    if (data.contains("over_18")) m_isNSFW = data["over_18"].toBool();
    else if (data.contains("is_nsfw")) m_isNSFW = data["is_nsfw"].toBool();
    if (data.contains("saved")) m_isSaved = data["saved"].toBool();
    if (data.contains("locked")) m_isLocked = data["locked"].toBool();
    if (data.contains("stickied")) m_isStickied = data["stickied"].toBool();
    if (data.contains("archived")) m_isArchived = data["archived"].toBool();

    // Reddit Gallery Parsing
    if (data.contains("is_gallery")) {
        m_isGallery = data["is_gallery"].toBool();
    }
    if (data.contains("media_metadata") && data["media_metadata"].canConvert<QVariantMap>()) {
        QVariantMap mediaMeta = data["media_metadata"].toMap();
        if (data.contains("gallery_data") && data["gallery_data"].canConvert<QVariantMap>()) {
            QVariantMap gData = data["gallery_data"].toMap();
            if (gData.contains("items") && gData["items"].canConvert<QVariantList>()) {
                QVariantList items = gData["items"].toList();
                for (int i = 0; i < items.size(); ++i) {
                    QVariantMap itemMap = items.at(i).toMap();
                    QString mediaId = itemMap.value("media_id").toString();
                    if (!mediaId.isEmpty() && mediaMeta.contains(mediaId)) {
                        QVariantMap itemMeta = mediaMeta[mediaId].toMap();
                        if (itemMeta.contains("s") && itemMeta["s"].canConvert<QVariantMap>()) {
                            QVariantMap sMap = itemMeta["s"].toMap();
                            QString imgUrl = sMap.value("u").toString();
                            if (imgUrl.isEmpty()) imgUrl = sMap.value("gif").toString();
                            if (imgUrl.isEmpty()) imgUrl = sMap.value("mp4").toString();
                            imgUrl.replace("&amp;", "&");
                            if (!imgUrl.isEmpty()) {
                                m_galleryImages.append(imgUrl);
                            }
                        }
                    }
                }
            }
        } else {
            for (QVariantMap::const_iterator it = mediaMeta.begin(); it != mediaMeta.end(); ++it) {
                QVariantMap itemMeta = it.value().toMap();
                if (itemMeta.contains("s") && itemMeta["s"].canConvert<QVariantMap>()) {
                    QVariantMap sMap = itemMeta["s"].toMap();
                    QString imgUrl = sMap.value("u").toString();
                    if (imgUrl.isEmpty()) imgUrl = sMap.value("gif").toString();
                    if (imgUrl.isEmpty()) imgUrl = sMap.value("mp4").toString();
                    imgUrl.replace("&amp;", "&");
                    if (!imgUrl.isEmpty()) {
                        m_galleryImages.append(imgUrl);
                    }
                }
            }
        }

        if (m_galleryImages.size() > 0) {
            m_isGallery = true;
            if (m_previewImage.isEmpty()) {
                m_previewImage = m_galleryImages.first();
            }
            if (m_thumbnail.isEmpty()) {
                m_thumbnail = m_galleryImages.first();
            }
        }
    }

    emit loaded();
}

RedditPost::~RedditPost()
{
}

QString RedditPost::id() const { return m_id; }
QString RedditPost::name() const { return m_name; }
QString RedditPost::title() const { return m_title; }
QString RedditPost::author() const { return m_author; }
QString RedditPost::subreddit() const { return m_subreddit; }
QString RedditPost::subredditDisplayName() const { return m_subredditDisplayName; }
int RedditPost::score() const { return m_score; }
int RedditPost::upvotes() const { return m_upvotes; }
int RedditPost::downvotes() const { return m_downvotes; }
int RedditPost::commentCount() const { return m_commentCount; }
QDateTime RedditPost::createdAt() const { return m_createdAt; }
QString RedditPost::url() const { return m_url; }
QString RedditPost::permalink() const { return m_permalink; }
QString RedditPost::selfText() const { return m_selfText; }
QString RedditPost::thumbnail() const { return m_thumbnail; }
QString RedditPost::previewImage() const { return m_previewImage; }
QString RedditPost::mediaType() const { return m_mediaType; }
QString RedditPost::flair() const { return m_flair; }
QString RedditPost::flairColor() const { return m_flairColor; }
QString RedditPost::domain() const { return m_domain; }
bool RedditPost::isVideo() const { return m_isVideo; }
QString RedditPost::videoUrl() const { return m_videoUrl; }
bool RedditPost::isNSFW() const { return m_isNSFW; }
bool RedditPost::isSaved() const { return m_isSaved; }
bool RedditPost::isLocked() const { return m_isLocked; }
bool RedditPost::isStickied() const { return m_isStickied; }
bool RedditPost::isArchived() const { return m_isArchived; }
int RedditPost::userVote() const { return m_userVote; }
bool RedditPost::isGallery() const { return m_isGallery; }
QStringList RedditPost::galleryImages() const { return m_galleryImages; }
int RedditPost::galleryCount() const { return m_galleryImages.size(); }

RedditPost *RedditPost::fromJson(const QMap<QString, QVariant> &json, QObject *parent)
{
    RedditPost *post = new RedditPost(json, parent);
    return post;
}