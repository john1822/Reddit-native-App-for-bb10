#include "RedditApiAdapter.h"
#include "NetworkManager.h"
#include "RedditPost.h"
#include "RedditComment.h"
#include "RedditListing.h"
#include "RedditSubreddit.h"
#include "JsonParser.h"
#include <QUrl>
#include <QDebug>

using namespace Reddit;

RedditApiAdapter::RedditApiAdapter(NetworkManager *network, QObject *parent)
    : IRedditApiAdapter(parent)
    , m_network(network)
{
    if (!m_network) {
        qCritical() << "[RedditApiAdapter] Requires NetworkManager";
    } else {
        connect(m_network.data(), SIGNAL(requestCompleted(QNetworkReply*)),
                this, SLOT(onNetworkRequestCompleted(QNetworkReply*)));
        connect(m_network.data(), SIGNAL(requestError(Reddit::NetworkError, QString)),
                this, SLOT(onNetworkRequestError(Reddit::NetworkError, QString)));
    }
}

RedditApiAdapter::~RedditApiAdapter()
{
}

NetworkManager *RedditApiAdapter::network() const
{
    return m_network.data();
}

void RedditApiAdapter::loadHome(int limit)
{
    loadSortedFeed("hot", QString(), QString(), limit);
}

void RedditApiAdapter::loadPopular(int limit)
{
    loadSortedSubreddit("popular", "hot", QString(), QString(), limit);
}

void RedditApiAdapter::loadSortedFeed(const QString &sort, const QString &timeFilter, const QString &after, int limit)
{
    QString sortEndpoint = sort.isEmpty() ? "hot" : sort;
    QString url = QString("https://oauth.reddit.com/%1?limit=%2").arg(sortEndpoint).arg(limit);
    if (!timeFilter.isEmpty() && sortEndpoint == "top") {
        url += QString("&t=%1").arg(timeFilter);
    }
    if (!after.isEmpty()) {
        url += QString("&after=%1").arg(after);
    }

    if (m_network) {
        m_network->get(url);
    }
}

void RedditApiAdapter::loadSubreddit(const QString &name, int limit)
{
    loadSortedSubreddit(name, "hot", QString(), QString(), limit);
}

void RedditApiAdapter::loadSortedSubreddit(const QString &name, const QString &sort, const QString &timeFilter, const QString &after, int limit)
{
    QString cleanName = name;
    if (cleanName.startsWith("r/")) {
        cleanName = cleanName.mid(2);
    }
    QString sortEndpoint = sort.isEmpty() ? "hot" : sort;
    QString url = QString("https://oauth.reddit.com/r/%1/%2?limit=%3").arg(cleanName).arg(sortEndpoint).arg(limit);
    if (!timeFilter.isEmpty() && sortEndpoint == "top") {
        url += QString("&t=%1").arg(timeFilter);
    }
    if (!after.isEmpty()) {
        url += QString("&after=%1").arg(after);
    }

    if (m_network) {
        m_network->get(url);
    }
}

void RedditApiAdapter::loadSubredditAbout(const QString &name)
{
    QString cleanName = name;
    if (cleanName.startsWith("r/")) {
        cleanName = cleanName.mid(2);
    }
    QString url = QString("https://oauth.reddit.com/r/%1/about").arg(cleanName);
    if (m_network) {
        m_network->get(url);
    }
}

void RedditApiAdapter::loadUserAbout(const QString &username)
{
    QString cleanUser = username;
    if (cleanUser.startsWith("u/")) {
        cleanUser = cleanUser.mid(2);
    }
    QString url = QString("https://oauth.reddit.com/user/%1/about").arg(cleanUser);
    if (m_network) {
        m_network->get(url);
    }
}

void RedditApiAdapter::loadUserSubmitted(const QString &username, int limit)
{
    QString cleanUser = username;
    if (cleanUser.startsWith("u/")) {
        cleanUser = cleanUser.mid(2);
    }
    QString url = QString("https://oauth.reddit.com/user/%1/submitted?limit=%2").arg(cleanUser).arg(limit);
    if (m_network) {
        m_network->get(url);
    }
}

void RedditApiAdapter::loadPost(const QString &id)
{
    loadComments(id, QString(), 50);
}

