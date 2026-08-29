#include "CacheStore.h"

using namespace Reddit;

CacheStore::CacheStore(QObject *parent)
    : QObject(parent)
    , m_maxSizeBytes(0)
{
}

CacheStore::~CacheStore()
{
}

void CacheStore::set(QString key, const QVariant &value)
{
    m_cache[key] = value;
}

QVariant CacheStore::get(QString key)
{
    if (m_cache.contains(key)) {
        if (isExpired(key)) {
            m_cache.remove(key);
            return QVariant();
        }
        return m_cache.value(key);
    }
    return QVariant();
}

void CacheStore::remove(QString key)
{
    m_cache.remove(key);
}

bool CacheStore::contains(QString key)
{
    return m_cache.contains(key) && !isExpired(key);
}

void CacheStore::setExpiry(QString key, int seconds)
{
    if (m_cache.contains(key)) {
        m_expiryTimes[key] = QDateTime::currentDateTime().addSecs(seconds);
    }
}


bool CacheStore::isExpired(QString key)
{
    if (!m_expiryTimes.contains(key)) return false;
    QDateTime expiry = m_expiryTimes.value(key);
    return QDateTime::currentDateTime() > expiry;
}

void CacheStore::setMaxSize(int bytes)
{
    m_maxSizeBytes = bytes;
}

int CacheStore::currentSize()
{
    // Simplified - would calculate actual memory usage
    return m_maxSizeBytes;
}