#include "RedditSubreddit.h"

using namespace Reddit;

RedditSubreddit::RedditSubreddit(const QMap<QString, QVariant> &data, QObject *parent)
    : QObject(parent)
    , m_id("")
    , m_title("")
    , m_display_name("")
    , m_description("")
    , m_subscriber_count(0)
    , m_over18(false)
{
    if (data.contains("id")) m_id = data["id"].toString();
    if (data.contains("title")) m_title = data["title"].toString();
    if (data.contains("display_name")) m_display_name = data["display_name"].toString();
    if (data.contains("public_description")) m_description = data["public_description"].toString();
    else if (data.contains("description")) m_description = data["description"].toString();
    
    if (data.contains("subscribers")) m_subscriber_count = data["subscribers"].toInt();
    else if (data.contains("subscriber_count")) m_subscriber_count = data["subscriber_count"].toInt();
    
    if (data.contains("over18")) m_over18 = data["over18"].toBool();
    else if (data.contains("over_18")) m_over18 = data["over_18"].toBool();
    
    if (data.contains("header_image_url")) m_header_image_url = data["header_image_url"].toString();
    else if (data.contains("header_img")) m_header_image_url = data["header_img"].toString();
    
    if (data.contains("icon_url")) m_icon_url = data["icon_url"].toString();
    else if (data.contains("community_icon") && !data["community_icon"].toString().isEmpty()) {
        QString icon = data["community_icon"].toString();
        icon.replace("&amp;", "&");
        m_icon_url = icon;
    } else if (data.contains("icon_img")) m_icon_url = data["icon_img"].toString();

    emit loaded();
}

RedditSubreddit::~RedditSubreddit()
{
}

QString RedditSubreddit::id() const { return m_id; }
QString RedditSubreddit::title() const { return m_title; }
QString RedditSubreddit::displayName() const { return m_display_name; }
QString RedditSubreddit::description() const { return m_description; }
int RedditSubreddit::subscriberCount() const { return m_subscriber_count; }
bool RedditSubreddit::over18() const { return m_over18; }
QString RedditSubreddit::headerImageUrl() const { return m_header_image_url; }
QString RedditSubreddit::iconUrl() const { return m_icon_url; }

RedditSubreddit *RedditSubreddit::fromJson(const QMap<QString, QVariant> &json, QObject *parent)
{
    RedditSubreddit *subreddit = new RedditSubreddit(json, parent);
    return subreddit;
}