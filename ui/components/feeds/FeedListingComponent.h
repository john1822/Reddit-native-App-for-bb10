#ifndef FEEDLISTINGCOMPONENT_H
#define FEEDLISTINGCOMPONENT_H

#include <QObject>
#include <QVariant>
#include <QString>
#include <bb/cascades/ListView>
#include "RedditListing.h"
#include "RedditPost.h"

namespace Reddit {

class FeedListingComponent : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bb::cascades::ListView* listView READ listView CONSTANT)
    Q_PROPERTY(Reddit::RedditListing* listing READ listing NOTIFY listingChanged)

public:
    explicit FeedListingComponent(QObject *parent = 0);
    virtual ~FeedListingComponent();

    bb::cascades::ListView *listView() const;
    Reddit::RedditListing *listing() const;

    void setListing(Reddit::RedditListing *newListing);

signals:
    void listingChanged();
    void itemSelected(const QVariant &data);
    void loadingStateChanged(bool loading);
    void errorOccurred(const QString &error);
    void retryRequested();

public slots:
    void refresh();
    void loadMore();

private:
    bb::cascades::ListView *m_listView;
    Reddit::RedditListing *m_listing;
    bool m_isLoading;
    bool m_hasMore;
};

} // namespace Reddit

#endif // FEEDLISTINGCOMPONENT_H