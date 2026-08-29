#ifndef REDDITCOMMENT_H
#define REDDITCOMMENT_H

#include <QObject>
#include <QString>
#include <QMap>
#include <QVariant>
#include <QDateTime>

namespace Reddit {

class RedditComment : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString id READ id CONSTANT)
    Q_PROPERTY(QString name READ name CONSTANT)
    Q_PROPERTY(QString author READ author CONSTANT)
    Q_PROPERTY(QString body READ body CONSTANT)
    Q_PROPERTY(int score READ score CONSTANT)
    Q_PROPERTY(int depth READ depth CONSTANT)
    Q_PROPERTY(QString parent READ parent CONSTANT)
    Q_PROPERTY(bool isEdited READ isEdited CONSTANT)
    Q_PROPERTY(bool isAuthor READ isAuthor CONSTANT)
    Q_PROPERTY(bool isOp READ isOp CONSTANT)
    Q_PROPERTY(bool isMod READ isMod CONSTANT)
    Q_PROPERTY(bool isCollapsed READ isCollapsed NOTIFY collapsedChanged)
    Q_PROPERTY(QDateTime createdAt READ createdAt CONSTANT)

public:
    explicit RedditComment(const QMap<QString, QVariant> &data, QObject *parent = 0);
    virtual ~RedditComment();

    // Getters
    QString id() const;
    QString name() const;
    QString author() const;
    QString body() const;
    int score() const;
    int depth() const;
    QString parent() const;
    bool isEdited() const;
    bool isAuthor() const;
    bool isOp() const;
    bool isMod() const;
    bool isCollapsed() const;
    QDateTime createdAt() const;

    void setOp(bool op);
    void setCollapsed(bool collapsed);

    // Factory
    static RedditComment *fromJson(const QMap<QString, QVariant> &json, QObject *parent = 0);

signals:
    void loaded();
    void collapsedChanged(bool collapsed);

private:
    QString m_id;
    QString m_name;
    QString m_author;
    QString m_body;
    int m_score;
    int m_depth;
    QString m_parent;
    bool m_isEdited;
    bool m_isAuthor;
    bool m_isOp;
    bool m_isMod;
    bool m_isCollapsed;
    QDateTime m_createdAt;
};

} // namespace Reddit

#endif // REDDITCOMMENT_H