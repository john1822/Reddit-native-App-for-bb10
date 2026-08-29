#include "SettingsStore.h"

using namespace Reddit;

SettingsStore *SettingsStore::m_instance = 0;

SettingsStore::SettingsStore(QObject *parent)
    : QObject(parent)
    , m_username("")
    , m_isLoggedIn(false)
    , m_lastSubreddit("")
{
    // In full implementation, would load from persistent storage
    // e.g., BB10's encrypted storage, file system, etc.
    m_instance = this;
}

SettingsStore::~SettingsStore()
{
    if (m_instance == this) {
        m_instance = 0;
    }
}

QString SettingsStore::username() const { return m_username; }
bool SettingsStore::isLoggedIn() const { return m_isLoggedIn; }
QString SettingsStore::lastSubreddit() const { return m_lastSubreddit; }

void SettingsStore::setUsername(const QString &username) { m_username = username; }
void SettingsStore::setLoggedIn(bool loggedIn) { m_isLoggedIn = loggedIn; }
void SettingsStore::setLastSubreddit(const QString &subreddit) { m_lastSubreddit = subreddit; }

SettingsStore *SettingsStore::instance()
{
    if (!m_instance) {
        m_instance = new SettingsStore();
    }
    return m_instance;
}