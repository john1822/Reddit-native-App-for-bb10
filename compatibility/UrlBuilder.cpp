#include "UrlBuilder.h"

using namespace Reddit;

UrlBuilder::UrlBuilder(QObject *parent) : QObject(parent) {}

UrlBuilder::~UrlBuilder() {}

QString UrlBuilder::subredditPosts(const QString &subreddit, int limit)
{
    // Build Reddit API URL for subreddit posts
    // Using the new Reddit API format
    QString encoded = encode(subreddit);
    return QString("https://www.reddit.com/r/%1.json?limit=%2").arg(encoded, QString::number(limit));
}

QString UrlBuilder::encode(const QString &value)
{
    // Basic URL encoding - encode special characters
    QString result = value;
    // Simple encoding for common characters
    result.replace(" ", "%20");
    result.replace("#", "%23");
    result.replace("?", "%3F");
    result.replace("&", "%26");
    // result.replace("/", "%2F"); // removed: encoding '/' breaks path components
    return result;
}

QString UrlBuilder::search(const QString &query)
{
    QString encoded = encode(query);
    return QString("https://www.reddit.com/search.json?q=%1").arg(encoded);
}