void RedditApiAdapter::loadComments(const QString &id, const QString &sort, int limit)
{
    QString cleanId = id;
    if (cleanId.startsWith("t3_")) {
        cleanId = cleanId.mid(3);
    }
    QString sortParam = sort.isEmpty() ? "confidence" : sort;
    QString url = QString("https://oauth.reddit.com/comments/%1?sort=%2&limit=%3").arg(cleanId).arg(sortParam).arg(limit);
    if (m_network) {
        m_network->get(url);
    }
}

void RedditApiAdapter::vote(const QString &id, int direction)
{
    Q_UNUSED(id);
    Q_UNUSED(direction);
    emit authenticationRequired();
}

void RedditApiAdapter::savePost(const QString &id)
{
    Q_UNUSED(id);
    emit authenticationRequired();
}

void RedditApiAdapter::unsavePost(const QString &id)
{
    Q_UNUSED(id);
    emit authenticationRequired();
}

void RedditApiAdapter::login()
{
    emit authenticationRequired();
}

void RedditApiAdapter::logout()
{
    emit errorOccurred("Logged out");
}

void RedditApiAdapter::search(const QString &query)
{
    search(query, QString(), "relevance", "all", QString(), 25);
}

void RedditApiAdapter::search(const QString &query, const QString &after, int limit)
{
    search(query, QString(), "relevance", "all", after, limit);
}

void RedditApiAdapter::search(const QString &query, const QString &subreddit, const QString &sort, const QString &timeFilter, const QString &after, int limit)
{
    QString encoded = QString::fromUtf8(QUrl::toPercentEncoding(query));
    QString sortParam = sort.isEmpty() ? "relevance" : sort;
    QString timeParam = timeFilter.isEmpty() ? "all" : timeFilter;

    QString url;
    if (!subreddit.trimmed().isEmpty()) {
        QString cleanSub = subreddit.trimmed();
        if (cleanSub.startsWith("r/")) cleanSub = cleanSub.mid(2);
        url = QString("https://oauth.reddit.com/r/%1/search?q=%2&restrict_sr=1&sort=%3&t=%4&limit=%5")
              .arg(cleanSub).arg(encoded).arg(sortParam).arg(timeParam).arg(limit);
    } else {
        url = QString("https://oauth.reddit.com/search?q=%1&sort=%2&t=%3&limit=%4")
              .arg(encoded).arg(sortParam).arg(timeParam).arg(limit);
    }

    if (!after.isEmpty()) {
        url += QString("&after=%1").arg(after);
    }
    if (m_network) {
        m_network->get(url);
    }
}

void RedditApiAdapter::loadMe()
{
    if (m_network) {
        m_network->get("https://oauth.reddit.com/api/v1/me");
    }
}

void RedditApiAdapter::loadMySubscribedSubreddits(int limit)
{
    if (m_network) {
        m_network->get(QString("https://oauth.reddit.com/subreddits/mine/subscriber?limit=%1").arg(limit));
    }
}

void RedditApiAdapter::loadNotifications(const QString &filter, const QString &after, int limit)
{
    QString cleanFilter = filter.trimmed().isEmpty() ? "inbox" : filter.trimmed();
    QString url = QString("https://oauth.reddit.com/message/%1.json?limit=%2").arg(cleanFilter).arg(limit);
    if (!after.isEmpty()) {
        url += QString("&after=%1").arg(after);
    }
    if (m_network) {
        m_network->get(url);
    }
}

void RedditApiAdapter::markMessageRead(const QString &id)
{
    if (m_network) {
        QString cleanId = id;
        if (!cleanId.startsWith("t4_") && !cleanId.startsWith("t1_")) {
            cleanId = "t4_" + cleanId;
        }
        QByteArray postData = QString("id=%1").arg(cleanId).toUtf8();
        m_network->post("https://oauth.reddit.com/api/read_message", postData);
    }
}

void RedditApiAdapter::markAllMessagesRead()
{
    if (m_network) {
        QByteArray postData;
        m_network->post("https://oauth.reddit.com/api/read_all_messages", postData);
    }
}

void RedditApiAdapter::loadChatMessages(const QString &after, int limit)
{
    QString url = QString("https://oauth.reddit.com/message/messages.json?limit=%1").arg(limit);
    if (!after.isEmpty()) {
        url += QString("&after=%1").arg(after);
    }
    if (m_network) {
        m_network->get(url);
    }
}

