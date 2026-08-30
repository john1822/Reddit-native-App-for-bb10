#ifndef ENCODING_H
#define ENCODING_H

#include <QObject>
#include <QString>

namespace Reddit {

class Encoding : public QObject
{
    Q_OBJECT
public:
    explicit Encoding(QObject *parent = 0);
    virtual ~Encoding();

    // HTML escape/unescape
    static QString htmlEscape(const QString &text);
    static QString htmlUnescape(const QString &text);

    // Markdown Parser
    static QString markdownToHtml(const QString &markdown);

    // Base64 encode/decode (basic)
    static QString base64Encode(const QString &text);
    static QString base64Decode(const QString &text);

    // Quote string for URL
    static QString quote(const QString &value);

private:
    Q_DISABLE_COPY(Encoding)
};

} // namespace Reddit

#endif // ENCODING_H