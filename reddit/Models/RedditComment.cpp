#include "RedditComment.h"

using namespace Reddit;

RedditComment::RedditComment(const QMap<QString, QVariant> &data, QObject *parent)
    : QObject(parent)
    , m_id("")
    , m_name("")
    , m_author("")
    , m_body("")
    , m_score(0)
    , m_depth(0)
    , m_parent("")
    , m_isEdited(false)
    , m_isAuthor(false)
    , m_isOp(false)
    , m_isMod(false)
    , m_isCollapsed(false)
{
    if (data.contains("id")) m_id = data["id"].toString();
    if (data.contains("name")) m_name = data["name"].toString();
    if (data.contains("author")) m_author = data["author"].toString();
    if (data.contains("body")) m_body = data["body"].toString();
    if (data.contains("score")) m_score = data["score"].toInt();
    if (data.contains("depth")) m_depth = data["depth"].toInt();
    if (data.contains("parent_id")) m_parent = data["parent_id"].toString();
    if (data.contains("edited")) m_isEdited = data["edited"].toBool();
    if (data.contains("is_op")) m_isOp = data["is_op"].toBool();
    if (data.contains("distinguished") && !data["distinguished"].isNull()) {
        QString dist = data["distinguished"].toString();
        m_isMod = (dist == "moderator" || dist == "admin");
    }
    if (data.contains("author_fullname")) m_isAuthor = true;
    if (data.contains("created_utc")) {
        qint64 utcSeconds = data["created_utc"].toLongLong();
        m_createdAt = QDateTime::fromTime_t(static_cast<uint>(utcSeconds)).toUTC();
    }

    emit loaded();
}

RedditComment::~RedditComment()
{
}

QString RedditComment::id() const { return m_id; }
QString RedditComment::name() const { return m_name; }
QString RedditComment::author() const { return m_author; }
QString RedditComment::body() const { return m_body; }
int RedditComment::score() const { return m_score; }
int RedditComment::depth() const { return m_depth; }
QString RedditComment::parent() const { return m_parent; }
bool RedditComment::isEdited() const { return m_isEdited; }
bool RedditComment::isAuthor() const { return m_isAuthor; }
bool RedditComment::isOp() const { return m_isOp; }
bool RedditComment::isMod() const { return m_isMod; }
bool RedditComment::isCollapsed() const { return m_isCollapsed; }
QDateTime RedditComment::createdAt() const { return m_createdAt; }

void RedditComment::setOp(bool op)
{
    m_isOp = op;
}

void RedditComment::setCollapsed(bool collapsed)
{
    if (m_isCollapsed != collapsed) {
        m_isCollapsed = collapsed;
        emit collapsedChanged(m_isCollapsed);
    }
}

RedditComment *RedditComment::fromJson(const QMap<QString, QVariant> &json, QObject *parent)
{
    RedditComment *comment = new RedditComment(json, parent);
    return comment;
}