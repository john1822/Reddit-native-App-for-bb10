#include "RedditMedia.h"

using namespace Reddit;

RedditMedia::RedditMedia(const QMap<QString, QVariant> &data, QObject *parent)
    : QObject(parent)
    , m_type("")
    , m_url("")
    , m_description("")
    , m_width(0)
    , m_height(0)
{
    if (data.contains("type")) m_type = data["type"].toString();
    if (data.contains("url")) m_url = data["url"].toString();
    if (data.contains("description")) m_description = data["description"].toString();
    if (data.contains("width")) m_width = data["width"].toInt();
    if (data.contains("height")) m_height = data["height"].toInt();

    emit loaded();
}

RedditMedia::~RedditMedia()
{
}

QString RedditMedia::type() const { return m_type; }
QString RedditMedia::url() const { return m_url; }
QString RedditMedia::description() const { return m_description; }
int RedditMedia::width() const { return m_width; }
int RedditMedia::height() const { return m_height; }

RedditMedia *RedditMedia::fromJson(const QMap<QString, QVariant> &json, QObject *parent)
{
    RedditMedia *media = new RedditMedia(json, parent);
    return media;
}