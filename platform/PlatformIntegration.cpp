#include "PlatformIntegration.h"
#include <bb/cascades/Application>
#include <bb/system/InvokeManager>
#include <bb/system/InvokeRequest>
#include <bb/system/InvokeTargetReply>
#include <bb/platform/Notification>
#include <QUrl>
#include <QVariantMap>

using namespace Reddit;
using namespace bb::system;

PlatformIntegration::PlatformIntegration(QObject *parent)
    : QObject(parent)
    , m_sharingSupported(true)
{
}

PlatformIntegration::~PlatformIntegration()
{
}

void PlatformIntegration::share(const QString &text, const QString &title,
                                 const QString &url, const QString &imageUrl)
{
    InvokeManager invokeManager;
    InvokeRequest request;
    request.setAction("bb.action.SHARE");
    request.setTarget("sys.share");

    QVariantMap params;
    if (!text.isEmpty()) params["text"] = text;
    if (!title.isEmpty()) params["title"] = title;
    if (!url.isEmpty()) params["url"] = url;
    if (!imageUrl.isEmpty()) params["image_url"] = imageUrl;

    request.setData(text.toUtf8());

    InvokeTargetReply *reply = invokeManager.invoke(request);
    if (reply) {
        connect(reply, SIGNAL(finished()),
                this, SLOT(onShareFinished()));
        connect(reply, SIGNAL(finished()),
                reply, SLOT(deleteLater()));
    } else {
        emit shareCompleted(false, "Share target not available");
    }
}

void PlatformIntegration::handleKeyPress(const QString &key)
{
    emit keyboardKeyPressed(key);
}

bool PlatformIntegration::isShortcut(const QString &key)
{
    if (key == "Ctrl+Q" || key == "Alt+F4") return true;
    return false;
}

void PlatformIntegration::onActivate()
{
    emit keyboardKeyPressed("resume");
}

void PlatformIntegration::onDeactivate()
{
}

void PlatformIntegration::onPause()
{
}

void PlatformIntegration::onResume()
{
}

void PlatformIntegration::openExternalUrl(const QString &url)
{
    InvokeManager invokeManager;
    InvokeRequest request;
    request.setAction("bb.action.OPEN");
    request.setTarget("sys.browser");
    request.setUri(QUrl(url));

    InvokeTargetReply *reply = invokeManager.invoke(request);
    if (reply) {
        connect(reply, SIGNAL(finished()),
                this, SLOT(onExternalUrlFinished()));
        connect(reply, SIGNAL(finished()),
                reply, SLOT(deleteLater()));
    }
}

void PlatformIntegration::sendNotification(const QString &title, const QString &body)
{
    bb::platform::Notification *notification = new bb::platform::Notification(this);
    notification->setTitle(title);
    notification->setBody(body);
    notification->notify();

    emit notificationSent(true);
}

void PlatformIntegration::onShareFinished()
{
    InvokeTargetReply *reply = qobject_cast<InvokeTargetReply *>(sender());
    if (reply) {
        if (reply->error() == InvokeReplyError::None) {
            emit shareCompleted(true, QString());
        } else {
            emit shareCompleted(false, QString::number(reply->error()));
        }
    } else {
        emit shareCompleted(false, "Unknown error");
    }
}

void PlatformIntegration::onExternalUrlFinished()
{
    InvokeTargetReply *reply = qobject_cast<InvokeTargetReply *>(sender());
    if (reply) {
        if (reply->error() == InvokeReplyError::None) {
            emit externalUrlOpened(reply->target());
        } else {
            emit externalUrlOpened(QString());
        }
    } else {
        emit externalUrlOpened(QString());
    }
}