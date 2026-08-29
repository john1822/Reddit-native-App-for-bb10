#ifndef HOMEFEEDCOMPONENT_H
#define HOMEFEEDCOMPONENT_H

#include <bb/cascades/Page>
#include "RedditService.h"
#include "FeedListingComponent.h"

namespace Reddit {

class HomeFeedComponent : public bb::cascades::Page
{
    Q_OBJECT
public:
    explicit HomeFeedComponent(Reddit::RedditService *service, QObject *parent = 0);
    virtual ~HomeFeedComponent();

    FeedListingComponent *feed() const;

public slots:
    void onServiceHomeLoaded(Reddit::RedditListing *listing);
    void onServiceError(const QString &error);
    void refreshFeed();

private:
    Reddit::RedditService *m_service;
    FeedListingComponent *m_feed;
};

} // namespace Reddit

#endif // HOMEFEEDCOMPONENT_H