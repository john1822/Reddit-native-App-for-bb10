#ifndef POSTPAGE_H
#define POSTPAGE_H

#include <bb/cascades/Page>
#include "RedditService.h"
#include "RedditPost.h"
#include "RedditListing.h"
#include "FeedListingComponent.h"
#include <QString>

namespace Reddit {

class PostPage : public bb::cascades::Page
{
    Q_OBJECT
public:
    explicit PostPage(const QString &postId, Reddit::RedditService *service, QObject *parent = 0);
    virtual ~PostPage();

    Reddit::RedditPost *post() const;

signals:
    void goBackRequested();

public slots:
    void onBack();
    void onServicePostLoaded(Reddit::RedditPost *post);
    void onServiceCommentsLoaded(Reddit::RedditListing *listing);
    void onServiceError(const QString &error);
    void refreshComments();

private:
    QString m_postId;
    Reddit::RedditService *m_service;
    Reddit::RedditPost *m_post;
    FeedListingComponent *m_comments;
};

} // namespace Reddit

#endif // POSTPAGE_H