void RedditApiAdapter::sendChatMessage(const QString &to, const QString &subject, const QString &text)
{
    if (m_network) {
        QString cleanTo = to.trimmed();
        if (cleanTo.startsWith("u/")) cleanTo = cleanTo.mid(2);
        QString encodedTo = QString::fromUtf8(QUrl::toPercentEncoding(cleanTo));
        QString encodedSub = QString::fromUtf8(QUrl::toPercentEncoding(subject.trimmed().isEmpty() ? "Chat message" : subject.trimmed()));
        QString encodedText = QString::fromUtf8(QUrl::toPercentEncoding(text.trimmed()));
        QByteArray postData = QString("to=%1&subject=%2&text=%3&api_type=json")
                              .arg(encodedTo).arg(encodedSub).arg(encodedText).toUtf8();
        m_network->post("https://oauth.reddit.com/api/compose", postData);
    }
}

RedditListing *RedditApiAdapter::parseListing(const QVariantMap &listingData)
{
    RedditListing *listing = new RedditListing(this);

    if (listingData.contains("data") && listingData["data"].canConvert<QVariantMap>()) {
        QVariantMap dataMap = listingData["data"].toMap();
        if (dataMap.contains("after") && !dataMap["after"].isNull()) {
            listing->setAfter(dataMap["after"].toString());
        }
        if (dataMap.contains("before") && !dataMap["before"].isNull()) {
            listing->setBefore(dataMap["before"].toString());
        }

        if (dataMap.contains("children") && dataMap["children"].canConvert<QVariantList>()) {
            QVariantList children = dataMap["children"].toList();
            for (int i = 0; i < children.size(); ++i) {
                QVariant childVar = children.at(i);
                if (childVar.canConvert<QVariantMap>()) {
                    QVariantMap childMap = childVar.toMap();
                    QString kind = childMap.value("kind").toString();
                    if (childMap.contains("data") && childMap["data"].canConvert<QVariantMap>()) {
                        QVariantMap itemData = childMap["data"].toMap();
                        if (kind == "t3") {
                            RedditPost *post = RedditPost::fromJson(itemData, listing);
                            listing->addItem(post);
                        } else if (kind == "t1" || kind == "t4") {
                            RedditComment *comment = RedditComment::fromJson(itemData, listing);
                            listing->addItem(comment);
                        } else if (kind == "t5") {
                            RedditSubreddit *subreddit = RedditSubreddit::fromJson(itemData, listing);
                            listing->addItem(subreddit);
                        }
                    }
                }
            }
        }
    }

    return listing;
}

void RedditApiAdapter::parseCommentsRecursive(const QVariantMap &commentData, int depth, RedditListing *listing)
{
    if (!listing) return;

    if (commentData.contains("body") && commentData.contains("author")) {
        QVariantMap c = commentData;
        c["depth"] = depth;
        RedditComment *comment = RedditComment::fromJson(c, listing);
        listing->addItem(comment);
    }

    if (commentData.contains("replies") && commentData["replies"].canConvert<QVariantMap>()) {
        QVariantMap repliesMap = commentData["replies"].toMap();
        if (repliesMap.contains("data") && repliesMap["data"].canConvert<QVariantMap>()) {
            QVariantMap rData = repliesMap["data"].toMap();
            if (rData.contains("children") && rData["children"].canConvert<QVariantList>()) {
                QVariantList children = rData["children"].toList();
                for (int i = 0; i < children.size(); ++i) {
                    QVariant childVar = children.at(i);
                    if (childVar.canConvert<QVariantMap>()) {
                        QVariantMap childMap = childVar.toMap();
                        if (childMap.value("kind").toString() == "t1" && childMap.contains("data")) {
                            parseCommentsRecursive(childMap["data"].toMap(), depth + 1, listing);
                        }
                    }
                }
            }
        }
    }
}

