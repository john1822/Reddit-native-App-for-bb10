#include "FeedListingComponent.h"
#include <bb/cascades/ListView>
#include <bb/cascades/Container>
#include <bb/cascades/Label>
#include <bb/cascades/ArrayDataModel>

using namespace Reddit;
using namespace bb::cascades;

FeedListingComponent::FeedListingComponent(QObject *parent)
    : QObject(parent)
    , m_listView(new ListView())
    , m_listing(0)
    , m_isLoading(false)
    , m_hasMore(true)
{
    ArrayDataModel *model = new ArrayDataModel(this);
    m_listView->setDataModel(model);
}

FeedListingComponent::~FeedListingComponent()
{
}

ListView *FeedListingComponent::listView() const { return m_listView; }
Reddit::RedditListing *FeedListingComponent::listing() const { return m_listing; }

void FeedListingComponent::setListing(Reddit::RedditListing *newListing)
{
    m_listing = newListing;
    m_isLoading = true;
    m_hasMore = true;
    emit listingChanged();
    emit loadingStateChanged(true);

    if (newListing) {
        ArrayDataModel *model = qobject_cast<ArrayDataModel*>(m_listView->dataModel());
        if (model) {
            model->clear();
            QVariantList items = newListing->items();
            for (int i = 0; i < items.size(); ++i) {
                model->append(items.at(i));
            }
        }
        m_isLoading = false;
        emit loadingStateChanged(false);
        emit retryRequested();
    } else {
        m_isLoading = false;
        emit loadingStateChanged(false);
        emit errorOccurred("No feed data available");
    }
}

void FeedListingComponent::refresh()
{
    m_isLoading = true;
    emit loadingStateChanged(true);
    m_isLoading = false;
    emit loadingStateChanged(false);
    emit retryRequested();
}

void FeedListingComponent::loadMore()
{
    if (m_hasMore && !m_isLoading) {
        m_isLoading = true;
        emit loadingStateChanged(true);
        m_hasMore = false;
        m_isLoading = false;
        emit loadingStateChanged(false);
    }
}