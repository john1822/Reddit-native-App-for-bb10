#include "LightweightWebComponent.h"
#include <bb/cascades/WebView>
#include <bb/cascades/WebSettings>
#include <QUrl>

using namespace Reddit;

LightweightWebComponent::LightweightWebComponent(QObject *parent)
    : QObject(parent)
    , m_webView(new bb::cascades::WebView())
{
    if (m_webView->settings()) {
        m_webView->settings()->setJavaScriptEnabled(true);
    }
}

LightweightWebComponent::~LightweightWebComponent()
{
}

bb::cascades::WebView *LightweightWebComponent::webView() const { return m_webView; }

void LightweightWebComponent::loadHtml(const QString &html, const QString &baseUrl)
{
    if (!m_webView) {
        emit errorOccurred("WebView not initialized");
        return;
    }

    if (baseUrl.contains("reddit.com") || html.contains("reddit.com DOM")) {
        emit errorOccurred("Loading reddit.com DOM is prohibited - use native RedditService instead");
        return;
    }

    m_webView->setHtml(html, QUrl::fromUserInput(baseUrl));
}

void LightweightWebComponent::evaluateScript(const QString &script)
{
    if (!m_webView) {
        emit errorOccurred("WebView not initialized");
        return;
    }

    m_webView->evaluateJavaScript(script);
}

void LightweightWebComponent::openExternalUrl(const QString &url)
{
    emit externalUrlRequest(url);
}

void LightweightWebComponent::onLoadFinished(bool succeeded)
{
    emit pageLoaded(succeeded);
}

void LightweightWebComponent::onScriptEvaluated(const QString &result)
{
    emit scriptEvaluated(result);
}