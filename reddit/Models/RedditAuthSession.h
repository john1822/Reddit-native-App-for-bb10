#ifndef REDDITAUTHSESSION_H
#define REDDITAUTHSESSION_H

#include <QObject>
#include <QVariant>
#include <QString>
#include <QMap>

namespace Reddit {

class RedditAuthSession : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString accessToken READ accessToken CONSTANT)
    Q_PROPERTY(QString refreshToken READ refreshToken CONSTANT)
    Q_PROPERTY(QString tokenType READ tokenType CONSTANT)
    Q_PROPERTY(int expiresIn READ expiresIn CONSTANT)
    Q_PROPERTY(QString scope READ scope CONSTANT)
    Q_PROPERTY(bool isValid READ isValid CONSTANT)

public:
    explicit RedditAuthSession(QObject *parent = 0);
    explicit RedditAuthSession(const QMap<QString, QVariant> &data, QObject *parent = 0);
    virtual ~RedditAuthSession();

    QString accessToken() const;
    QString refreshToken() const;
    QString tokenType() const;
    int expiresIn() const;
    QString scope() const;
    bool isValid() const;

    static RedditAuthSession *fromJson(const QMap<QString, QVariant> &json, QObject *parent = 0);

signals:
    void loaded();
    void invalidated();

private:
    QString m_accessToken;
    QString m_refreshToken;
    QString m_tokenType;
    int m_expiresIn;
    QString m_scope;
    bool m_isValid;
};

} // namespace Reddit

#endif // REDDITAUTHSESSION_H