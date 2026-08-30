#include "RedditUser.h"

using namespace Reddit;

RedditUser::RedditUser(const QMap<QString, QVariant> &data, QObject *parent)
    : QObject(parent)
    , m_id("")
    , m_name("")
    , m_username("")
    , m_displayName("")
    , m_karma(0)
    , m_linkKarma(0)
    , m_commentKarma(0)
    , m_totalKarma(0)
    , m_iconUrl("")
    , m_bannerUrl("")
    , m_isGold(false)
    , m_isMod(false)
    , m_isVerified(false)
    , m_bio("")
{
    if (data.contains("id")) m_id = data["id"].toString();
    if (data.contains("name")) {
        m_name = data["name"].toString();
        m_username = m_name;
    }
    if (data.contains("username")) m_username = data["username"].toString();
    if (data.contains("display_name")) m_displayName = data["display_name"].toString();

    if (data.contains("link_karma")) m_linkKarma = data["link_karma"].toInt();
    if (data.contains("comment_karma")) m_commentKarma = data["comment_karma"].toInt();
    if (data.contains("total_karma")) m_totalKarma = data["total_karma"].toInt();
    else m_totalKarma = m_linkKarma + m_commentKarma;
    m_karma = m_totalKarma;

    if (data.contains("created_utc")) {
        double utc = data["created_utc"].toDouble();
        m_createdAt = QDateTime::fromTime_t(static_cast<uint>(utc));
    }

    if (data.contains("icon_img")) {
        QString icon = data["icon_img"].toString();
        icon.replace("&amp;", "&");
        m_iconUrl = icon;
    }

    if (data.contains("is_gold")) m_isGold = data["is_gold"].toBool();
    if (data.contains("is_mod")) m_isMod = data["is_mod"].toBool();
    if (data.contains("verified")) m_isVerified = data["verified"].toBool();

    if (data.contains("subreddit") && data["subreddit"].canConvert<QVariantMap>()) {
        QVariantMap subMap = data["subreddit"].toMap();
        if (subMap.contains("public_description")) m_bio = subMap["public_description"].toString();
        if (subMap.contains("title") && m_displayName.isEmpty()) m_displayName = subMap["title"].toString();
        if (subMap.contains("banner_img") && m_bannerUrl.isEmpty()) {
            QString banner = subMap["banner_img"].toString();
            banner.replace("&amp;", "&");
            m_bannerUrl = banner;
        }
        if (subMap.contains("icon_img") && m_iconUrl.isEmpty()) {
            QString icon = subMap["icon_img"].toString();
            icon.replace("&amp;", "&");
            m_iconUrl = icon;
        }
    }

    emit loaded();
}

RedditUser::~RedditUser()
{
}

QString RedditUser::id() const { return m_id; }
QString RedditUser::name() const { return m_name; }
QString RedditUser::username() const { return m_username; }
QString RedditUser::displayName() const { return m_displayName; }
int RedditUser::karma() const { return m_karma; }
int RedditUser::linkKarma() const { return m_linkKarma; }
int RedditUser::commentKarma() const { return m_commentKarma; }
int RedditUser::totalKarma() const { return m_totalKarma; }
QDateTime RedditUser::createdAt() const { return m_createdAt; }
QString RedditUser::iconUrl() const { return m_iconUrl; }
QString RedditUser::bannerUrl() const { return m_bannerUrl; }
bool RedditUser::isGold() const { return m_isGold; }
bool RedditUser::isMod() const { return m_isMod; }
bool RedditUser::isVerified() const { return m_isVerified; }
QString RedditUser::bio() const { return m_bio; }

RedditUser *RedditUser::fromJson(const QMap<QString, QVariant> &json, QObject *parent)
{
    RedditUser *user = new RedditUser(json, parent);
    return user;
}