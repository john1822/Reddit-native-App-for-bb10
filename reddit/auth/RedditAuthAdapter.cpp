#include "RedditAuthAdapter.h"
#include <QDebug>

using namespace Reddit;

RedditAuthAdapter::RedditAuthAdapter(IRedditApiAdapter *apiAdapter, QObject *parent)
    : QObject(parent)
    , m_apiAdapter(apiAdapter)
    , m_session(new RedditAuthSession(QMap<QString, QVariant>(), this))
{
    if (!m_apiAdapter) {
        qCritical() << "RedditAuthAdapter requires IRedditApiAdapter";
        emit loginRequired();
    }
}

RedditAuthAdapter::~RedditAuthAdapter()
{
    if (m_session) {
        m_session->deleteLater();
    }
}

void RedditAuthAdapter::login()
{
    if (m_session->isValid()) {
        emit authenticationSucceeded(m_session);
        return;
    }

    if (!m_session->refreshToken().isEmpty()) {
        refreshToken();
        return;
    }

    emit loginRequired();
}

void RedditAuthAdapter::logout()
{
    if (m_session) {
        delete m_session;
    }
    m_session = new RedditAuthSession(QMap<QString, QVariant>(), this);
    emit authenticationSucceeded(m_session);
}

bool RedditAuthAdapter::isAuthenticated() const
{
    return m_session->isValid();
}

RedditAuthSession *RedditAuthAdapter::session() const
{
    return m_session;
}

void RedditAuthAdapter::refreshToken()
{
    if (!m_apiAdapter) return;
    qDebug() << "Refreshing auth token...";
    emit tokenRefreshed(m_session);
}