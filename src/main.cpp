#include <bb/cascades/Application>
#include <bb/cascades/QmlDocument>
#include <bb/cascades/AbstractPane>
#include <QtDeclarative/qdeclarative.h>
#include <QDebug>
#include <cstdio>

#include "NetworkManager.h"
#include "RedditApiAdapter.h"
#include "RedditService.h"
#include "RedditRepository.h"
#include "PlatformIntegration.h"
#include "RedditController.h"
#include "WebImageView.h"

using namespace bb::cascades;
using namespace Reddit;

void customLogHandler(QtMsgType type, const char *msg)
{
    FILE *f = fopen("logs/log", "a");
    if (f) {
        const char *typeStr = "DEBUG";
        if (type == QtWarningMsg) typeStr = "WARN";
        else if (type == QtCriticalMsg) typeStr = "CRITICAL";
        else if (type == QtFatalMsg) typeStr = "FATAL";
        fprintf(f, "[%s] %s\n", typeStr, msg);
        fflush(f);
        fclose(f);
    }
}

int main(int argc, char **argv)
{
    FILE *f = fopen("logs/log", "w");
    if (f) {
        fprintf(f, "=== BB10 Reddit Client Started ===\n");
        fclose(f);
    }

    qInstallMsgHandler(customLogHandler);
    qDebug() << "[BB10RedditClient] Starting application...";

    Application app(argc, argv);
    app.setApplicationName("BB10 Reddit Client");

    // Register custom QML components
    qmlRegisterType<WebImageView>("bb.cascades", 1, 2, "WebImageView");
    qmlRegisterType<WebImageView>("WebImageView", 1, 0, "WebImageView");

    // Initialize core subsystems
    NetworkManager networkManager;
    IRedditApiAdapter *apiAdapter = IRedditApiAdapter::create(&networkManager);
    RedditService redditService(apiAdapter);
    PlatformIntegration platform;
    RedditController controller(&redditService, &platform);

    qDebug() << "[BB10RedditClient] Subsystems and controller initialized successfully";

    // Create the QML document from main.qml
    QmlDocument *qmlDoc = QmlDocument::create("asset:///main.qml").parent(&app);
    if (!qmlDoc) {
        qCritical() << "[BB10RedditClient] ERROR: qmlDoc is null";
        return 1;
    }

    qmlDoc->setContextProperty("_reddit", &controller);
    qmlDoc->setContextProperty("platform", &platform);

    // Create the root unit using the default navigation
    AbstractPane *root = qmlDoc->createRootObject<AbstractPane>();
    if (!root) {
        qCritical() << "[BB10RedditClient] ERROR: Failed to load root from main.qml";
        return 1;
    }

    // Set the created root as the application scene
    app.setScene(root);

    qDebug() << "[BB10RedditClient] Application initialized, triggering initial feed load";
    controller.loadHomeFeed();

    return Application::exec();
}