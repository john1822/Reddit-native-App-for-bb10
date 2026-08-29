#ifndef REDDITLISTING_H
#define REDDITLISTING_H

#include <QObject>
#include <QString>
#include <QVariant>
#include <QVariantList>
#include "RedditPost.h"
#include "RedditComment.h"

namespace Reddit {

class RedditListing : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QVariantList items READ items NOTIFY itemsChanged)
    Q_PROPERTY(int size READ size NOTIFY sizeChanged)
    Q_PROPERTY(QString after READ after NOTIFY afterChanged)
    Q_PROPERTY(QString before READ before NOTIFY beforeChanged)

public:
    explicit RedditListing(QObject *parent = 0);
    virtual ~RedditListing();

    QVariantList items() const;
    int size() const;
    QString after() const;
    QString before() const;

    void addItem(QObject *item);
    void setAfter(const QString &after);
    void setBefore(const QString &before);
    void clear();

    static RedditListing *fromJson(const QVariantList &jsonList, QObject *parent = 0);

signals:
    void itemsChanged();
    void sizeChanged();
    void afterChanged();
    void beforeChanged();

private:
    QVariantList m_items;
    int m_size;
    QString m_after;
    QString m_before;
};

} // namespace Reddit

#endif // REDDITLISTING_H