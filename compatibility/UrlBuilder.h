#ifndef URLBUILDER_H
#define URLBUILDER_H

#include <QObject>
#include <QString>

namespace Reddit {

class UrlBuilder : public QObject
{
    Q_OBJECT
public:
    explicit UrlBuilder(QObject *parent = 0);
    virtual ~UrlBuilder();

    // Build Reddit API URLs
    static QString subredditPosts(const QString &subreddit, int limit = 25);

    // URL encode a string (basic implementation)
    static QString encode(const QString &value);

    // Build search URL
    static QString search(const QString &query);

private:
    Q_DISABLE_COPY(UrlBuilder)
};

} // namespace Reddit

#endif // URLBUILDER_H