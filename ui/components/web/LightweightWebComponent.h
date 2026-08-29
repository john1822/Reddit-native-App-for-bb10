#ifndef LIGHTWEBCOMPONENT_H
#define LIGHTWEBCOMPONENT_H

#include <QObject>
#include <bb/cascades/WebView>
#include <QString>

namespace Reddit {

class LightweightWebComponent : public QObject
{
    Q_OBJECT
public:
    explicit LightweightWebComponent(QObject *parent = 0);
    virtual ~LightweightWebComponent();

    // WebView accessor
    bb::cascades::WebView *webView() const;

    // Load legacy-compatible HTML (NOT reddit.com)
    void loadHtml(const QString &html, const QString &baseUrl = QString());

    // Evaluate minimal JavaScript
    void evaluateScript(const QString &script);

    // Open external URL through native layer
    void openExternalUrl(const QString &url);

public slots:
    void onLoadFinished(bool succeeded);
    void onScriptEvaluated(const QString &result);

signals:
    void pageLoaded(bool success);
    void scriptEvaluated(const QString &result);
    void externalUrlRequest(const QString &url);
    void errorOccurred(const QString &error);

private:
    bb::cascades::WebView *m_webView;
};

} // namespace Reddit

#endif // LIGHTWEBCOMPONENT_H