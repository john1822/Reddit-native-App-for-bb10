#include "RedditRepository.h"
#include "RedditPost.h"
#include "RedditComment.h"
#include "RedditSubreddit.h"
#include "RedditUser.h"
#include "RedditListing.h"

using namespace Reddit;

RedditRepository::RedditRepository(IRedditApiAdapter *apiAdapter, RedditService *service, QObject *parent)
    : QObject(parent)
    , m_apiAdapter(apiAdapter)
    , m_service(service)
    , m_authSession(new RedditAuthSession(QMap<QString, QVariant>(), this))
{
    if (m_service && m_apiAdapter) {
        // Connect service signals to repository signals
        connect(m_service, SIGNAL(homeLoaded(Reddit::RedditListing*)),
                this, SLOT(onServiceHomeLoaded(Reddit::RedditListing*)));
        connect(m_service, SIGNAL(subredditLoaded(Reddit::RedditListing*)),
                this, SLOT(onServiceSubredditLoaded(Reddit::RedditListing*)));
        connect(m_service, SIGNAL(postLoaded(Reddit::RedditPost*)),
                this, SLOT(onServicePostLoaded(Reddit::RedditPost*)));
        connect(m_service, SIGNAL(commentsLoaded(Reddit::RedditListing*)),
                this, SLOT(onServiceCommentsLoaded(Reddit::RedditListing*)));
        connect(m_service, SIGNAL(searchResults(Reddit::RedditListing*)),
                this, SLOT(onServiceSearchLoaded(Reddit::RedditListing*)));
        connect(m_service, SIGNAL(authenticationRequired()),
                this, SLOT(onServiceAuthenticationRequired()));
        connect(m_service, SIGNAL(errorOccurred(QString)),
                this, SLOT(onServiceError(QString)));
    }
}

RedditRepository::~RedditRepository()
{
    if (m_authSession) {
        m_authSession->deleteLater();
    }
}

RedditAuthSession *RedditRepository::authSession() const { return m_authSession; }

RedditPost *RedditRepository::post(const QString &id) const
{
    Q_UNUSED(id);
    return 0;
}

RedditComment *RedditRepository::comment(const QString &id) const
{
    Q_UNUSED(id);
    return 0;
}

RedditSubreddit *RedditRepository::subreddit(const QString &name) const
{
    Q_UNUSED(name);
    return 0;
}

RedditUser *RedditRepository::user() const
{
    return 0;
}

void RedditRepository::loadHome()
{
    m_service->loadHome();
}

void RedditRepository::loadSubreddit(const QString &name)
{
    m_service->loadSubreddit(name);
}

void RedditRepository::loadPost(const QString &id)
{
    m_service->loadPost(id);
}

void RedditRepository::loadComments(const QString &id)
{
    m_service->loadComments(id);
}

void RedditRepository::search(const QString &query)
{
    m_service->search(query);
}

void RedditRepository::login()
{
    m_service->login();
}

void RedditRepository::logout()
{
    m_service->logout();
}

void RedditRepository::onServiceHomeLoaded(Reddit::RedditListing *listing)
{
    if (listing) {
        emit homeLoaded(listing);
    } else {
        emit errorOccurred("Failed to load home feed");
    }
}

void RedditRepository::onServiceSubredditLoaded(Reddit::RedditListing *listing)
{
    if (listing) {
        emit subredditLoaded(listing);
    } else {
        emit errorOccurred("Failed to load subreddit");
    }
}

void RedditRepository::onServicePostLoaded(Reddit::RedditPost *post)
{
    if (post) {
        emit postLoaded(post);
    } else {
        emit errorOccurred("Failed to load post");
    }
}

void RedditRepository::onServiceCommentsLoaded(Reddit::RedditListing *listing)
{
    if (listing) {
        emit commentsLoaded(listing);
    } else {
        emit errorOccurred("Failed to load comments");
    }
}

void RedditRepository::onServiceSearchLoaded(Reddit::RedditListing *listing)
{
    if (listing) {
        emit searchResults(listing);
    } else {
        emit errorOccurred("Failed to search");
    }
}

void RedditRepository::onServiceAuthenticationRequired()
{
    emit authenticationRequired();
}

void RedditRepository::onServiceError(QString error)
{
    emit errorOccurred(error);
}