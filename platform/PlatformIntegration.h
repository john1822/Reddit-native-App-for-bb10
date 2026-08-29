#ifndef PLATFORMINTEGRATION_H
#define PLATFORMINTEGRATION_H

#include <QObject>
#include <QString>

namespace Reddit {

class PlatformIntegration : public QObject
{
    Q_OBJECT
public:
    explicit PlatformIntegration(QObject *parent = 0);
    virtual ~PlatformIntegration();

    // Sharing functionality
    void share(const QString &text, const QString &title = QString(),
               const QString &url = QString(), const QString &imageUrl = QString());

    // Keyboard support for physical keyboard devices
    void handleKeyPress(const QString &key);
    bool isShortcut(const QString &key);

    // Application lifecycle
    void onActivate();
    void onDeactivate();
    void onPause();
    void onResume();

    // External URL handling
    void openExternalUrl(const QString &url);

    // Notifications
    void sendNotification(const QString &title, const QString &body);

public slots:
    void onShareFinished();
    void onExternalUrlFinished();

signals:
    void shareCompleted(bool success, const QString &error);
    void keyboardKeyPressed(const QString &key);
    void externalUrlOpened(const QString &url);
    void notificationSent(bool success);

private:
    bool m_sharingSupported;
};

} // namespace Reddit

#endif // PLATFORMINTEGRATION_H