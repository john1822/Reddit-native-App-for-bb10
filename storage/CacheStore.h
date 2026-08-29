#ifndef CACHESTORE_H
#define CACHESTORE_H

#include <QObject>
#include <QString>
#include <QMap>
#include <QHash>
#include <QDateTime>
#include <QVariant>

namespace Reddit {

class CacheStore : public QObject
{
    Q_OBJECT
public:
    explicit CacheStore(QObject *parent = 0);
    virtual ~CacheStore();

    // Cache management
    void set(QString key, const QVariant &value);
    QVariant get(QString key);
    void remove(QString key);
    bool contains(QString key);

    // Expiration support
    void setExpiry(QString key, int seconds);
    bool isExpired(QString key);

    // Cache size limits
    void setMaxSize(int bytes);
    int currentSize();

private:
    QMap<QString, QVariant> m_cache;
    QHash<QString, QDateTime> m_expiryTimes;
    int m_maxSizeBytes;
};

} // namespace Reddit

#endif // CACHESTORE_H