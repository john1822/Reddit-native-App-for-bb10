#ifndef SETTINGSSTORE_H
#define SETTINGSSTORE_H

#include <QObject>
#include <QString>
#include <QMap>

namespace Reddit {

class SettingsStore : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString username READ username CONSTANT)
    Q_PROPERTY(bool isLoggedIn READ isLoggedIn CONSTANT)
    Q_PROPERTY(QString lastSubreddit READ lastSubreddit CONSTANT)

public:
    explicit SettingsStore(QObject *parent = 0);
    virtual ~SettingsStore();

    QString username() const;
    bool isLoggedIn() const;
    QString lastSubreddit() const;

    void setUsername(const QString &username);
    void setLoggedIn(bool loggedIn);
    void setLastSubreddit(const QString &subreddit);

    static SettingsStore *instance();

private:
    QString m_username;
    bool m_isLoggedIn;
    QString m_lastSubreddit;

    // Private singleton setup
    static SettingsStore *m_instance;
};

} // namespace Reddit

#endif // SETTINGSSTORE_H