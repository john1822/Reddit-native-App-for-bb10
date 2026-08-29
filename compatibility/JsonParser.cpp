#include "JsonParser.h"
#include <bb/data/JsonDataAccess>
#include <QDebug>

using namespace Reddit;

JsonParser::JsonParser(QObject *parent) : QObject(parent) {}

JsonParser::~JsonParser() {}

QVariant JsonParser::parse(const QByteArray &jsonData)
{
    bb::data::JsonDataAccess jda;
    QVariant val = jda.loadFromBuffer(jsonData);
    if (jda.hasError()) {
        qWarning() << "[JsonParser] Error parsing JSON:" << jda.error().errorMessage();
        return QVariant();
    }
    return val;
}

QVariant JsonParser::parseString(const QString &jsonString)
{
    return parse(jsonString.toUtf8());
}

QMap<QString, QVariant> JsonParser::fromJsonString(const QString &jsonString)
{
    QVariant val = parseString(jsonString);
    if (val.canConvert<QVariantMap>()) {
        return val.toMap();
    }
    return QMap<QString, QVariant>();
}

QString JsonParser::safeString(const QMap<QString, QVariant> &data, const QString &key, const QString &defaultValue)
{
    if (data.contains(key)) {
        QVariant val = data[key];
        if (val.canConvert<QString>() && !val.toString().isEmpty()) {
            return val.toString();
        }
    }
    return defaultValue;
}

int JsonParser::safeInt(const QMap<QString, QVariant> &data, const QString &key, int defaultValue)
{
    if (data.contains(key)) {
        QVariant val = data[key];
        if (val.canConvert<int>()) {
            return val.toInt();
        }
    }
    return defaultValue;
}

bool JsonParser::safeBool(const QMap<QString, QVariant> &data, const QString &key, bool defaultValue)
{
    if (data.contains(key)) {
        QVariant val = data[key];
        if (val.canConvert<bool>()) {
            return val.toBool();
        }
    }
    return defaultValue;
}

bool JsonParser::hasField(const QMap<QString, QVariant> &data, const QString &key)
{
    return data.contains(key);
}