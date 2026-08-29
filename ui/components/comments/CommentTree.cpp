#include "CommentTree.h"
#include <bb/cascades/ListView>
#include <bb/cascades/Container>
#include <bb/cascades/Label>
#include <bb/cascades/ImageView>
#include <bb/cascades/ArrayDataModel>
#include <QDebug>

using namespace Reddit;
using namespace bb::cascades;

CommentTree::CommentTree(QObject *parent)
    : QObject(parent)
    , m_listView(new ListView())
    , m_currentDepth(0)
    , m_hasMore(true)
{
    ArrayDataModel *model = new ArrayDataModel(this);
    m_listView->setDataModel(model);
}

CommentTree::~CommentTree()
{
}

ListView *CommentTree::listView() const { return m_listView; }
bool CommentTree::hasMore() const { return m_hasMore; }

void CommentTree::addComment(Reddit::RedditComment *comment)
{
    if (!comment) return;

    m_comments.append(comment);

    if (comment->depth() > m_currentDepth) {
        m_currentDepth = comment->depth();
    }

    if (m_comments.size() >= 50) {
        m_hasMore = false;
    }

    ArrayDataModel *model = qobject_cast<ArrayDataModel*>(m_listView->dataModel());
    if (model) {
        model->append(QVariant::fromValue<QObject*>(comment));
    }
}

void CommentTree::loadMoreComments()
{
    if (m_hasMore) {
        qDebug() << "Loading more comments";
        m_hasMore = false;
    }
}