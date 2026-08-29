#ifndef REDDITMEDIA_H
#define REDDITMEDIA_H

#include <QObject>
#include <QVariant>
#include <QString>
#include <QVariant>
#include <QMap>
#include <QVariant>

namespace Reddit {

class RedditMedia : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString type READ type CONSTANT)
    Q_PROPERTY(QString url READ url CONSTANT)
    Q_PROPERTY(QString description READ description CONSTANT)
    Q_PROPERTY(int width READ width CONSTANT)
    Q_PROPERTY(int height READ height CONSTANT)

public:
    explicit RedditMedia(const QMap<QString, QVariant> &data, QObject *parent = 0);
    virtual ~RedditMedia();

    QString type() const;
    QString url() const;
    QString description() const;
    int width() const;
    int height() const;

    static RedditMedia *fromJson(const QMap<QString, QVariant> &json, QObject *parent = 0);

signals:
    void loaded();

private:
    QString m_type;
    QString m_url;
    QString m_description;
    int m_width;
    int m_height;
};

} // namespace Reddit

#endif // REDDITMEDIA_H