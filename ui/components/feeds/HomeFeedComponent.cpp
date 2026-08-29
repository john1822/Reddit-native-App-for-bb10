#include "HomeFeedComponent.h"
#include <bb/cascades/TitleBar>
#include <bb/cascades/Container>
#include <bb/cascades/Label>

using namespace Reddit;
using namespace bb::cascades;

HomeFeedComponent::HomeFeedComponent(Reddit::RedditService *service, QObject *parent)
    : bb::cascades::Page(parent)
    , m_service(service)
{
    TitleBar *topBar = TitleBar::create().title("Home");
    setTitleBar(topBar);

    m_feed = new FeedListingComponent(this);
    setContent(m_feed->listView());

    if (m_service) {
        connect(m_service, SIGNAL(homeLoaded(Reddit::RedditListing*)),
                this, SLOT(onServiceHomeLoaded(Reddit::RedditListing*)));
        connect(m_service, SIGNAL(errorOccurred(QString)),
                this, SLOT(onServiceError(QString)));
        m_service->loadHome();
    }
}

HomeFeedComponent::~HomeFeedComponent()
{
}

FeedListingComponent *HomeFeedComponent::feed() const
{
    return m_feed;
}

void HomeFeedComponent::onServiceHomeLoaded(Reddit::RedditListing *listing)
{
    if (listing) {
        m_feed->setListing(listing);
    } else {
        m_feed->setListing(0);
    }
}

void HomeFeedComponent::onServiceError(const QString &error)
{
    Q_UNUSED(error);
}

void HomeFeedComponent::refreshFeed()
{
    if (m_service) {
        m_service->loadHome();
    }
}