void RedditApiAdapter::onNetworkRequestCompleted(QNetworkReply *reply)
{
    if (!reply) return;

    QUrl requestUrl = reply->url();
    QString path = requestUrl.path();
    QByteArray responseBytes = reply->readAll();
    reply->deleteLater();

    QVariant parsed = JsonParser::parse(responseBytes);
    if (parsed.isNull()) {
        qWarning() << "[RedditApiAdapter] Failed to parse JSON response for path:" << path;
        emit errorOccurred("Failed to parse Reddit response");
        return;
    }

    // Authenticated user /api/v1/me response
    if (path.endsWith("/api/v1/me") || path.endsWith("/api/v1/me.json")) {
        if (parsed.canConvert<QVariantMap>()) {
            emit meLoaded(parsed.toMap());
            return;
        }
    }

    // Subscribed subreddits response
    if (path.contains("/subreddits/mine/")) {
        if (parsed.canConvert<QVariantMap>()) {
            RedditListing *subListing = parseListing(parsed.toMap());
            emit mySubredditsLoaded(subListing);
            return;
        }
    }

    // User profile about response
    if (path.contains("/user/") && (path.endsWith("/about") || path.endsWith("/about.json"))) {
        if (parsed.canConvert<QVariantMap>()) {
            QVariantMap rootMap = parsed.toMap();
            if (rootMap.contains("data") && rootMap["data"].canConvert<QVariantMap>()) {
                emit userAboutLoaded(rootMap["data"].toMap());
                return;
            }
        }
    }

    // Subreddit about response
    if (path.endsWith("/about") || path.endsWith("/about.json")) {
        if (parsed.canConvert<QVariantMap>()) {
            QVariantMap rootMap = parsed.toMap();
            if (rootMap.contains("data") && rootMap["data"].canConvert<QVariantMap>()) {
                emit subredditAboutLoaded(rootMap["data"].toMap());
                return;
            }
        }
    }

    if (path.contains("/comments/")) {
        // Comment response is an array of [postListing, commentsListing]
        if (parsed.canConvert<QVariantList>()) {
            QVariantList list = parsed.toList();
            if (list.size() > 0 && list.at(0).canConvert<QVariantMap>()) {
                QVariantMap postListingMap = list.at(0).toMap();
                RedditListing *postListing = parseListing(postListingMap);
                if (postListing && postListing->size() > 0) {
                    QVariant firstVar = postListing->items().at(0);
                    RedditPost *post = qobject_cast<RedditPost*>(firstVar.value<QObject*>());
                    if (post) {
                        emit postLoaded(post);
                    }
                }
            }

            RedditListing *commentsListing = new RedditListing(this);
            if (list.size() > 1 && list.at(1).canConvert<QVariantMap>()) {
                QVariantMap commentsListingMap = list.at(1).toMap();
                if (commentsListingMap.contains("data") && commentsListingMap["data"].canConvert<QVariantMap>()) {
                    QVariantMap cData = commentsListingMap["data"].toMap();
                    if (cData.contains("children") && cData["children"].canConvert<QVariantList>()) {
                        QVariantList children = cData["children"].toList();
                        for (int i = 0; i < children.size(); ++i) {
                            QVariant childVar = children.at(i);
                            if (childVar.canConvert<QVariantMap>()) {
                                QVariantMap childMap = childVar.toMap();
                                if (childMap.value("kind").toString() == "t1" && childMap.contains("data")) {
                                    parseCommentsRecursive(childMap["data"].toMap(), 0, commentsListing);
                                }
                            }
                        }
                    }
                }
            }
            emit commentsLoaded(commentsListing);
        } else {
            emit commentsLoaded(new RedditListing(this));
        }
        return;
    }

    // Normal single listing responses
    if (parsed.canConvert<QVariantMap>()) {
        QVariantMap rootMap = parsed.toMap();
        RedditListing *listing = parseListing(rootMap);

        if (path.contains("/message/messages")) {
            emit chatMessagesLoaded(listing);
        } else if (path.contains("/message/")) {
            emit notificationsLoaded(listing);
        } else if (path.contains("/search")) {
            emit searchLoaded(listing);
        } else if (path.contains("/user/") && (path.contains("/submitted") || path.contains("/overview"))) {
            emit userSubmittedLoaded(listing);
        } else if (path.contains("/r/") && !path.contains("/r/popular")) {
            emit subredditLoaded(listing);
        } else {
            emit homeLoaded(listing);
        }
    } else if (path.contains("/api/compose")) {
        emit messageSent(true, "Message sent successfully!");
    }
}

void RedditApiAdapter::onNetworkRequestError(const Reddit::NetworkError &error, const QString &errorString)
{
    Q_UNUSED(error);
    qWarning() << "[RedditApiAdapter] Network error:" << errorString;
    emit errorOccurred(errorString);
}

IRedditApiAdapter *IRedditApiAdapter::create(NetworkManager *network, QObject *parent)
{
    return new RedditApiAdapter(network, parent);
}