#include "RedditService.h"
#include <QDebug>

using namespace Reddit;

RedditService::RedditService(IRedditApiAdapter *adapter, QObject *parent)
    : QObject(parent)
    , m_adapter(adapter)
    , m_session(new RedditAuthSession(this))
{
    if (m_adapter) {
        connect(m_adapter, SIGNAL(homeLoaded(Reddit::RedditListing*)), this, SLOT(onHomeLoaded(Reddit::RedditListing*)));
        connect(m_adapter, SIGNAL(subredditLoaded(Reddit::RedditListing*)), this, SLOT(onSubredditLoaded(Reddit::RedditListing*)));
        connect(m_adapter, SIGNAL(subredditAboutLoaded(QVariantMap)), this, SLOT(onSubredditAboutLoaded(QVariantMap)));
        connect(m_adapter, SIGNAL(userAboutLoaded(QVariantMap)), this, SLOT(onUserAboutLoaded(QVariantMap)));
        connect(m_adapter, SIGNAL(userSubmittedLoaded(Reddit::RedditListing*)), this, SLOT(onUserSubmittedLoaded(Reddit::RedditListing*)));
        connect(m_adapter, SIGNAL(postLoaded(Reddit::RedditPost*)), this, SLOT(onPostLoaded(Reddit::RedditPost*)));
        connect(m_adapter, SIGNAL(commentsLoaded(Reddit::RedditListing*)), this, SLOT(onCommentsLoaded(Reddit::RedditListing*)));
        connect(m_adapter, SIGNAL(searchLoaded(Reddit::RedditListing*)), this, SLOT(onSearchLoaded(Reddit::RedditListing*)));
        connect(m_adapter, SIGNAL(errorOccurred(QString)), this, SLOT(onErrorOccurred(QString)));
        connect(m_adapter, SIGNAL(authenticationRequired()), this, SLOT(onAuthenticationRequired()));
    }
}

RedditService::~RedditService()
{
}

void RedditService::loadHome()
{
    loadHome(25);
}

void RedditService::loadHome(int limit)
{
    if (m_adapter) {
        m_adapter->loadHome(limit);
    }
}

void RedditService::loadPopular()
{
    loadPopular(25);
}

void RedditService::loadPopular(int limit)
{
    if (m_adapter) {
        m_adapter->loadPopular(limit);
    }
}

void RedditService::loadSortedFeed(const QString &sort, const QString &timeFilter, const QString &after, int limit)
{
    if (m_adapter) {
        m_adapter->loadSortedFeed(sort, timeFilter, after, limit);
    }
}

void RedditService::loadSubreddit(const QString &name)
{
    loadSubreddit(name, 25);
}

void RedditService::loadSubreddit(const QString &name, int limit)
{
    if (m_adapter) {
        m_adapter->loadSubreddit(name, limit);
    }
}

void RedditService::loadSortedSubreddit(const QString &name, const QString &sort, const QString &timeFilter, const QString &after, int limit)
{
    if (m_adapter) {
        m_adapter->loadSortedSubreddit(name, sort, timeFilter, after, limit);
    }
}

void RedditService::loadSubredditAbout(const QString &name)
{
    if (m_adapter) {
        m_adapter->loadSubredditAbout(name);
    }
}

void RedditService::loadUserAbout(const QString &username)
{
    if (m_adapter) {
        m_adapter->loadUserAbout(username);
    }
}

void RedditService::loadUserSubmitted(const QString &username, int limit)
{
    if (m_adapter) {
        m_adapter->loadUserSubmitted(username, limit);
    }
}

void RedditService::loadPost(const QString &id)
{
    if (m_adapter) {
        m_adapter->loadPost(id);
    }
}

void RedditService::loadComments(const QString &id)
{
    loadComments(id, QString(), 50);
}

void RedditService::loadComments(const QString &id, int limit)
{
    loadComments(id, QString(), 50);
}

void RedditService::loadComments(const QString &id, const QString &sort, int limit)
{
    if (m_adapter) {
        m_adapter->loadComments(id, sort, limit);
    }
}

void RedditService::search(const QString &query)
{
    search(query, QString(), "relevance", "all", QString(), 25);
}

void RedditService::search(const QString &query, const QString &after, int limit)
{
    search(query, QString(), "relevance", "all", after, limit);
}

void RedditService::search(const QString &query, const QString &subreddit, const QString &sort, const QString &timeFilter, const QString &after, int limit)
{
    if (m_adapter) {
        m_adapter->search(query, subreddit, sort, timeFilter, after, limit);
    }
}

void RedditService::vote(const QString &id, int direction)
{
    if (m_adapter) {
        m_adapter->vote(id, direction);
    }
}

void RedditService::savePost(const QString &id)
{
    if (m_adapter) {
        m_adapter->savePost(id);
    }
}

void RedditService::unsavePost(const QString &id)
{
    if (m_adapter) {
        m_adapter->unsavePost(id);
    }
}

void RedditService::login()
{
    if (m_adapter) {
        m_adapter->login();
    }
}

void RedditService::logout()
{
    if (m_adapter) {
        m_adapter->logout();
    }
}

RedditAuthSession *RedditService::authSession() const
{
    return m_session;
}

bool RedditService::isLoggedIn() const
{
    return m_session && m_session->isValid();
}

void RedditService::onHomeLoaded(RedditListing *listing)
{
    emit homeLoaded(listing);
}

void RedditService::onSubredditLoaded(RedditListing *listing)
{
    emit subredditLoaded(listing);
}

void RedditService::onSubredditAboutLoaded(const QVariantMap &aboutData)
{
    emit subredditAboutLoaded(aboutData);
}

void RedditService::onUserAboutLoaded(const QVariantMap &userData)
{
    emit userAboutLoaded(userData);
}

void RedditService::onUserSubmittedLoaded(RedditListing *listing)
{
    emit userSubmittedLoaded(listing);
}

void RedditService::onPostLoaded(RedditPost *post)
{
    emit postLoaded(post);
}

void RedditService::onCommentsLoaded(RedditListing *listing)
{
    emit commentsLoaded(listing);
}

void RedditService::onSearchLoaded(RedditListing *listing)
{
    emit searchResults(listing);
    emit searchLoaded(listing);
}

void RedditService::onErrorOccurred(const QString &errorMsg)
{
    emit error(errorMsg);
}

void RedditService::onAuthenticationRequired()
{
    emit authenticationRequired();
}