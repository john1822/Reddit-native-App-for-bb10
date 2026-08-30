#ifndef REDDITPOST_H
#define REDDITPOST_H

#include <QObject>
#include <QString>
#include <QStringList>
#include <QMap>
#include <QVariant>
#include <QDateTime>

namespace Reddit {

class RedditPost : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString id READ id CONSTANT)
    Q_PROPERTY(QString name READ name CONSTANT)
    Q_PROPERTY(QString title READ title CONSTANT)
    Q_PROPERTY(QString author READ author CONSTANT)
    Q_PROPERTY(QString subreddit READ subreddit CONSTANT)
    Q_PROPERTY(QString subredditDisplayName READ subredditDisplayName CONSTANT)
    Q_PROPERTY(int score READ score CONSTANT)
    Q_PROPERTY(int upvotes READ upvotes CONSTANT)
    Q_PROPERTY(int downvotes READ downvotes CONSTANT)
    Q_PROPERTY(int commentCount READ commentCount CONSTANT)
    Q_PROPERTY(QDateTime createdAt READ createdAt CONSTANT)
    Q_PROPERTY(QString url READ url CONSTANT)
    Q_PROPERTY(QString permalink READ permalink CONSTANT)
    Q_PROPERTY(QString selfText READ selfText CONSTANT)
    Q_PROPERTY(QString thumbnail READ thumbnail CONSTANT)
    Q_PROPERTY(QString previewImage READ previewImage CONSTANT)
    Q_PROPERTY(QString mediaType READ mediaType CONSTANT)
    Q_PROPERTY(QString flair READ flair CONSTANT)
    Q_PROPERTY(QString flairColor READ flairColor CONSTANT)
    Q_PROPERTY(QString domain READ domain CONSTANT)
    Q_PROPERTY(bool isVideo READ isVideo CONSTANT)
    Q_PROPERTY(QString videoUrl READ videoUrl CONSTANT)
    Q_PROPERTY(bool isNSFW READ isNSFW CONSTANT)
    Q_PROPERTY(bool isSaved READ isSaved CONSTANT)
    Q_PROPERTY(bool isLocked READ isLocked CONSTANT)
    Q_PROPERTY(bool isStickied READ isStickied CONSTANT)
    Q_PROPERTY(bool isArchived READ isArchived CONSTANT)
    Q_PROPERTY(int userVote READ userVote CONSTANT)

    Q_PROPERTY(bool isGallery READ isGallery CONSTANT)
    Q_PROPERTY(QStringList galleryImages READ galleryImages CONSTANT)
    Q_PROPERTY(int galleryCount READ galleryCount CONSTANT)

public:
    explicit RedditPost(const QMap<QString, QVariant> &data, QObject *parent = 0);
    virtual ~RedditPost();

    QString id() const;
    QString name() const;
    QString title() const;
    QString author() const;
    QString subreddit() const;
    QString subredditDisplayName() const;
    int score() const;
    int upvotes() const;
    int downvotes() const;
    int commentCount() const;
    QDateTime createdAt() const;
    QString url() const;
    QString permalink() const;
    QString selfText() const;
    QString thumbnail() const;
    QString previewImage() const;
    QString mediaType() const;
    QString flair() const;
    QString flairColor() const;
    QString domain() const;
    bool isVideo() const;
    QString videoUrl() const;
    bool isNSFW() const;
    bool isSaved() const;
    bool isLocked() const;
    bool isStickied() const;
    bool isArchived() const;
    int userVote() const;
    bool isGallery() const;
    QStringList galleryImages() const;
    int galleryCount() const;

    static RedditPost *fromJson(const QMap<QString, QVariant> &json, QObject *parent = 0);

signals:
    void loaded();

private:
    QString m_id;
    QString m_name;
    QString m_title;
    QString m_author;
    QString m_subreddit;
    QString m_subredditDisplayName;
    int m_score;
    int m_upvotes;
    int m_downvotes;
    int m_commentCount;
    QDateTime m_createdAt;
    QString m_url;
    QString m_permalink;
    QString m_selfText;
    QString m_thumbnail;
    QString m_previewImage;
    QString m_mediaType;
    QString m_flair;
    QString m_flairColor;
    QString m_domain;
    bool m_isVideo;
    QString m_videoUrl;
    bool m_isNSFW;
    bool m_isSaved;
    bool m_isLocked;
    bool m_isStickied;
    bool m_isArchived;
    int m_userVote;
    bool m_isGallery;
    QStringList m_galleryImages;
};

} // namespace Reddit

#endif // REDDITPOST_H