#include "RedditListing.h"

using namespace Reddit;

RedditListing::RedditListing(QObject *parent)
    : QObject(parent)
    , m_size(0)
    , m_after("")
    , m_before("")
{
}

RedditListing::~RedditListing()
{
    clear();
}

QVariantList RedditListing::items() const
{
    return m_items;
}

int RedditListing::size() const
{
    return m_size;
}

QString RedditListing::after() const
{
    return m_after;
}

QString RedditListing::before() const
{
    return m_before;
}

void RedditListing::setAfter(const QString &after)
{
    if (m_after != after) {
        m_after = after;
        emit afterChanged();
    }
}

void RedditListing::setBefore(const QString &before)
{
    if (m_before != before) {
        m_before = before;
        emit beforeChanged();
    }
}

void RedditListing::addItem(QObject *item)
{
    if (item) {
        m_items.append(QVariant::fromValue(item));
        m_size = m_items.size();
        emit itemsChanged();
        emit sizeChanged();
    }
}

void RedditListing::clear()
{
    m_items.clear();
    m_size = 0;
    emit itemsChanged();
    emit sizeChanged();
}

RedditListing *RedditListing::fromJson(const QVariantList &jsonList, QObject *parent)
{
    RedditListing *listing = new RedditListing(parent);
    for (int i = 0; i < jsonList.size(); ++i) {
        QVariant item = jsonList.at(i);
        if (item.canConvert<QVariantMap>()) {
            QVariantMap map = item.toMap();
            QString kind = map.value("kind").toString();
            if (map.contains("data") && map["data"].canConvert<QVariantMap>()) {
                QVariantMap dataMap = map["data"].toMap();
                if (kind == "t3") {
                    RedditPost *post = RedditPost::fromJson(dataMap, listing);
                    listing->addItem(post);
                } else if (kind == "t1") {
                    RedditComment *comment = RedditComment::fromJson(dataMap, listing);
                    listing->addItem(comment);
                }
            }
        }
    }
    return listing;
}