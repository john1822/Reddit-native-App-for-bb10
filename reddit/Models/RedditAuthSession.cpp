#include "RedditAuthSession.h"

using namespace Reddit;

RedditAuthSession::RedditAuthSession(QObject *parent)
    : QObject(parent)
    , m_accessToken("")
    , m_refreshToken("")
    , m_tokenType("bearer")
    , m_expiresIn(0)
    , m_scope("")
    , m_isValid(false)
{
}

RedditAuthSession::RedditAuthSession(const QMap<QString, QVariant> &data, QObject *parent)
    : QObject(parent)
    , m_accessToken("")
    , m_refreshToken("")
    , m_tokenType("bearer")
    , m_expiresIn(0)
    , m_scope("")
    , m_isValid(false)
{
    if (data.contains("access_token")) m_accessToken = data["access_token"].toString();
    if (data.contains("refresh_token")) m_refreshToken = data["refresh_token"].toString();
    if (data.contains("token_type")) m_tokenType = data["token_type"].toString();
    if (data.contains("expires_in")) m_expiresIn = data["expires_in"].toInt();
    if (data.contains("scope")) m_scope = data["scope"].toString();
    m_isValid = !m_accessToken.isEmpty();

    emit loaded();
}

RedditAuthSession::~RedditAuthSession()
{
}

QString RedditAuthSession::accessToken() const { return m_accessToken; }
QString RedditAuthSession::refreshToken() const { return m_refreshToken; }
QString RedditAuthSession::tokenType() const { return m_tokenType; }
int RedditAuthSession::expiresIn() const { return m_expiresIn; }
QString RedditAuthSession::scope() const { return m_scope; }
bool RedditAuthSession::isValid() const { return m_isValid; }

RedditAuthSession *RedditAuthSession::fromJson(const QMap<QString, QVariant> &json, QObject *parent)
{
    return new RedditAuthSession(json, parent);
}