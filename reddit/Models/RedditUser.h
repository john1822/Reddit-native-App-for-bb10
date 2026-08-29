#ifndef REDDITUSER_H
#define REDDITUSER_H

#include <QObject>
#include <QString>
#include <QMap>
#include <QVariant>

namespace Reddit {

class RedditUser : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString id READ id CONSTANT)
    Q_PROPERTY(QString name READ name CONSTANT)
    Q_PROPERTY(QString username READ username CONSTANT)
    Q_PROPERTY(QString displayName READ displayName CONSTANT)
    Q_PROPERTY(int karma READ karma CONSTANT)

public:
    explicit RedditUser(const QMap<QString, QVariant> &data, QObject *parent = 0);
    virtual ~RedditUser();

    QString id() const;
    QString name() const;
    QString username() const;
    QString displayName() const;
    int karma() const;

    static RedditUser *fromJson(const QMap<QString, QVariant> &json, QObject *parent = 0);

signals:
    void loaded();

private:
    QString m_id;
    QString m_name;
    QString m_username;
    QString m_displayName;
    int m_karma;
};

} // namespace Reddit

#endif // REDDITUSER_H