#include "Encoding.h"
#include <QUrl>
#include <QByteArray>
#include <QRegExp>
#include <QStringList>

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

QString Encoding::markdownToHtml(const QString &markdown)
{
    if (markdown.trimmed().isEmpty()) return "";

    QString text = htmlEscape(markdown);

    // 1. Code blocks (```code```)
    QRegExp codeBlockRegex("```([^`]+)```");
    codeBlockRegex.setMinimal(true);
    text.replace(codeBlockRegex, "<div style=\"background-color:#1E1E1E; border:1px solid #333333; padding:6px; color:#E0E0E0; font-family:monospace;\"><pre>\\1</pre></div>");

    // 2. Inline code (`code`)
    QRegExp inlineCodeRegex("`([^`]+)`");
    inlineCodeRegex.setMinimal(true);
    text.replace(inlineCodeRegex, "<span style=\"background-color:#2A2A2A; color:#FFB74D; font-family:monospace; padding:1px 3px;\">\\1</span>");

    // 3. Bold (**text** or __text__)
    QRegExp boldRegex("\\*\\*([^*]+)\\*\\*");
    boldRegex.setMinimal(true);
    text.replace(boldRegex, "<b>\\1</b>");
    QRegExp boldUnderRegex("__([^_]+)__");
    boldUnderRegex.setMinimal(true);
    text.replace(boldUnderRegex, "<b>\\1</b>");

    // 4. Italic (*text* or _text_)
    QRegExp italicRegex("\\*([^*]+)\\*");
    italicRegex.setMinimal(true);
    text.replace(italicRegex, "<i>\\1</i>");
    QRegExp italicUnderRegex("_([^_]+)_");
    italicUnderRegex.setMinimal(true);
    text.replace(italicUnderRegex, "<i>\\1</i>");

    // 5. Strikethrough (~~text~~)
    QRegExp strikeRegex("~~([^~]+)~~");
    strikeRegex.setMinimal(true);
    text.replace(strikeRegex, "<span style=\"text-decoration:line-through; color:#888888;\">\\1</span>");

    // 6. Spoiler (>!spoiler!<)
    QRegExp spoilerRegex("&gt;!([^!&<]+)!&lt;");
    spoilerRegex.setMinimal(true);
    text.replace(spoilerRegex, "<span style=\"background-color:#333333; color:#FFB74D; padding:1px 4px;\"><b>[Spoiler]</b> \\1</span>");
    QRegExp spoilerRegex2("&gt;!([^!]+)!&lt;");
    spoilerRegex2.setMinimal(true);
    text.replace(spoilerRegex2, "<span style=\"background-color:#333333; color:#FFB74D; padding:1px 4px;\"><b>[Spoiler]</b> \\1</span>");

    // 7. Superscript (^text)
    QRegExp superRegex("\\^([a-zA-Z0-9_]+)");
    text.replace(superRegex, "<sup>\\1</sup>");

    // 8. Markdown Links ([title](url))
    QRegExp linkRegex("\\[([^\\]]+)\\]\\((https?://[^\\)]+)\\)");
    linkRegex.setMinimal(true);
    text.replace(linkRegex, "<a href=\"\\2\" style=\"color:#29B6F6; text-decoration:underline;\">\\1</a>");

    // 9. Reddit subreddits & users (r/sub, u/user)
    QRegExp subRegex("(?:^|\\s)(r/[a-zA-Z0-9_]+)");
    text.replace(subRegex, " <a href=\"https://www.reddit.com/\\1\" style=\"color:#FF4500;\">\\1</a>");
    QRegExp userRegex("(?:^|\\s)(u/[a-zA-Z0-9_]+)");
    text.replace(userRegex, " <a href=\"https://www.reddit.com/\\1\" style=\"color:#29B6F6;\">\\1</a>");

    // 10. Blockquotes, Headings, Lists, and Dividers
    QStringList lines = text.split("\n");
    QStringList formattedLines;
    bool inQuote = false;
    for (int i = 0; i < lines.size(); ++i) {
        QString line = lines.at(i);
        QString trimmed = line.trimmed();
        if (trimmed.startsWith("&gt;") && !trimmed.startsWith("&gt;!")) {
            QString quoteContent = trimmed.mid(4).trimmed();
            if (!inQuote) {
                formattedLines.append("<blockquote style=\"color:#9E9E9E; border-left:3px solid #757575; padding-left:8px; margin-left:4px;\">" + quoteContent);
                inQuote = true;
            } else {
                formattedLines.append("<br/>" + quoteContent);
            }
        } else {
            if (inQuote) {
                formattedLines.append("</blockquote>");
                inQuote = false;
            }
            if (trimmed == "---" || trimmed == "***" || trimmed == "___") {
                formattedLines.append("<hr/>");
            } else if (trimmed.startsWith("- ") || trimmed.startsWith("* ")) {
                formattedLines.append("&bull; " + trimmed.mid(2));
            } else if (trimmed.startsWith("# ")) {
                formattedLines.append("<h3><b>" + trimmed.mid(2) + "</b></h3>");
            } else if (trimmed.startsWith("## ")) {
                formattedLines.append("<h4><b>" + trimmed.mid(3) + "</b></h4>");
            } else if (trimmed.startsWith("### ")) {
                formattedLines.append("<b>" + trimmed.mid(4) + "</b>");
            } else {
                // Check numbered list (e.g. 1. text)
                QRegExp numListRegex("^([0-9]+)\\.\\s+(.*)");
                if (numListRegex.indexIn(trimmed) != -1) {
                    formattedLines.append("<b>" + numListRegex.cap(1) + ".</b> " + numListRegex.cap(2));
                } else {
                    formattedLines.append(line);
                }
            }
        }
    }
    if (inQuote) {
        formattedLines.append("</blockquote>");
    }

    text = formattedLines.join("<br/>");
    return text;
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
