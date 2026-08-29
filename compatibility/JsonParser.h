#ifndef JSONPARSER_H
#define JSONPARSER_H

#include <QObject>
#include <QMap>
#include <QString>
#include <QVariant>
#include <QVariantList>
#include <QByteArray>

namespace Reddit {

class JsonParser : public QObject
{
    Q_OBJECT
public:
    explicit JsonParser(QObject *parent = 0);
    virtual ~JsonParser();

    // Parse JSON document to QVariant (Map or List)
    static QVariant parse(const QByteArray &jsonData);
    static QVariant parseString(const QString &jsonString);

    // Parse JSON document to QMap
    static QMap<QString, QVariant> fromJsonString(const QString &jsonString);

    // Extract nullable field with default
    static QString safeString(const QMap<QString, QVariant> &data, const QString &key, const QString &defaultValue = QString());

    // Extract integer field with default
    static int safeInt(const QMap<QString, QVariant> &data, const QString &key, int defaultValue = 0);

    // Extract boolean field with default
    static bool safeBool(const QMap<QString, QVariant> &data, const QString &key, bool defaultValue = false);

    // Check if field exists
    static bool hasField(const QMap<QString, QVariant> &data, const QString &key);

signals:
    void parseError(const QString &error);

private:
    Q_DISABLE_COPY(JsonParser)
};

} // namespace Reddit

#endif // JSONPARSER_H