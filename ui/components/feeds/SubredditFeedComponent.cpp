#include "SubredditFeedComponent.h"
#include <bb/cascades/TitleBar>
#include <bb/cascades/Container>
#include <bb/cascades/Label>

using namespace Reddit;
using namespace bb::cascades;

SubredditFeedComponent::SubredditFeedComponent(const QString &subredditName, Reddit::RedditService *service, QObject *parent)
    : bb::cascades::Page(parent)
    , m_subredditName(subredditName)
    , m_service(service)
{
    TitleBar *topBar = TitleBar::create().title(QString("r/%1").arg(m_subredditName));
    setTitleBar(topBar);

    m_feed = new FeedListingComponent(this);
    setContent(m_feed->listView());

    if (m_service) {
        connect(m_service, SIGNAL(subredditLoaded(Reddit::RedditListing*)),
                this, SLOT(onServiceSubredditLoaded(Reddit::RedditListing*)));
        connect(m_service, SIGNAL(errorOccurred(QString)),
                this, SLOT(onServiceError(QString)));
        m_service->loadSubreddit(m_subredditName);
    }
}

SubredditFeedComponent::~SubredditFeedComponent()
{
}

FeedListingComponent *SubredditFeedComponent::feed() const
{
    return m_feed;
}

void SubredditFeedComponent::onServiceSubredditLoaded(Reddit::RedditListing *listing)
{
    if (listing) {
        m_feed->setListing(listing);
    } else {
        m_feed->setListing(0);
    }
}

void SubredditFeedComponent::onServiceError(const QString &error)
{
    Q_UNUSED(error);
}

void SubredditFeedComponent::refreshFeed()
{
    if (m_service) {
        m_service->loadSubreddit(m_subredditName);
    }
}