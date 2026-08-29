#include "SessionStore.h"

using namespace Reddit;

SessionStore::SessionStore(QObject *parent)
    : QObject(parent)
    , m_expiresIn(0)
    , m_isValid(false)
{
}

SessionStore::~SessionStore()
{
}

void SessionStore::setAccessToken(QString token) { m_accessToken = token; }
QString SessionStore::accessToken() { return m_accessToken; }

void SessionStore::setRefreshToken(QString token) { m_refreshToken = token; }
QString SessionStore::refreshToken() { return m_refreshToken; }

void SessionStore::setExpiresIn(int seconds) { m_expiresIn = seconds; }
int SessionStore::expiresIn() { return m_expiresIn; }

void SessionStore::setUserId(QString id) { m_userId = id; }
QString SessionStore::userId() { return m_userId; }

void SessionStore::setUsername(QString name) { m_username = name; }
QString SessionStore::username() { return m_username; }

bool SessionStore::isValid() { return m_isValid; }
void SessionStore::setValid(bool valid) { m_isValid = valid; }

void SessionStore::setLastActivity()
{
    m_lastActivityTimer.start();
}

QElapsedTimer SessionStore::lastActivity()
{
    return m_lastActivityTimer;
}