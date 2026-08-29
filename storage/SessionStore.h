#ifndef SESSIONSTORE_H
#define SESSIONSTORE_H

#include <QObject>
#include <QString>
#include <QMap>
#include <QElapsedTimer>

namespace Reddit {

class SessionStore : public QObject
{
    Q_OBJECT
public:
    explicit SessionStore(QObject *parent = 0);
    virtual ~SessionStore();

    // Session data
    void setAccessToken(QString token);
    QString accessToken();
    void setRefreshToken(QString token);
    QString refreshToken();
    void setExpiresIn(int seconds);
    int expiresIn();
    void setUserId(QString id);
    QString userId();
    void setUsername(QString name);
    QString username();

    // Session validity
    bool isValid();
    void setValid(bool valid);

    // Last activity
    void setLastActivity();
    QElapsedTimer lastActivity();

private:
    QString m_accessToken;
    QString m_refreshToken;
    int m_expiresIn;
    QString m_userId;
    QString m_username;
    bool m_isValid;
    QElapsedTimer m_lastActivityTimer;
};

} // namespace Reddit

#endif // SESSIONSTORE_H