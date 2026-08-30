#ifndef REDDITUSER_H
#define REDDITUSER_H

#include <QObject>
#include <QString>
#include <QMap>
#include <QVariant>
#include <QDateTime>

namespace Reddit {

class RedditUser : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString id READ id CONSTANT)
    Q_PROPERTY(QString name READ name CONSTANT)
    Q_PROPERTY(QString username READ username CONSTANT)
    Q_PROPERTY(QString displayName READ displayName CONSTANT)
    Q_PROPERTY(int karma READ karma CONSTANT)
    Q_PROPERTY(int linkKarma READ linkKarma CONSTANT)
    Q_PROPERTY(int commentKarma READ commentKarma CONSTANT)
    Q_PROPERTY(int totalKarma READ totalKarma CONSTANT)
    Q_PROPERTY(QDateTime createdAt READ createdAt CONSTANT)
    Q_PROPERTY(QString iconUrl READ iconUrl CONSTANT)
    Q_PROPERTY(QString bannerUrl READ bannerUrl CONSTANT)
    Q_PROPERTY(bool isGold READ isGold CONSTANT)
    Q_PROPERTY(bool isMod READ isMod CONSTANT)
    Q_PROPERTY(bool isVerified READ isVerified CONSTANT)
    Q_PROPERTY(QString bio READ bio CONSTANT)

public:
    explicit RedditUser(const QMap<QString, QVariant> &data, QObject *parent = 0);
    virtual ~RedditUser();

    QString id() const;
    QString name() const;
    QString username() const;
    QString displayName() const;
    int karma() const;
    int linkKarma() const;
    int commentKarma() const;
    int totalKarma() const;
    QDateTime createdAt() const;
    QString iconUrl() const;
    QString bannerUrl() const;
    bool isGold() const;
    bool isMod() const;
    bool isVerified() const;
    QString bio() const;

    static RedditUser *fromJson(const QMap<QString, QVariant> &json, QObject *parent = 0);

signals:
    void loaded();

private:
    QString m_id;
    QString m_name;
    QString m_username;
    QString m_displayName;
    int m_karma;
    int m_linkKarma;
    int m_commentKarma;
    int m_totalKarma;
    QDateTime m_createdAt;
    QString m_iconUrl;
    QString m_bannerUrl;
    bool m_isGold;
    bool m_isMod;
    bool m_isVerified;
    QString m_bio;
};

} // namespace Reddit

#endif // REDDITUSER_H