#ifndef SUBREDDITFEEDCOMPONENT_H
#define SUBREDDITFEEDCOMPONENT_H

#include <bb/cascades/Page>
#include "RedditService.h"
#include "FeedListingComponent.h"
#include <QString>

namespace Reddit {

class SubredditFeedComponent : public bb::cascades::Page
{
    Q_OBJECT
public:
    explicit SubredditFeedComponent(const QString &subredditName, Reddit::RedditService *service, QObject *parent = 0);
    virtual ~SubredditFeedComponent();

    FeedListingComponent *feed() const;

public slots:
    void onServiceSubredditLoaded(Reddit::RedditListing *listing);
    void onServiceError(const QString &error);
    void refreshFeed();

private:
    QString m_subredditName;
    Reddit::RedditService *m_service;
    FeedListingComponent *m_feed;
};

} // namespace Reddit

#endif // SUBREDDITFEEDCOMPONENT_H