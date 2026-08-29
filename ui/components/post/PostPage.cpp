#include "PostPage.h"
#include <bb/cascades/TitleBar>
#include <bb/cascades/ActionItem>
#include <bb/cascades/Label>
#include <bb/cascades/ImageView>
#include <bb/cascades/ScrollView>
#include <bb/cascades/Container>
#include <bb/cascades/StackLayout>

using namespace Reddit;
using namespace bb::cascades;

PostPage::PostPage(const QString &postId, Reddit::RedditService *service, QObject *parent)
    : bb::cascades::Page(parent)
    , m_postId(postId)
    , m_service(service)
    , m_post(0)
    , m_comments(new FeedListingComponent(this))
{
    TitleBar *topBar = TitleBar::create().title("Post");
    ActionItem *backAction = ActionItem::create().title("Back");
    connect(backAction, SIGNAL(triggered()), this, SLOT(onBack()));
    topBar->setAcceptAction(backAction);
    setTitleBar(topBar);

    ScrollView *scroll = ScrollView::create();
    Container *mainContainer = Container::create();

    if (m_comments->listView()) {
        mainContainer->add(m_comments->listView());
    }

    scroll->setContent(mainContainer);
    setContent(scroll);

    if (m_service) {
        connect(m_service, SIGNAL(postLoaded(Reddit::RedditPost*)),
                this, SLOT(onServicePostLoaded(Reddit::RedditPost*)));
        connect(m_service, SIGNAL(commentsLoaded(Reddit::RedditListing*)),
                this, SLOT(onServiceCommentsLoaded(Reddit::RedditListing*)));
        connect(m_service, SIGNAL(errorOccurred(QString)),
                this, SLOT(onServiceError(QString)));
        m_service->loadPost(m_postId);
        m_service->loadComments(m_postId);
    }
}

PostPage::~PostPage()
{
}

Reddit::RedditPost *PostPage::post() const
{
    return m_post;
}

void PostPage::onBack()
{
    emit goBackRequested();
}

void PostPage::onServicePostLoaded(Reddit::RedditPost *post)
{
    m_post = post;
    if (!post) {
        return;
    }

    ScrollView *scroll = ScrollView::create();
    Container *mainContainer = Container::create();

    Label *titleLabel = Label::create().text(post->title());
    mainContainer->add(titleLabel);

    Label *metaLabel = Label::create().text(QString("by %1 in r/%2").arg(post->author(), post->subredditDisplayName()));
    mainContainer->add(metaLabel);

    Label *scoreLabel = Label::create().text(QString::number(post->score()) + " points");
    mainContainer->add(scoreLabel);

    if (!post->selfText().isEmpty()) {
        Label *bodyLabel = Label::create().text(post->selfText());
        mainContainer->add(bodyLabel);
    }

    if (!post->url().isEmpty()) {
        Label *linkLabel = Label::create().text("Link: " + post->url());
        mainContainer->add(linkLabel);
    }

    if (m_comments && m_comments->listView()) {
        mainContainer->add(m_comments->listView());
    }

    scroll->setContent(mainContainer);
    setContent(scroll);
}

void PostPage::onServiceCommentsLoaded(Reddit::RedditListing *listing)
{
    if (listing && m_comments) {
        m_comments->setListing(listing);
    }
}

void PostPage::onServiceError(const QString &error)
{
    Q_UNUSED(error);
}

void PostPage::refreshComments()
{
    if (m_service) {
        m_service->loadComments(m_postId);
    }
}