#include "RedditUser.h"

using namespace Reddit;

RedditUser::RedditUser(const QMap<QString, QVariant> &data, QObject *parent)
    : QObject(parent)
    , m_id("")
    , m_name("")
    , m_username("")
    , m_displayName("")
    , m_karma(0)
{
    if (data.contains("id")) m_id = data["id"].toString();
    if (data.contains("name")) m_name = data["name"].toString();
    if (data.contains("username")) m_username = data["username"].toString();
    if (data.contains("display_name")) m_displayName = data["display_name"].toString();
    if (data.contains("karma")) m_karma = data["karma"].toInt();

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

RedditUser *RedditUser::fromJson(const QMap<QString, QVariant> &json, QObject *parent)
{
    RedditUser *user = new RedditUser(json, parent);
    return user;
}