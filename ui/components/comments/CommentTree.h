#ifndef COMMENTTREE_H
#define COMMENTTREE_H

#include <QObject>
#include <QList>
#include <QVariant>
#include <bb/cascades/ListView>
#include "RedditComment.h"

namespace Reddit {

class CommentTree : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bb::cascades::ListView* listView READ listView CONSTANT)
    Q_PROPERTY(bool hasMore READ hasMore CONSTANT)

public:
    explicit CommentTree(QObject *parent = 0);
    virtual ~CommentTree();

    bb::cascades::ListView *listView() const;
    bool hasMore() const;

    void addComment(Reddit::RedditComment *comment);
    void loadMoreComments();

signals:
    void commentExpanded(Reddit::RedditComment *comment);
    void commentCollapsed(Reddit::RedditComment *comment);

private:
    bb::cascades::ListView *m_listView;
    QList<Reddit::RedditComment*> m_comments;
    int m_currentDepth;
    bool m_hasMore;
};

} // namespace Reddit

#endif // COMMENTTREE_H