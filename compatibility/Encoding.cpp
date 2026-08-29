#include "Encoding.h"
#include <QUrl>
#include <QByteArray>

using namespace Reddit;

Encoding::Encoding(QObject *parent) : QObject(parent) {}
Encoding::~Encoding() {}

QString Encoding::htmlEscape(const QString &text)
{
    QString escaped = text;
    escaped.replace("&", "&amp;");
    escaped.replace("<", "&lt;");
    escaped.replace(">", "&gt;");
    escaped.replace("\"", "&quot;");
    return escaped;
}

QString Encoding::htmlUnescape(const QString &text)
{
    QString unescaped = text;
    unescaped.replace("&quot;", "\"");
    unescaped.replace("&gt;", ">");
    unescaped.replace("&lt;", "<");
    unescaped.replace("&amp;", "&");
    return unescaped;
}

QString Encoding::base64Encode(const QString &text)
{
    return QString::fromUtf8(text.toUtf8().toBase64());
}

QString Encoding::base64Decode(const QString &text)
{
    return QString::fromUtf8(QByteArray::fromBase64(text.toUtf8()));
}

QString Encoding::quote(const QString &value)
{
    return QString::fromUtf8(QUrl::toPercentEncoding(value));
}
