#ifndef REDDITSUBREDDIT_H
#define REDDITSUBREDDIT_H

#include <QObject>
#include <QString>
#include <QMap>
#include <QVariant>

namespace Reddit {

class RedditSubreddit : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString id READ id CONSTANT)
    Q_PROPERTY(QString title READ title CONSTANT)
    Q_PROPERTY(QString displayName READ displayName CONSTANT)
    Q_PROPERTY(QString description READ description CONSTANT)
    Q_PROPERTY(int subscriberCount READ subscriberCount CONSTANT)
    Q_PROPERTY(bool over18 READ over18 CONSTANT)
    Q_PROPERTY(QString headerImageUrl READ headerImageUrl CONSTANT)
    Q_PROPERTY(QString iconUrl READ iconUrl CONSTANT)

public:
    explicit RedditSubreddit(const QMap<QString, QVariant> &data, QObject *parent = 0);
    virtual ~RedditSubreddit();

    QString id() const;
    QString title() const;
    QString displayName() const;
    QString description() const;
    int subscriberCount() const;
    bool over18() const;
    QString headerImageUrl() const;
    QString iconUrl() const;

    static RedditSubreddit *fromJson(const QMap<QString, QVariant> &json, QObject *parent = 0);

signals:
    void loaded();

private:
    QString m_id;
    QString m_title;
    QString m_display_name;
    QString m_description;
    int m_subscriber_count;
    bool m_over18;
    QString m_header_image_url;
    QString m_icon_url;
};

} // namespace Reddit

#endif // REDDITSUBREDDIT_H